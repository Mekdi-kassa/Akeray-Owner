import 'package:akeray_owners/core/api/api_client.dart';
import 'package:akeray_owners/core/api/api_endpoints.dart';
import 'models/dashboard_model.dart';

class DashboardService {
  final ApiClient _apiClient = ApiClient();

  Future<DashboardStats> getDashboardStats({String? ownerId}) async {
    int totalProps = 0;
    int totalUnits = 0;
    int occupiedUnits = 0;
    int vacantUnits = 0;
    int totalTenants = 0;
    int activeLeases = 0;
    List<ActivityItem> activities = [];
    List<UpcomingPaymentItem> upcoming = [];

    // 1. Fetch properties count
    try {
      final propRes = await _apiClient.dio.get(
        ApiEndpoints.getProperties,
        queryParameters: {'skip': 0, 'top': 1},
      );
      if (propRes.data is Map<String, dynamic>) {
        totalProps = propRes.data['count'] ?? 0;
      }
    } catch (_) {}

    // 2. Fetch units count
    try {
      final unitRes = await _apiClient.dio.get(
        ApiEndpoints.getUnits,
        queryParameters: {'skip': 0, 'top': 1},
      );
      if (unitRes.data is Map<String, dynamic>) {
        totalUnits = unitRes.data['count'] ?? 0;
      }
    } catch (_) {}

    // 3. Fetch tenants count
    try {
      final tenantRes = await _apiClient.dio.get(
        ApiEndpoints.getTenants,
        queryParameters: {'skip': 0, 'top': 1},
      );
      if (tenantRes.data is Map<String, dynamic>) {
        totalTenants = tenantRes.data['count'] ?? 0;
      }
    } catch (_) {}

    // 4. Fetch leases count
    try {
      final leaseRes = await _apiClient.dio.get(
        ApiEndpoints.getLeases,
        queryParameters: {'skip': 0, 'top': 1},
      );
      if (leaseRes.data is Map<String, dynamic>) {
        activeLeases = leaseRes.data['count'] ?? 0;
      }
    } catch (_) {}

    // 5. Fetch activities
    try {
      final actRes = await _apiClient.dio.get(
        ApiEndpoints.getActivities,
        queryParameters: {'skip': 0, 'top': 5},
      );
      if (actRes.data is Map<String, dynamic> && actRes.data['data'] is List) {
        activities = (actRes.data['data'] as List)
            .map((item) => ActivityItem.fromJson(item))
            .toList();
      }
    } catch (_) {}

    // 6. Fetch upcoming / due payments
    try {
      final dueRes = await _apiClient.dio.get('/tenant-payments/due');
      if (dueRes.data is Map<String, dynamic> && dueRes.data['data'] is List) {
        upcoming = (dueRes.data['data'] as List)
            .map((item) => UpcomingPaymentItem.fromJson(item))
            .toList();
      } else if (dueRes.data is List) {
        upcoming = (dueRes.data as List)
            .map((item) => UpcomingPaymentItem.fromJson(item))
            .toList();
      }
    } catch (_) {
      // If endpoint returns empty or 404, fallback to checking expiring leases
      try {
        final expiringRes = await _apiClient.dio.get(
          ApiEndpoints.getExpiringLeases,
          queryParameters: {'skip': 0, 'top': 10, 'includes[0]': 'tenant', 'includes[1]': 'unit'},
        );
        if (expiringRes.data is Map<String, dynamic> && expiringRes.data['data'] is List) {
          upcoming = (expiringRes.data['data'] as List)
              .map((item) => UpcomingPaymentItem.fromJson(item))
              .toList();
        }
      } catch (_) {}
    }

    return DashboardStats(
      totalProperties: totalProps,
      totalUnits: totalUnits,
      occupiedUnits: occupiedUnits,
      vacantUnits: vacantUnits,
      totalTenants: totalTenants,
      activeLeases: activeLeases,
      recentActivities: activities,
      upcomingPayments: upcoming,
    );
  }
}
