import 'package:akeray_owners/core/api/api_client.dart';
import 'models/parking_activity_model.dart';

class ParkingActivityService {
  final ApiClient _apiClient = ApiClient();

  Future<List<ParkingActivityModel>> getParkingActivities({
    int skip = 0,
    int top = 50,
    String? ownerId,
    List<String>? ownerParkingLotIds,
    String? parkingLotId,
    String? search,
    bool withArchived = false,
  }) async {
    try {
      final Map<String, dynamic> query = {
        'skip': skip,
        'top': top,
        'withArchived': withArchived,
        'includes[0]': 'parkingLot',
        'includes[1]': 'parkingLot.property',
      };

      if (parkingLotId != null && parkingLotId.isNotEmpty) {
        query['filter[0][0][field]'] = 'parkingLotId';
        query['filter[0][0][operator]'] = '=';
        query['filter[0][0][value]'] = parkingLotId;
      }

      if (search != null && search.isNotEmpty) {
        query['search'] = search;
      }

      final response = await _apiClient.dio.get(
        '/parking-lots/get-parking-activities',
        queryParameters: query,
      );

      if (response.data is Map<String, dynamic> && response.data['data'] is List) {
        var rawList = response.data['data'] as List;

        // Scope to owner
        if (ownerId != null && ownerId.isNotEmpty) {
          rawList = rawList.where((item) {
            if (item is Map<String, dynamic>) {
              if (item['parkingLot'] is Map<String, dynamic>) {
                final lot = item['parkingLot'] as Map<String, dynamic>;
                if (lot['property'] is Map<String, dynamic> &&
                    lot['property']['ownerId'] != null) {
                  return lot['property']['ownerId'] == ownerId;
                }
              }
              if (ownerParkingLotIds != null) {
                return ownerParkingLotIds.contains(item['parkingLotId']);
              }
            }
            return false;
          }).toList();
        }

        return rawList.map((item) => ParkingActivityModel.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      throw _apiClient.getErrorMessage(e);
    }
  }

  Future<ParkingActivityStatsSummary> getParkingActivityStats(List<ParkingActivityModel> list) async {
    return ParkingActivityStatsSummary(totalParkingActivities: list.length);
  }

  Future<ParkingActivityModel> createParkingActivity(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.dio.post(
        '/parking-lots/create-parking-activity',
        data: data,
      );
      return ParkingActivityModel.fromJson(response.data);
    } catch (e) {
      throw _apiClient.getErrorMessage(e);
    }
  }
}
