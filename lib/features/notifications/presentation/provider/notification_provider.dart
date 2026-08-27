import 'package:flutter/foundation.dart';
import '../../service/notification_service.dart';
import '../../service/models/notification_model.dart';

class NotificationProvider extends ChangeNotifier {
  final NotificationService _notificationService = NotificationService();

  bool _isLoading = false;
  String? _errorMessage;
  List<NotificationModel> _notifications = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<NotificationModel> get notifications => _notifications;

  Future<void> fetchNotifications({
    String? userId,
    String? phoneNumber,
    String? ownerId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _notifications = await _notificationService.getNotifications(
        userId: userId,
        phoneNumber: phoneNumber,
        ownerId: ownerId,
      );
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<bool> sendBroadcast(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _notificationService.createNotification(data);
      if (success) {
        final newNotif = NotificationModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: data['title']?.toString() ?? 'Notification',
          body: data['body']?.toString() ?? '',
          type: data['type']?.toString(),
          method: data['method']?.toString(),
          ownerId: data['ownerId']?.toString(),
          createdBy: data['ownerId']?.toString(),
          createdAt: DateTime.now().toIso8601String(),
        );
        _notifications.insert(0, newNotif);
      }
      _isLoading = false;
      notifyListeners();
      return success;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}
