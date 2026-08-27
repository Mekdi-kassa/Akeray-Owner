import 'package:akeray_owners/core/api/api_client.dart';
import 'package:akeray_owners/core/api/api_endpoints.dart';
import 'package:akeray_owners/core/storage/secure_storage_service.dart';
import 'package:akeray_owners/core/utils/phone_formatter.dart';
import 'models/auth_model.dart';

class AuthService {
  final ApiClient _apiClient = ApiClient();
  final SecureStorageService _storage = SecureStorageService();

  Future<AuthResponse> login({
    required String phoneNumber,
    required String password,
    String type = 'owner',
  }) async {
    try {
      final formattedPhone = PhoneFormatter.format(phoneNumber);

      final response = await _apiClient.dio.post(
        ApiEndpoints.login,
        data: {
          'phoneNumber': formattedPhone,
          'password': password,
          'type': type,
        },
      );

      final authResponse = AuthResponse.fromJson(response.data);
      await _storage.saveTokens(
        accessToken: authResponse.accessToken,
        refreshToken: authResponse.refreshToken,
      );
      await _storage.saveRememberPhone(formattedPhone);

      return authResponse;
    } catch (e) {
      throw _apiClient.getErrorMessage(e);
    }
  }

  Future<UserProfile> getUserInfo() async {
    try {
      final response = await _apiClient.dio.get(ApiEndpoints.getUserInfo);
      final profile = UserProfile.fromJson(response.data);
      await _storage.saveUserInfo(profile.toJson());
      return profile;
    } catch (e) {
      throw _apiClient.getErrorMessage(e);
    }
  }

  Future<OwnerDetails> getOwnerDetails(String ownerId) async {
    try {
      final response = await _apiClient.dio.get(
        '${ApiEndpoints.getOwner}/$ownerId?includes[0]=parentOwner',
      );
      final details = OwnerDetails.fromJson(response.data);
      await _storage.saveOwnerInfo(details.toJson());
      return details;
    } catch (e) {
      throw _apiClient.getErrorMessage(e);
    }
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      final response = await _apiClient.dio.post(
        ApiEndpoints.changePassword,
        data: {
          'currentPassword': currentPassword,
          'password': newPassword,
          'confirmPassword': confirmPassword,
        },
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      throw _apiClient.getErrorMessage(e);
    }
  }

  Future<void> logout() async {
    try {
      await _apiClient.dio.post(ApiEndpoints.logout);
    } catch (_) {}
    await _storage.clearAll();
  }

  Future<bool> isAuthenticated() async {
    final token = await _storage.getAccessToken();
    return token != null && token.isNotEmpty;
  }
}
