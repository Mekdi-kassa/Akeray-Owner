import 'package:akeray_owners/core/api/api_client.dart';
import 'package:akeray_owners/core/api/api_endpoints.dart';
import 'models/tenant_model.dart';

class TenantService {
  final ApiClient _apiClient = ApiClient();

  Future<List<TenantModel>> getTenants({
    int skip = 0,
    int top = 50,
    String? ownerId,
    String? search,
    bool withArchived = false,
  }) async {
    try {
      final Map<String, dynamic> query = {
        'skip': skip,
        'top': top,
        'withArchived': withArchived,
        'includes[0]': 'unit',
        'includes[1]': 'unit.property',
      };

      if (ownerId != null && ownerId.isNotEmpty) {
        query['filter[0][0][field]'] = 'ownerId';
        query['filter[0][0][operator]'] = '=';
        query['filter[0][0][value]'] = ownerId;
      }

      if (search != null && search.isNotEmpty) {
        query['search'] = search;
      }

      final response = await _apiClient.dio.get(
        ApiEndpoints.getTenants,
        queryParameters: query,
      );

      if (response.data is Map<String, dynamic> && response.data['data'] is List) {
        return (response.data['data'] as List)
            .map((item) => TenantModel.fromJson(item))
            .toList();
      }
      return [];
    } catch (e) {
      throw _apiClient.getErrorMessage(e);
    }
  }

  Future<TenantStatsSummary> getTenantStats(List<TenantModel> tenants) async {
    final int total = tenants.length;
    final int active = tenants.where((t) => t.enabled && !t.isArchived).length;
    final int inactive = total - active;

    return TenantStatsSummary(
      totalTenants: total,
      activeTenants: active,
      inactiveTenants: inactive,
    );
  }

  Future<TenantModel> createTenant(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.dio.post(
        ApiEndpoints.createTenant,
        data: data,
      );
      return TenantModel.fromJson(response.data);
    } catch (e) {
      throw _apiClient.getErrorMessage(e);
    }
  }
}
