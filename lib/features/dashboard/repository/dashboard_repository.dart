import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../products/models/product_model.dart';
import '../../shops/models/shop_model.dart';
import '../models/dashboard_stats.dart';

class DashboardRepository {
  final ApiClient apiClient;

  DashboardRepository({required this.apiClient});

  Future<DashboardStats> getDashboardStats() async {
    final productsFuture = _fetchTopProducts();
    final results = await Future.wait<dynamic>([
      apiClient.get(ApiConstants.dashboardStats),
      apiClient.get(ApiConstants.shops),
      productsFuture,
    ]);

    final statsResponse = results[0];
    final shopsResponse = results[1];
    final topProducts = results[2] as List<ProductModel>;

    if (statsResponse is! Map<String, dynamic>) {
      throw const ApiException('Invalid dashboard statistics response.', 500);
    }

    final recentShops = <ShopModel>[];
    if (shopsResponse is Map<String, dynamic> &&
        shopsResponse['shops'] is List) {
      final rawList = shopsResponse['shops'] as List;
      for (final item in rawList.take(8)) {
        if (item is Map<String, dynamic>) {
          recentShops.add(ShopModel.fromJson(item));
        }
      }
    }

    return DashboardStats.fromJson(
      statsResponse,
      recentShops: recentShops,
      topProducts: topProducts,
    );
  }

  Future<List<ProductModel>> _fetchTopProducts() async {
    try {
      final response = await apiClient.get(
        '${ApiConstants.adminProducts}?page=1&limit=4',
      );
      if (response is Map<String, dynamic> && response['products'] is List) {
        return (response['products'] as List)
            .whereType<Map<String, dynamic>>()
            .take(4)
            .map(ProductModel.fromJson)
            .toList();
      }
    } catch (_) {
      // Gracefully fall back if products endpoint is unavailable
    }
    return const [];
  }
}
