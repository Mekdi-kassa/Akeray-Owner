import 'package:flutter/foundation.dart';
import '../../service/request_service.dart';
import '../../service/models/request_model.dart';

class RequestProvider extends ChangeNotifier {
  final RequestService _requestService = RequestService();

  bool _isLoading = false;
  String? _errorMessage;
  List<RequestModel> _requests = [];
  RequestStatsSummary _stats = const RequestStatsSummary();
  bool _showArchived = false;
  String _searchQuery = '';

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<RequestModel> get requests => _requests;
  RequestStatsSummary get stats => _stats;
  bool get showArchived => _showArchived;
  String get searchQuery => _searchQuery;

  List<RequestModel> get filteredRequests {
    return _requests.where((r) {
      if (!_showArchived && r.isArchived) return false;
      if (_searchQuery.isEmpty) return true;
      return r.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          r.description.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (r.tenantName != null && r.tenantName!.toLowerCase().contains(_searchQuery.toLowerCase())) ||
          (r.propertyName != null && r.propertyName!.toLowerCase().contains(_searchQuery.toLowerCase()));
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

  Future<void> fetchRequests({String? ownerId}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _requests = await _requestService.getRequests(
        ownerId: ownerId,
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        withArchived: true,
      );
      _stats = await _requestService.getRequestStats(_requests);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<bool> createRequest(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final request = await _requestService.createRequest(data);
      _requests.insert(0, request);
      _stats = await _requestService.getRequestStats(_requests);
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
