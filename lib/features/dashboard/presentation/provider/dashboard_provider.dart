import 'package:flutter/foundation.dart';
import '../../service/dashboard_service.dart';
import '../../service/models/dashboard_model.dart';

class DashboardProvider extends ChangeNotifier {
  final DashboardService _dashboardService = DashboardService();

  bool _isLoading = false;
  String? _errorMessage;
  DashboardStats _stats = DashboardStats();

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  DashboardStats get stats => _stats;

  Future<void> fetchDashboardStats({String? ownerId}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _stats = await _dashboardService.getDashboardStats(ownerId: ownerId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }
}
