import 'package:flutter/foundation.dart';
import '../../service/sale_service.dart';
import '../../service/models/sale_model.dart';

class SaleProvider extends ChangeNotifier {
  final SaleService _saleService = SaleService();

  bool _isLoading = false;
  String? _errorMessage;
  List<SaleModel> _sales = [];
  SaleStatsSummary _stats = const SaleStatsSummary();
  bool _showArchived = false;
  String _searchQuery = '';

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<SaleModel> get sales => _sales;
  SaleStatsSummary get stats => _stats;
  bool get showArchived => _showArchived;
  String get searchQuery => _searchQuery;

  List<SaleModel> get filteredSales {
    return _sales.where((s) {
      if (!_showArchived && s.isArchived) return false;
      if (_searchQuery.isEmpty) return true;
      return s.buyerName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          s.buyerPhone.contains(_searchQuery) ||
          s.propertyName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          s.unitName.toLowerCase().contains(_searchQuery.toLowerCase());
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

  Future<void> fetchSales({String? ownerId}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _sales = await _saleService.getSales(
        ownerId: ownerId,
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        withArchived: true,
      );
      _stats = await _saleService.getSaleStats(_sales);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<bool> createSale(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final sale = await _saleService.createSale(data);
      _sales.insert(0, sale);
      _stats = await _saleService.getSaleStats(_sales);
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
