import 'package:dio/dio.dart';
import 'package:akeray_owners/core/api/api_client.dart';
import 'package:akeray_owners/core/api/api_endpoints.dart';
import 'models/lease_model.dart';
import 'models/rent_increase_model.dart';
import 'models/management_fee_increase_model.dart';

class LeaseService {
  final ApiClient _apiClient = ApiClient();

  Future<List<LeaseModel>> getLeases({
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
        'includes[0]': 'tenant',
        'includes[1]': 'unit',
        'includes[2]': 'unit.property',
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
        ApiEndpoints.getLeases,
        queryParameters: query,
      );

      if (response.data is Map<String, dynamic> && response.data['data'] is List) {
        return (response.data['data'] as List)
            .map((item) => LeaseModel.fromJson(item))
            .toList();
      }
      return [];
    } catch (e) {
      throw _apiClient.getErrorMessage(e);
    }
  }

  Future<LeaseStatsSummary> getLeaseStats(List<LeaseModel> leases) async {
    final int total = leases.length;
    int pending = 0;
    int active = 0;
    int expired = 0;
    int terminated = 0;

    for (var l in leases) {
      final st = l.status.toLowerCase();
      if (st == 'pending') {
        pending++;
      } else if (st == 'active' || l.enabled) {
        active++;
      } else if (st == 'expired') {
        expired++;
      } else if (st == 'terminated' || st == 'cancelled' || !l.enabled) {
        terminated++;
      }
    }

    return LeaseStatsSummary(
      totalLeases: total,
      pendingLeases: pending,
      activeLeases: active,
      expiredLeases: expired,
      terminatedLeases: terminated,
    );
  }

  Future<LeaseModel> createLease(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.dio.post(
        ApiEndpoints.createLease,
        data: data,
      );
      return LeaseModel.fromJson(response.data);
    } catch (e) {
      throw _apiClient.getErrorMessage(e);
    }
  }

  Future<RentIncreaseModel> createRentIncrease(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.dio.post(
        ApiEndpoints.createRentIncrease,
        data: data,
      );
      return RentIncreaseModel.fromJson(response.data);
    } catch (e) {
      throw _apiClient.getErrorMessage(e);
    }
  }

  Future<ManagementFeeIncreaseModel> createManagementFeeIncrease(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.dio.post(
        ApiEndpoints.createManagementFeeIncrease,
        data: data,
      );
      return ManagementFeeIncreaseModel.fromJson(response.data);
    } catch (e) {
      throw _apiClient.getErrorMessage(e);
    }
  }

  Future<bool> sendUtilityFeeReminder({
    required String ownerId,
    required List<String> months,
  }) async {
    try {
      final response = await _apiClient.dio.post(
        ApiEndpoints.sendUtilityFeeReminder,
        data: {
          'ownerId': ownerId,
          'months': months,
        },
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      throw _apiClient.getErrorMessage(e);
    }
  }

  Future<List<int>> exportLeases({String? ownerId}) async {
    try {
      final Map<String, dynamic> query = {};
      if (ownerId != null && ownerId.isNotEmpty) {
        query['filter[0][0][field]'] = 'ownerId';
        query['filter[0][0][operator]'] = '=';
        query['filter[0][0][value]'] = ownerId;
      }

      final response = await _apiClient.dio.get<List<dynamic>>(
        ApiEndpoints.exportLeases,
        queryParameters: query,
        options: Options(responseType: ResponseType.bytes),
      );

      if (response.data is List) {
        return List<int>.from(response.data as List);
      }
      return [];
    } catch (e) {
      throw _apiClient.getErrorMessage(e);
    }
  }
}
