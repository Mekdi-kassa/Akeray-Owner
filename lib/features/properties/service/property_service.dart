import 'package:akeray_owners/core/api/api_client.dart';
import 'package:akeray_owners/core/api/api_endpoints.dart';
import 'models/property_model.dart';

class PropertyService {
  final ApiClient _apiClient = ApiClient();

  Future<List<PropertyModel>> getProperties({
    int skip = 0,
    int top = 50,
    String? ownerId,
  }) async {
    try {
      final Map<String, dynamic> query = {
        'skip': skip,
        'top': top,
        'includes[0]': 'units',
      };

      if (ownerId != null && ownerId.isNotEmpty) {
        query['filter[0][0][field]'] = 'ownerId';
        query['filter[0][0][operator]'] = '=';
        query['filter[0][0][value]'] = ownerId;
      }

      final response = await _apiClient.dio.get(
        ApiEndpoints.getProperties,
        queryParameters: query,
      );

      if (response.data is Map<String, dynamic> && response.data['data'] is List) {
        return (response.data['data'] as List)
            .map((item) => PropertyModel.fromJson(item))
            .toList();
      }
      return [];
    } catch (e) {
      throw _apiClient.getErrorMessage(e);
    }
  }

  Future<PropertyStatsSummary> getPropertyStats({
    String? ownerId,
    List<PropertyModel>? cachedProperties,
  }) async {
    try {
      final properties = cachedProperties ?? await getProperties(ownerId: ownerId);
      final int total = properties.length;
      final int activeProps = properties.where((p) => p.enabled || p.status.toLowerCase() == 'active').length;
      final int inactiveProps = total - activeProps;

      int activeUnitsCount = 0;
      int deactivatedUnitsCount = 0;

      for (var p in properties) {
        for (var u in p.units) {
          if (u.enabled) {
            activeUnitsCount++;
          } else {
            deactivatedUnitsCount++;
          }
        }
      }

      // Also try fetching units count from unit endpoint if available
      try {
        final unitRes = await _apiClient.dio.get(
          ApiEndpoints.getUnits,
          queryParameters: {'skip': 0, 'top': 50},
        );
        if (unitRes.data is Map<String, dynamic> && unitRes.data['data'] is List) {
          final List unitsList = unitRes.data['data'];
          if (unitsList.isNotEmpty) {
            activeUnitsCount = unitsList.where((u) => u['enabled'] != false).length;
            deactivatedUnitsCount = unitsList.length - activeUnitsCount;
          }
        }
      } catch (_) {}

      return PropertyStatsSummary(
        totalProperties: total,
        activeProperties: activeProps,
        inactiveProperties: inactiveProps,
        activeUnits: activeUnitsCount,
        deactivatedUnits: deactivatedUnitsCount,
      );
    } catch (_) {
      return const PropertyStatsSummary();
    }
  }

  Future<PropertyModel> getProperty(String id) async {
    try {
      final response = await _apiClient.dio.get('${ApiEndpoints.getProperty}/$id?includes[0]=units');
      return PropertyModel.fromJson(response.data);
    } catch (e) {
      throw _apiClient.getErrorMessage(e);
    }
  }

  Future<PropertyModel> createProperty(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.dio.post(
        ApiEndpoints.createProperty,
        data: data,
      );
      return PropertyModel.fromJson(response.data);
    } catch (e) {
      throw _apiClient.getErrorMessage(e);
    }
  }

  Future<UnitModel> addUnit(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.dio.post(
        ApiEndpoints.addUnit,
        data: data,
      );
      return UnitModel.fromJson(response.data);
    } catch (e) {
      throw _apiClient.getErrorMessage(e);
    }
  }
}
