import 'package:flutter/foundation.dart';
import '../../service/parking_activity_service.dart';
import '../../service/models/parking_activity_model.dart';

class ParkingActivityProvider extends ChangeNotifier {
  final ParkingActivityService _parkingActivityService = ParkingActivityService();

  bool _isLoading = false;
  String? _errorMessage;
  List<ParkingActivityModel> _activities = [];
  ParkingActivityStatsSummary _stats = const ParkingActivityStatsSummary();
  bool _showArchived = false;
  String _searchQuery = '';
  String? _selectedParkingLotId;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<ParkingActivityModel> get activities => _activities;
  ParkingActivityStatsSummary get stats => _stats;
  bool get showArchived => _showArchived;
  String get searchQuery => _searchQuery;
  String? get selectedParkingLotId => _selectedParkingLotId;

  List<ParkingActivityModel> get filteredActivities {
    return _activities.where((a) {
      if (!_showArchived && a.isArchived) return false;
      if (_selectedParkingLotId != null && _selectedParkingLotId!.isNotEmpty && a.parkingLotId != _selectedParkingLotId) {
        return false;
      }
      if (_searchQuery.isEmpty) return true;
      return a.licensePlate.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          a.phoneNumber.contains(_searchQuery) ||
          a.parkingLotName.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  void setShowArchived(bool value) {
    _showArchived = value;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedParkingLotId(String? id) {
    _selectedParkingLotId = id;
    notifyListeners();
  }

  Future<void> fetchParkingActivities({String? ownerId}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _activities = await _parkingActivityService.getParkingActivities(
        ownerId: ownerId,
        parkingLotId: _selectedParkingLotId,
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        withArchived: true,
      );
      _stats = await _parkingActivityService.getParkingActivityStats(_activities);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<bool> createParkingActivity(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final act = await _parkingActivityService.createParkingActivity(data);
      _activities.insert(0, act);
      _stats = await _parkingActivityService.getParkingActivityStats(_activities);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}
