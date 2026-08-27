import 'package:flutter/foundation.dart';
import '../../service/lease_service.dart';
import '../../service/models/lease_model.dart';
import 'package:akeray_owners/core/utils/file_saver.dart';

class LeaseProvider extends ChangeNotifier {
  final LeaseService _leaseService = LeaseService();

  bool _isLoading = false;
  String? _errorMessage;
  List<LeaseModel> _leases = [];
  LeaseStatsSummary _stats = const LeaseStatsSummary();
  bool _showArchived = false;
  String _searchQuery = '';

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<LeaseModel> get leases => _leases;
  LeaseStatsSummary get stats => _stats;
  bool get showArchived => _showArchived;
  String get searchQuery => _searchQuery;

  List<LeaseModel> get filteredLeases {
    return _leases.where((l) {
      if (!_showArchived && l.isArchived) return false;
      if (_searchQuery.isEmpty) return true;
      return (l.tenantName != null && l.tenantName!.toLowerCase().contains(_searchQuery.toLowerCase())) ||
          (l.propertyName != null && l.propertyName!.toLowerCase().contains(_searchQuery.toLowerCase())) ||
          (l.unitName != null && l.unitName!.toLowerCase().contains(_searchQuery.toLowerCase())) ||
          l.id.toLowerCase().contains(_searchQuery.toLowerCase());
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

  Future<void> fetchLeases({String? ownerId}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _leases = await _leaseService.getLeases(
        ownerId: ownerId,
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        withArchived: true,
      );
      _stats = await _leaseService.getLeaseStats(_leases);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<bool> createLease(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final lease = await _leaseService.createLease(data);
      _leases.insert(0, lease);
      _stats = await _leaseService.getLeaseStats(_leases);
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

  Future<bool> createRentIncrease(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _leaseService.createRentIncrease(data);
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

  Future<bool> createManagementFeeIncrease(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _leaseService.createManagementFeeIncrease(data);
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

  Future<bool> sendUtilityFeeReminder({
    required String ownerId,
    required List<String> months,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _leaseService.sendUtilityFeeReminder(
        ownerId: ownerId,
        months: months,
      );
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

  Future<bool> exportLeases({String? ownerId}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final bytes = await _leaseService.exportLeases(ownerId: ownerId);
      if (bytes.isNotEmpty) {
        final dateStr = DateTime.now().toIso8601String().substring(0, 10);
        FileSaver.save(
          bytes: bytes,
          fileName: 'akeray_leases_$dateStr.xlsx',
        );
      }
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
