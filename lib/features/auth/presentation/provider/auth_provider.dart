import 'package:flutter/foundation.dart';
import '../../service/auth_service.dart';
import '../../service/models/auth_model.dart';
import 'package:akeray_owners/core/storage/secure_storage_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final SecureStorageService _storage = SecureStorageService();

  bool _isLoading = false;
  String? _errorMessage;
  UserProfile? _userProfile;
  OwnerDetails? _ownerDetails;
  bool _isAuthenticated = false;
  String _selectedRole = 'owner';
  String? _savedPhoneNumber;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  UserProfile? get userProfile => _userProfile;
  OwnerDetails? get ownerDetails => _ownerDetails;
  bool get isAuthenticated => _isAuthenticated;
  String get selectedRole => _selectedRole;
  String? get savedPhoneNumber => _savedPhoneNumber;

  String? get activeOwnerId => _ownerDetails?.parentOwnerId ?? _userProfile?.id;

  void setSelectedRole(String role) {
    _selectedRole = role;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> init() async {
    _savedPhoneNumber = await _storage.getRememberPhone();
    final isAuthed = await _authService.isAuthenticated();
    if (isAuthed) {
      final cachedUser = await _storage.getUserInfo();
      if (cachedUser != null) {
        _userProfile = UserProfile.fromJson(cachedUser);
        _isAuthenticated = true;
      }
      final cachedOwner = await _storage.getOwnerInfo();
      if (cachedOwner != null) {
        _ownerDetails = OwnerDetails.fromJson(cachedOwner);
      }
      // Silently refresh profile in background
      loadUserProfile();
    } else {
      _isAuthenticated = false;
    }
    notifyListeners();
  }

  Future<bool> login({
    required String phoneNumber,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.login(
        phoneNumber: phoneNumber,
        password: password,
        type: _selectedRole,
      );

      _userProfile = await _authService.getUserInfo();
      if (_userProfile != null) {
        try {
          _ownerDetails = await _authService.getOwnerDetails(_userProfile!.id);
        } catch (_) {}
      }

      _isAuthenticated = true;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      _isAuthenticated = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> loadUserProfile() async {
    try {
      _userProfile = await _authService.getUserInfo();
      if (_userProfile != null) {
        _ownerDetails = await _authService.getOwnerDetails(_userProfile!.id);
      }
      notifyListeners();
    } catch (_) {}
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _authService.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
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

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    await _authService.logout();
    _userProfile = null;
    _ownerDetails = null;
    _isAuthenticated = false;
    _isLoading = false;
    notifyListeners();
  }
}
