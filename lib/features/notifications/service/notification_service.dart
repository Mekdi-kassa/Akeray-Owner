import 'package:akeray_owners/core/api/api_client.dart';
import 'package:akeray_owners/core/api/api_endpoints.dart';
import 'models/notification_model.dart';

class NotificationService {
  final ApiClient _apiClient = ApiClient();

  Future<List<NotificationModel>> getNotifications({
    int skip = 0,
    int top = 50,
    String? userId,
    String? phoneNumber,
    String? ownerId,
  }) async {
    try {
      final response = await _apiClient.dio.get(
        ApiEndpoints.getMyNotifications,
        queryParameters: {'skip': skip, 'top': top},
      );

      if (response.data is Map<String, dynamic> && response.data['data'] is List) {
        var list = (response.data['data'] as List)
            .map((item) => NotificationModel.fromJson(item))
            .toList();

        // Strictly filter to notifications created by or explicitly received by this user/owner
        if ((userId != null && userId.isNotEmpty) || (phoneNumber != null && phoneNumber.isNotEmpty)) {
          list = list.where((n) {
            final isSender = (userId != null && n.createdBy == userId) ||
                (ownerId != null && n.ownerId == ownerId);
            final isReceiver = (userId != null && n.receiver == userId) ||
                (phoneNumber != null && n.receiver == phoneNumber) ||
                (userId != null && n.receivers.contains(userId)) ||
                (phoneNumber != null && n.receivers.contains(phoneNumber));

            return isSender || isReceiver;
          }).toList();
        }

        return list;
      }
      return [];
    } catch (e) {
      throw _apiClient.getErrorMessage(e);
    }
  }

  Future<bool> createNotification(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.dio.post(
        ApiEndpoints.createNotification,
        data: data,
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      throw _apiClient.getErrorMessage(e);
    }
  }
}
