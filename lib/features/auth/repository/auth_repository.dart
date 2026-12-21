import 'dart:convert';

import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/storage/token_storage.dart';
import '../models/auth_user.dart';

class AuthRepository {
  final ApiClient apiClient;
  final TokenStorage tokenStorage;

  AuthRepository({required this.apiClient, required this.tokenStorage});

  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    final response = await apiClient.post(
      ApiConstants.login,
      body: {'email': email.trim(), 'password': password},
    );

    if (response is! Map<String, dynamic>) {
      throw const ApiException('Invalid server response.', 500);
    }

    final token = response['token']?.toString();
    final userRaw = response['user'];

    if (token == null || token.isEmpty || userRaw is! Map<String, dynamic>) {
      throw const ApiException('Invalid authentication response.', 500);
    }

    final user = AuthUser.fromJson(userRaw);

    if (!user.isAdmin) {
      throw const ApiException(
        'Access denied. Only administrators can access the admin panel.',
        403,
      );
    }

    await tokenStorage.saveToken(token);
    await tokenStorage.saveUser(user.toJson());
    return user;
  }

  Future<AuthUser?> restoreSession() async {
    final token = await tokenStorage.getToken();
    if (token == null || token.isEmpty) {
      return null;
    }

    if (_isTokenExpired(token)) {
      await tokenStorage.clearAll();
      return null;
    }

    final storedUser = await tokenStorage.getUser();
    if (storedUser != null) {
      final user = AuthUser.fromJson(storedUser);
      if (user.isAdmin) {
        return user;
      }
      await tokenStorage.clearAll();
      return null;
    }

    // Fallback: inspect JWT payload role if user JSON was not cached
    final payload = _decodeJwtPayload(token);
    if (payload == null) {
      await tokenStorage.clearAll();
      return null;
    }

    final role = payload['role']?.toString() ?? '';
    if (role.toLowerCase() != 'admin') {
      await tokenStorage.clearAll();
      return null;
    }

    return AuthUser(
      id: (payload['id'] ?? '').toString(),
      name: 'Administrator',
      email: '',
      role: role,
    );
  }

  Future<void> logout() async {
    await tokenStorage.clearAll();
  }

  bool _isTokenExpired(String token) {
    final payload = _decodeJwtPayload(token);
    if (payload == null) return true;

    final exp = payload['exp'];
    if (exp is int) {
      final expiry = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
      return DateTime.now().isAfter(expiry);
    }
    return false;
  }

  Map<String, dynamic>? _decodeJwtPayload(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;

      final normalized = base64Url.normalize(parts[1]);
      final decodedBytes = base64Url.decode(normalized);
      final decodedJson = jsonDecode(utf8.decode(decodedBytes));
      if (decodedJson is Map<String, dynamic>) {
        return decodedJson;
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
