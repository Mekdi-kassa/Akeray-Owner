import 'package:akeray_owners/core/api/api_client.dart';
import 'package:akeray_owners/core/api/api_endpoints.dart';
import 'models/billing_model.dart';

class BillingService {
  final ApiClient _apiClient = ApiClient();

  Future<List<BillingModel>> getBillings({
    int skip = 0,
    int top = 50,
    String? ownerId,
    String? ownerName,
    String? search,
    bool withArchived = false,
  }) async {
    try {
      final Map<String, dynamic> query = {
        'skip': skip,
        'top': top,
        'withArchived': withArchived,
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
        ApiEndpoints.getPayments,
        queryParameters: query,
      );

      if (response.data is Map<String, dynamic> && response.data['data'] is List) {
        return (response.data['data'] as List)
            .map((item) => BillingModel.fromJson(
                  item,
                  defaultOwnerName: ownerName ?? 'Mekdelawit Kassa',
                ))
            .toList();
      }
      return [];
    } catch (e) {
      throw _apiClient.getErrorMessage(e);
    }
  }

  Future<BillingStatsSummary> getBillingStats(List<BillingModel> billings) async {
    final int total = billings.length;
    int pending = 0;
    int successful = 0;
    int rejected = 0;

    for (var b in billings) {
      final st = b.status.toLowerCase();
      if (st == 'pending') {
        pending++;
      } else if (st == 'success' || st == 'successful' || st == 'completed' || st == 'paid') {
        successful++;
      } else if (st == 'rejected' || st == 'failed' || st == 'cancelled') {
        rejected++;
      }
    }

    return BillingStatsSummary(
      totalBillings: total,
      pendingBillings: pending,
      successfulBillings: successful,
      rejectedBillings: rejected,
    );
  }

  Future<BillingModel> payForOwnersBillManually(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.dio.post(
        ApiEndpoints.payForOwnersBillManually,
        data: data,
      );
      return BillingModel.fromJson(response.data);
    } catch (e) {
      throw _apiClient.getErrorMessage(e);
    }
  }
}
