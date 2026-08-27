import 'package:flutter/foundation.dart';
import '../../service/billing_service.dart';
import '../../service/models/billing_model.dart';

class BillingProvider extends ChangeNotifier {
  final BillingService _billingService = BillingService();

  bool _isLoading = false;
  String? _errorMessage;
  List<BillingModel> _billings = [];
  BillingStatsSummary _stats = const BillingStatsSummary();
  bool _showArchived = false;
  String _searchQuery = '';
  int _currentPage = 1;
  int _pageSize = 10;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<BillingModel> get billings => _billings;
  BillingStatsSummary get stats => _stats;
  bool get showArchived => _showArchived;
  String get searchQuery => _searchQuery;
  int get currentPage => _currentPage;
  int get pageSize => _pageSize;

  List<BillingModel> get filteredBillings {
    return _billings.where((b) {
      if (!_showArchived && b.isArchived) return false;
      if (_searchQuery.isEmpty) return true;
      return b.ownerName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          b.amount.toString().contains(_searchQuery) ||
          b.status.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          b.paymentMethod.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  void setShowArchived(bool value) {
    _showArchived = value;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _currentPage = 1;
    notifyListeners();
  }

  void setPage(int page) {
    _currentPage = page;
    notifyListeners();
  }

  void setPageSize(int size) {
    _pageSize = size;
    _currentPage = 1;
    notifyListeners();
  }

  Future<void> fetchBillings({String? ownerId, String? ownerName}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _billings = await _billingService.getBillings(
        ownerId: ownerId,
        ownerName: ownerName,
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        withArchived: true,
      );
      _stats = await _billingService.getBillingStats(_billings);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }
}
