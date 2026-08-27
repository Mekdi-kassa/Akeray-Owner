import 'package:flutter/foundation.dart';
import '../../service/user_management_service.dart';
import '../../service/models/user_management_model.dart';

class UserManagementProvider extends ChangeNotifier {
  final UserManagementService _userService = UserManagementService();

  bool _isLoading = false;
  String? _errorMessage;
  List<UserAccountModel> _users = [];
  UserStatsSummary _stats = const UserStatsSummary();
  bool _showArchived = false;
  String _searchQuery = '';

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<UserAccountModel> get users => _users;
  UserStatsSummary get stats => _stats;
  bool get showArchived => _showArchived;
  String get searchQuery => _searchQuery;

  List<UserAccountModel> get filteredUsers {
    return _users.where((u) {
      if (!_showArchived && u.isArchived) return false;
      if (_searchQuery.isEmpty) return true;
      return u.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          u.phoneNumber.contains(_searchQuery) ||
          u.email.toLowerCase().contains(_searchQuery.toLowerCase());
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

  Future<void> fetchUsers() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _users = await _userService.getUsers(
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        withArchived: true,
      );
      _stats = await _userService.getUserStats(_users);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<bool> createUser(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _userService.createUser(data);
      _users.insert(0, user);
      _stats = await _userService.getUserStats(_users);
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

  Future<bool> toggleUserStatus(String id) async {
    try {
      final success = await _userService.activateOrBlockUser(id);
      if (success) {
        await fetchUsers();
      }
      return success;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}
