import 'package:flutter/foundation.dart';
import '../../service/payment_service.dart';
import '../../service/models/payment_model.dart';

class PaymentProvider extends ChangeNotifier {
  final PaymentService _paymentService = PaymentService();

  bool _isLoading = false;
  String? _errorMessage;
  List<PaymentModel> _payments = [];
  PaymentStatsSummary _stats = const PaymentStatsSummary();
  bool _showArchived = false;
  String _searchQuery = '';
  DateTime? _startDate;
  DateTime? _endDate;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<PaymentModel> get payments => _payments;
  PaymentStatsSummary get stats => _stats;
  bool get showArchived => _showArchived;
  String get searchQuery => _searchQuery;
  DateTime? get startDate => _startDate;
  DateTime? get endDate => _endDate;

  List<PaymentModel> get filteredPayments {
    return _payments.where((p) {
      if (!_showArchived && p.isArchived) return false;
      if (_searchQuery.isEmpty) return true;
      return (p.tenantName != null && p.tenantName!.toLowerCase().contains(_searchQuery.toLowerCase())) ||
          (p.propertyName != null && p.propertyName!.toLowerCase().contains(_searchQuery.toLowerCase())) ||
          (p.transactionReference != null && p.transactionReference!.toLowerCase().contains(_searchQuery.toLowerCase())) ||
          p.paymentMethod.toLowerCase().contains(_searchQuery.toLowerCase());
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

  Future<void> setDateRange(DateTime start, DateTime end, {String? ownerId}) async {
    _startDate = start;
    _endDate = end;
    await fetchPayments(ownerId: ownerId);
  }

  Future<void> fetchPayments({String? ownerId}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _payments = await _paymentService.getPayments(
        ownerId: ownerId,
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        withArchived: true,
        startDate: _startDate,
        endDate: _endDate,
      );
      _stats = await _paymentService.getPaymentStats(
        _payments,
        ownerId: ownerId,
        startDate: _startDate,
        endDate: _endDate,
      );
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<bool> recordPayment(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final payment = await _paymentService.recordPayment(data);
      _payments.insert(0, payment);
      _stats = await _paymentService.getPaymentStats(_payments);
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
