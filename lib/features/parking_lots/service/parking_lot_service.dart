import 'package:akeray_owners/core/api/api_client.dart';
import 'models/parking_lot_model.dart';

class ParkingLotService {
  final ApiClient _apiClient = ApiClient();

  Future<List<ParkingLotModel>> getParkingLots({
    int skip = 0,
    int top = 50,
    String? ownerId,
    List<String>? ownerPropertyIds,
    String? search,
    bool withArchived = false,
  }) async {
    try {
      final Map<String, dynamic> query = {
        'skip': skip,
        'top': top,
        'withArchived': withArchived,
        'includes[0]': 'property',
      };

      if (search != null && search.isNotEmpty) {
        query['search'] = search;
      }

      final response = await _apiClient.dio.get(
        '/parking-lots/get-parkings',
        queryParameters: query,
      );

      if (response.data is Map<String, dynamic> && response.data['data'] is List) {
        var rawList = response.data['data'] as List;

        // Scope to owner
        if (ownerId != null && ownerId.isNotEmpty) {
          rawList = rawList.where((item) {
            if (item is Map<String, dynamic>) {
              if (item['property'] is Map<String, dynamic> &&
                  item['property']['ownerId'] != null) {
                return item['property']['ownerId'] == ownerId;
              }
              if (ownerPropertyIds != null && ownerPropertyIds.isNotEmpty) {
                return ownerPropertyIds.contains(item['propertyId']);
              }
            }
            return false;
          }).toList();
        }

        return rawList.map((item) => ParkingLotModel.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      throw _apiClient.getErrorMessage(e);
    }
  }

  Future<ParkingLotStatsSummary> getParkingLotStats(List<ParkingLotModel> lots) async {
    return ParkingLotStatsSummary(totalParkingLots: lots.length);
  }

  Future<ParkingLotModel> createParkingLot(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.dio.post(
        '/parking-lots/create-parking',
        data: data,
      );
      return ParkingLotModel.fromJson(response.data);
    } catch (e) {
      throw _apiClient.getErrorMessage(e);
    }
  }
}
