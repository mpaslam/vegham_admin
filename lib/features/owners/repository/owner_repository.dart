import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../products/models/product_model.dart';
import '../models/owner_model.dart';

class OwnerRepository {
  final ApiClient apiClient;

  OwnerRepository({required this.apiClient});

  Future<OwnersPageResult> getOwners({
    String? search,
    String? status,
    int page = 1,
    int limit = 10,
  }) async {
    final queryParams = <String, String>{'page': '$page', 'limit': '$limit'};

    if (search != null && search.trim().isNotEmpty) {
      queryParams['search'] = search.trim();
    }

    if (status != null && status.isNotEmpty) {
      final normalized = status.toLowerCase();
      if (normalized == 'active' || normalized == 'inactive') {
        queryParams['status'] = normalized;
      }
    }

    final uri = Uri(
      path: ApiConstants.adminOwners,
      queryParameters: queryParams,
    );

    final response = await apiClient.get(uri.toString());

    if (response is! Map<String, dynamic> || response['owners'] is! List) {
      throw const ApiException('Invalid owners response from server.', 500);
    }

    final rawOwners = response['owners'] as List;
    final owners = rawOwners
        .whereType<Map<String, dynamic>>()
        .map(OwnerModel.fromJson)
        .toList();

    final paginationRaw = response['pagination'];
    final pagination = paginationRaw is Map<String, dynamic>
        ? PaginationInfo.fromJson(paginationRaw)
        : PaginationInfo(
            total: owners.length,
            page: page,
            limit: limit,
            totalPages: 1,
            hasNextPage: false,
            hasPrevPage: false,
          );

    return OwnersPageResult(owners: owners, pagination: pagination);
  }

  Future<OwnerModel> getOwnerById(String ownerId) async {
    final response = await apiClient.get(
      '${ApiConstants.adminOwners}/$ownerId',
    );

    if (response is! Map<String, dynamic> ||
        response['owner'] is! Map<String, dynamic>) {
      throw const ApiException('Invalid owner details response.', 500);
    }

    return OwnerModel.fromJson(response['owner'] as Map<String, dynamic>);
  }

  Future<OwnerModel> updateOwnerStatus({
    required String ownerId,
    required bool isActive,
  }) async {
    final response = await apiClient.patch(
      '${ApiConstants.adminOwners}/$ownerId/status',
      body: {'isActive': isActive},
    );

    if (response is! Map<String, dynamic> ||
        response['owner'] is! Map<String, dynamic>) {
      throw const ApiException(
        'Invalid owner status update response from server.',
        500,
      );
    }

    return OwnerModel.fromJson(response['owner'] as Map<String, dynamic>);
  }
}
