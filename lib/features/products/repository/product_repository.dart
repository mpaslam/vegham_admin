import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../models/product_model.dart';

class ProductRepository {
  final ApiClient apiClient;

  ProductRepository({required this.apiClient});

  static const List<String> categories = [
    'Grocery',
    'Vegetables',
    'Fruits',
    'Dairy',
    'Bakery',
    'Beverages',
    'Snacks',
    'Household',
  ];

  Future<ProductsPageResult> getProducts({
    String? search,
    String? availability,
    String? category,
    int page = 1,
    int limit = 10,
  }) async {
    final queryParams = <String, String>{'page': '$page', 'limit': '$limit'};

    if (search != null && search.trim().isNotEmpty) {
      queryParams['search'] = search.trim();
    }

    if (availability != null && availability.isNotEmpty) {
      final normalized = availability.toLowerCase();
      if (normalized == 'available' || normalized == 'unavailable') {
        queryParams['availability'] = normalized;
      }
    }

    if (category != null && category.trim().isNotEmpty) {
      queryParams['category'] = category.trim();
    }

    final uri = Uri(
      path: ApiConstants.adminProducts,
      queryParameters: queryParams,
    );

    final response = await apiClient.get(uri.toString());

    if (response is! Map<String, dynamic> || response['products'] is! List) {
      throw const ApiException('Invalid products response from server.', 500);
    }

    final rawProducts = response['products'] as List;
    final products = rawProducts
        .whereType<Map<String, dynamic>>()
        .map(ProductModel.fromJson)
        .toList();

    final paginationRaw = response['pagination'];
    final pagination = paginationRaw is Map<String, dynamic>
        ? PaginationInfo.fromJson(paginationRaw)
        : PaginationInfo(
            total: products.length,
            page: page,
            limit: limit,
            totalPages: 1,
            hasNextPage: false,
            hasPrevPage: false,
          );

    return ProductsPageResult(products: products, pagination: pagination);
  }

  Future<ProductModel> getProductById(String productId) async {
    final response = await apiClient.get(
      '${ApiConstants.adminProducts}/$productId',
    );

    if (response is! Map<String, dynamic> ||
        response['product'] is! Map<String, dynamic>) {
      throw const ApiException('Invalid product details response.', 500);
    }

    return ProductModel.fromJson(response['product'] as Map<String, dynamic>);
  }

  Future<ProductModel> updateProductAvailability({
    required String productId,
    required bool isAvailable,
  }) async {
    final response = await apiClient.patch(
      '${ApiConstants.adminProducts}/$productId/availability',
      body: {'isAvailable': isAvailable},
    );

    if (response is! Map<String, dynamic> ||
        response['product'] is! Map<String, dynamic>) {
      throw const ApiException(
        'Invalid availability update response from server.',
        500,
      );
    }

    return ProductModel.fromJson(response['product'] as Map<String, dynamic>);
  }

  Future<void> deleteProduct(String productId) async {
    await apiClient.delete('${ApiConstants.adminProducts}/$productId');
  }
}
