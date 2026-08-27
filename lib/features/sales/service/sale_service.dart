import 'package:akeray_owners/core/api/api_client.dart';
import 'models/sale_model.dart';

class SaleService {
  final ApiClient _apiClient = ApiClient();

  Future<List<SaleModel>> getSales({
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
        '/sales/get-sales',
        queryParameters: query,
      );

      if (response.data is Map<String, dynamic> && response.data['data'] is List) {
        return (response.data['data'] as List)
            .map((item) => SaleModel.fromJson(item))
            .toList();
      }
      return [];
    } catch (e) {
      throw _apiClient.getErrorMessage(e);
    }
  }

  Future<SaleStatsSummary> getSaleStats(List<SaleModel> sales) async {
    return SaleStatsSummary(totalSales: sales.length);
  }

  Future<SaleModel> createSale(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.dio.post(
        '/sales/create-sale',
        data: data,
      );
      return SaleModel.fromJson(response.data);
    } catch (e) {
      throw _apiClient.getErrorMessage(e);
    }
  }
}
