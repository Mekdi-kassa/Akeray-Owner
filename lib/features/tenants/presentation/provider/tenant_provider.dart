import 'package:flutter/foundation.dart';
import '../../service/tenant_service.dart';
import '../../service/models/tenant_model.dart';

class TenantProvider extends ChangeNotifier {
  final TenantService _tenantService = TenantService();

  bool _isLoading = false;
  String? _errorMessage;
  List<TenantModel> _tenants = [];
  TenantStatsSummary _stats = const TenantStatsSummary();
  bool _showArchived = false;
  String _searchQuery = '';

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<TenantModel> get tenants => _tenants;
  TenantStatsSummary get stats => _stats;
  bool get showArchived => _showArchived;
  String get searchQuery => _searchQuery;

  List<TenantModel> get filteredTenants {
    return _tenants.where((t) {
      if (!_showArchived && t.isArchived) return false;
      if (_searchQuery.isEmpty) return true;
      return t.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          t.phoneNumber.contains(_searchQuery) ||
          t.email.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (t.propertyName != null && t.propertyName!.toLowerCase().contains(_searchQuery.toLowerCase()));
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

  Future<void> fetchTenants({String? ownerId}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _tenants = await _tenantService.getTenants(
        ownerId: ownerId,
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        withArchived: true,
      );
      _stats = await _tenantService.getTenantStats(_tenants);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<bool> createTenant(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final tenant = await _tenantService.createTenant(data);
      _tenants.insert(0, tenant);
      _stats = await _tenantService.getTenantStats(_tenants);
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
