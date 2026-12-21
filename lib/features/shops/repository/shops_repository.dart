import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../models/shop_model.dart';

class ShopsRepository {
  final ApiClient apiClient;

  ShopsRepository({required this.apiClient});

  Future<List<ShopModel>> getShops({String? status}) async {
    final normalizedStatus = status?.trim().toLowerCase();
    final path =
        (normalizedStatus != null &&
            normalizedStatus.isNotEmpty &&
            normalizedStatus != 'all')
        ? '${ApiConstants.shops}?status=$normalizedStatus'
        : ApiConstants.shops;

    final response = await apiClient.get(path);

    if (response is! Map<String, dynamic> || response['shops'] is! List) {
      throw const ApiException('Invalid shops response from server.', 500);
    }

    final rawShops = response['shops'] as List;
    return rawShops
        .whereType<Map<String, dynamic>>()
        .map(ShopModel.fromJson)
        .toList();
  }

  Future<void> approveShop(String shopId) async {
    await apiClient.patch('${ApiConstants.shops}/$shopId/approve');
  }

  Future<void> rejectShop({
    required String shopId,
    required String reason,
  }) async {
    await apiClient.patch(
      '${ApiConstants.shops}/$shopId/reject',
      body: {'reason': reason.trim()},
    );
  }

  Future<void> updateShopActiveStatus({
    required String shopId,
    required bool isActive,
  }) async {
    await apiClient.patch(
      '${ApiConstants.shops}/$shopId/active-status',
      body: {'isActive': isActive},
    );
  }
}
