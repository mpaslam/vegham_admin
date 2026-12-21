import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../shops/models/shop_model.dart';
import '../models/dashboard_stats.dart';

class DashboardRepository {
  final ApiClient apiClient;

  DashboardRepository({required this.apiClient});

  Future<DashboardStats> getDashboardStats() async {
    final results = await Future.wait<dynamic>([
      apiClient.get(ApiConstants.dashboardStats),
      apiClient.get(ApiConstants.shops),
    ]);

    final statsResponse = results[0];
    final shopsResponse = results[1];

    if (statsResponse is! Map<String, dynamic>) {
      throw const ApiException('Invalid dashboard statistics response.', 500);
    }

    final recentShops = <ShopModel>[];
    if (shopsResponse is Map<String, dynamic> &&
        shopsResponse['shops'] is List) {
      final rawList = shopsResponse['shops'] as List;
      for (final item in rawList.take(5)) {
        if (item is Map<String, dynamic>) {
          recentShops.add(ShopModel.fromJson(item));
        }
      }
    }

    return DashboardStats.fromJson(statsResponse, recentShops: recentShops);
  }
}
