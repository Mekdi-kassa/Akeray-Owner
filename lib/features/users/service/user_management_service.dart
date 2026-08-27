import 'package:akeray_owners/core/api/api_client.dart';
import 'models/user_management_model.dart';

class UserManagementService {
  final ApiClient _apiClient = ApiClient();

  Future<List<UserAccountModel>> getUsers({
    int skip = 0,
    int top = 50,
    String? search,
    bool withArchived = false,
  }) async {
    try {
      final Map<String, dynamic> query = {
        'skip': skip,
        'top': top,
        'withArchived': withArchived,
        'includes[0]': 'role',
      };

      if (search != null && search.isNotEmpty) {
        query['search'] = search;
      }

      final response = await _apiClient.dio.get(
        '/users/get-users',
        queryParameters: query,
      );

      if (response.data is Map<String, dynamic> && response.data['data'] is List) {
        return (response.data['data'] as List)
            .map((u) => UserAccountModel.fromJson(u))
            .toList();
      }
      return [];
    } catch (e) {
      throw _apiClient.getErrorMessage(e);
    }
  }

  Future<UserStatsSummary> getUserStats(List<UserAccountModel> users) async {
    final int total = users.length;
    final int active = users.where((u) => u.enabled && !u.isArchived).length;
    final int inactive = total - active;

    return UserStatsSummary(
      totalUsers: total,
      activeUsers: active,
      inactiveUsers: inactive,
    );
  }

  Future<UserAccountModel> createUser(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.dio.post(
        '/users/create-user',
        data: data,
      );
      return UserAccountModel.fromJson(response.data);
    } catch (e) {
      throw _apiClient.getErrorMessage(e);
    }
  }

  Future<bool> activateOrBlockUser(String id) async {
    try {
      final response = await _apiClient.dio.post('/users/activate-or-block-user/$id');
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      throw _apiClient.getErrorMessage(e);
    }
  }
}
