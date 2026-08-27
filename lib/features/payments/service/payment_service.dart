import 'package:intl/intl.dart';
import 'package:akeray_owners/core/api/api_client.dart';
import 'package:akeray_owners/core/api/api_endpoints.dart';
import 'models/payment_model.dart';

class PaymentService {
  final ApiClient _apiClient = ApiClient();

  Future<List<PaymentModel>> getPayments({
    int skip = 0,
    int top = 50,
    String? ownerId,
    String? search,
    bool withArchived = false,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final Map<String, dynamic> query = {
        'skip': skip,
        'top': top,
        'withArchived': withArchived,
        'includes[0]': 'tenant',
        'includes[1]': 'lease',
        'includes[2]': 'lease.unit',
        'includes[3]': 'lease.unit.property',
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
        var list = (response.data['data'] as List)
            .map((item) => PaymentModel.fromJson(item))
            .toList();

        if (startDate != null && endDate != null) {
          list = list.where((p) {
            if (p.paymentDate.isEmpty) return true;
            try {
              final d = DateTime.parse(p.paymentDate);
              return d.isAfter(startDate.subtract(const Duration(days: 1))) &&
                  d.isBefore(endDate.add(const Duration(days: 1)));
            } catch (_) {
              return true;
            }
          }).toList();
        }

        return list;
      }
      return [];
    } catch (e) {
      throw _apiClient.getErrorMessage(e);
    }
  }

  Future<PaymentStatsSummary> getPaymentStats(
    List<PaymentModel> payments, {
    String? ownerId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final int total = payments.length;
    int pending = 0;
    int successful = 0;
    int rejected = 0;
    num collected = 0;
    num expected = 0;

    for (var p in payments) {
      final st = p.status.toLowerCase();
      if (st == 'pending') {
        pending++;
      } else if (st == 'completed' || st == 'success' || st == 'successful' || st == 'paid') {
        successful++;
        collected += p.amount;
      } else if (st == 'rejected' || st == 'failed' || st == 'cancelled') {
        rejected++;
      }
    }

    final start = startDate ?? DateTime(DateTime.now().year, DateTime.now().month, 1);
    final end = endDate ?? DateTime(DateTime.now().year, DateTime.now().month + 1, 0);

    final startIso = start.toIso8601String();
    final endIso = end.toIso8601String();

    // Query period payments from API
    try {
      final Map<String, dynamic> query = {
        'startDate': startIso,
        'endDate': endIso,
      };
      if (ownerId != null && ownerId.isNotEmpty) {
        query['ownerId'] = ownerId;
      }

      final expRes = await _apiClient.dio.get(
        '/leases/get-total-lease-payments-for-period',
        queryParameters: query,
      );

      if (expRes.data is Map<String, dynamic>) {
        if (expRes.data['total'] is num) {
          expected = expRes.data['total'];
        } else if (expRes.data['data'] is num) {
          expected = expRes.data['data'];
        }
      }
    } catch (_) {
      // Fallback: sum up payments in that range
      if (expected == 0) {
        expected = collected > 0 ? collected : 0;
      }
    }

    final dateFormat = DateFormat('MMM d, yyyy');
    final dateRangeStr = '${dateFormat.format(start)} – ${dateFormat.format(end)}';

    return PaymentStatsSummary(
      totalPayments: total,
      pendingPayments: pending,
      successfulPayments: successful,
      rejectedPayments: rejected,
      expectedLeasePayment: expected,
      collectedLeasePayment: collected,
      dateRange: dateRangeStr,
    );
  }

  Future<PaymentModel> recordPayment(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.dio.post(
        ApiEndpoints.createPayment,
        data: data,
      );
      return PaymentModel.fromJson(response.data);
    } catch (e) {
      throw _apiClient.getErrorMessage(e);
    }
  }
}
