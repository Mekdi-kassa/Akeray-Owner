import 'package:akeray_owners/core/api/api_client.dart';
import 'package:akeray_owners/core/api/api_endpoints.dart';
import 'models/request_model.dart';

class RequestService {
  final ApiClient _apiClient = ApiClient();

  Future<List<RequestModel>> getRequests({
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
        'includes[2]': 'tenant',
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
        ApiEndpoints.getRequests,
        queryParameters: query,
      );

      if (response.data is Map<String, dynamic> && response.data['data'] is List) {
        return (response.data['data'] as List)
            .map((item) => RequestModel.fromJson(item))
            .toList();
      }
      return [];
    } catch (e) {
      throw _apiClient.getErrorMessage(e);
    }
  }

  Future<RequestStatsSummary> getRequestStats(List<RequestModel> requests) async {
    final int total = requests.length;
    int active = 0;
    int inactive = 0;

    for (var r in requests) {
      final st = r.status.toLowerCase();
      if (st == 'completed' || st == 'cancelled' || st == 'closed' || !r.enabled || r.isArchived) {
        inactive++;
      } else {
        active++;
      }
    }

    return RequestStatsSummary(
      totalRequests: total,
      activeRequests: active,
      inactiveRequests: inactive,
    );
  }

  Future<RequestModel> createRequest(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.dio.post(
        ApiEndpoints.createRequest,
        data: data,
      );
      return RequestModel.fromJson(response.data);
    } catch (e) {
      throw _apiClient.getErrorMessage(e);
    }
  }
}
