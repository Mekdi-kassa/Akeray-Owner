import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SecureStorageService {
  static final SecureStorageService _instance = SecureStorageService._internal();
  factory SecureStorageService() => _instance;
  SecureStorageService._internal();

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  static const String _keyAccessToken = 'access_token';
  static const String _keyRefreshToken = 'refresh_token';
  static const String _keyUserInfo = 'user_info';
  static const String _keyOwnerInfo = 'owner_info';
  static const String _keyRememberPhone = 'remember_phone';

  Future<void> saveTokens({required String accessToken, String? refreshToken}) async {
    await _secureStorage.write(key: _keyAccessToken, value: accessToken);
    if (refreshToken != null) {
      await _secureStorage.write(key: _keyRefreshToken, value: refreshToken);
    }
  }

  Future<String?> getAccessToken() async {
    return await _secureStorage.read(key: _keyAccessToken);
  }

  Future<String?> getRefreshToken() async {
    return await _secureStorage.read(key: _keyRefreshToken);
  }

  Future<void> saveUserInfo(Map<String, dynamic> userInfo) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUserInfo, jsonEncode(userInfo));
  }

  Future<Map<String, dynamic>?> getUserInfo() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_keyUserInfo);
    if (data != null) {
      try {
        return jsonDecode(data) as Map<String, dynamic>;
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  Future<void> saveOwnerInfo(Map<String, dynamic> ownerInfo) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyOwnerInfo, jsonEncode(ownerInfo));
  }

  Future<Map<String, dynamic>?> getOwnerInfo() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_keyOwnerInfo);
    if (data != null) {
      try {
        return jsonDecode(data) as Map<String, dynamic>;
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  Future<void> saveRememberPhone(String phone) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyRememberPhone, phone);
  }

  Future<String?> getRememberPhone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyRememberPhone);
  }

  Future<void> clearAll() async {
    await _secureStorage.deleteAll();
    final prefs = await SharedPreferences.getInstance();
    final rememberedPhone = prefs.getString(_keyRememberPhone);
    await prefs.clear();
    if (rememberedPhone != null) {
      await prefs.setString(_keyRememberPhone, rememberedPhone);
    }
  }
}
