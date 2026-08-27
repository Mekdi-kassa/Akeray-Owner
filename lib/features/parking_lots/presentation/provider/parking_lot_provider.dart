import 'package:flutter/foundation.dart';
import '../../service/parking_lot_service.dart';
import '../../service/models/parking_lot_model.dart';

class ParkingLotProvider extends ChangeNotifier {
  final ParkingLotService _parkingLotService = ParkingLotService();

  bool _isLoading = false;
  String? _errorMessage;
  List<ParkingLotModel> _parkingLots = [];
  ParkingLotStatsSummary _stats = const ParkingLotStatsSummary();
  bool _showArchived = false;
  String _searchQuery = '';

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<ParkingLotModel> get parkingLots => _parkingLots;
  ParkingLotStatsSummary get stats => _stats;
  bool get showArchived => _showArchived;
  String get searchQuery => _searchQuery;

  List<ParkingLotModel> get filteredParkingLots {
    return _parkingLots.where((p) {
      if (!_showArchived && p.isArchived) return false;
      if (_searchQuery.isEmpty) return true;
      return p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.propertyName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.totalSlots.toString().contains(_searchQuery);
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

  Future<void> fetchParkingLots({String? ownerId}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _parkingLots = await _parkingLotService.getParkingLots(
        ownerId: ownerId,
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        withArchived: true,
      );
      _stats = await _parkingLotService.getParkingLotStats(_parkingLots);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<bool> createParkingLot(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final lot = await _parkingLotService.createParkingLot(data);
      _parkingLots.insert(0, lot);
      _stats = await _parkingLotService.getParkingLotStats(_parkingLots);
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
