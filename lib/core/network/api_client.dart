import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../constants/api_constants.dart';
import '../storage/token_storage.dart';
import 'api_exception.dart';

class ApiClient {
  final TokenStorage tokenStorage;
  final http.Client _client;

  ApiClient({required this.tokenStorage, http.Client? client})
    : _client = client ?? http.Client();

  Future<Map<String, String>> _headers() async {
    final token = await tokenStorage.getToken();

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Uri _buildUri(String path) {
    return Uri.parse('${ApiConstants.baseUrl}$path');
  }

  Future<dynamic> get(String path) async {
    return _request('GET', path);
  }

  Future<dynamic> post(String path, {Object? body}) async {
    return _request('POST', path, body: body);
  }

  Future<dynamic> put(String path, {Object? body}) async {
    return _request('PUT', path, body: body);
  }

  Future<dynamic> patch(String path, {Object? body}) async {
    return _request('PATCH', path, body: body);
  }

  Future<dynamic> delete(String path) async {
    return _request('DELETE', path);
  }

  Future<dynamic> _request(String method, String path, {Object? body}) async {
    final uri = _buildUri(path);
    final headers = await _headers();

    if (kDebugMode) {
      debugPrint('→ $method $uri');
    }

    try {
      late http.Response response;

      switch (method) {
        case 'GET':
          response = await _client
              .get(uri, headers: headers)
              .timeout(const Duration(seconds: 15));
          break;

        case 'POST':
          response = await _client
              .post(
                uri,
                headers: headers,
                body: body != null ? jsonEncode(body) : null,
              )
              .timeout(const Duration(seconds: 15));
          break;

        case 'PUT':
          response = await _client
              .put(
                uri,
                headers: headers,
                body: body != null ? jsonEncode(body) : null,
              )
              .timeout(const Duration(seconds: 15));
          break;

        case 'PATCH':
          response = await _client
              .patch(
                uri,
                headers: headers,
                body: body != null ? jsonEncode(body) : null,
              )
              .timeout(const Duration(seconds: 15));
          break;

        case 'DELETE':
          response = await _client
              .delete(uri, headers: headers)
              .timeout(const Duration(seconds: 15));
          break;

        default:
          throw ApiException('Unsupported HTTP method: $method', 400);
      }

      if (kDebugMode) {
        debugPrint('← ${response.statusCode} $path');
      }

      return _handleResponse(response);
    } on SocketException {
      throw const ApiException(
        'No internet connection. Please try again.',
        503,
      );
    } on TimeoutException {
      throw const ApiException('Request timed out. Please try again.', 408);
    } on http.ClientException {
      throw const ApiException('Unable to connect to the server.', 503);
    }
  }

  dynamic _handleResponse(http.Response response) {
    dynamic data;

    if (response.body.isNotEmpty) {
      try {
        data = jsonDecode(response.body);
      } catch (_) {
        if (response.statusCode >= 400) {
          throw ApiException('Invalid server response.', response.statusCode);
        }
        return response.body;
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    }

    String message = 'Something went wrong.';

    if (data is Map<String, dynamic>) {
      message =
          data['message']?.toString() ?? data['error']?.toString() ?? message;
    }

    throw ApiException(message, response.statusCode);
  }

  void dispose() {
    _client.close();
  }
}
