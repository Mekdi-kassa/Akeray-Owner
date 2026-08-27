import 'package:dio/dio.dart';
import '../storage/secure_storage_service.dart';
import 'api_endpoints.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;

  late final Dio dio;
  final SecureStorageService _storage = SecureStorageService();

  ApiClient._internal() {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.baseUrl,
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 20),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _storage.getAccessToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException error, handler) async {
          if (error.response?.statusCode == 401) {
            // Attempt token refresh if available
            final refreshToken = await _storage.getRefreshToken();
            if (refreshToken != null && refreshToken.isNotEmpty) {
              try {
                final refreshResponse = await dio.post(
                  ApiEndpoints.refresh,
                  data: {'refreshToken': refreshToken},
                  options: Options(headers: {'Authorization': ''}),
                );
                if (refreshResponse.statusCode == 200 || refreshResponse.statusCode == 201) {
                  final newAccessToken = refreshResponse.data['accessToken'] ??
                      refreshResponse.data['data']?['accessToken'];
                  if (newAccessToken != null) {
                    await _storage.saveTokens(accessToken: newAccessToken);
                    error.requestOptions.headers['Authorization'] = 'Bearer $newAccessToken';
                    final retryResponse = await dio.fetch(error.requestOptions);
                    return handler.resolve(retryResponse);
                  }
                }
              } catch (_) {
                await _storage.clearAll();
              }
            }
          }
          return handler.next(error);
        },
      ),
    );
  }

  String getErrorMessage(dynamic error) {
    if (error is DioException) {
      if (error.response != null) {
        final data = error.response?.data;
        if (data is Map<String, dynamic>) {
          if (data['message'] is List) {
            return (data['message'] as List).join('\n');
          } else if (data['message'] is String) {
            return data['message'];
          } else if (data['error'] is String) {
            return data['error'];
          }
        }
        return 'Server error (${error.response?.statusCode})';
      }
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout) {
        return 'Connection timeout. Please check your internet.';
      }
      if (error.type == DioExceptionType.connectionError) {
        return 'Cannot connect to server. Please check your network.';
      }
      return error.message ?? 'An unexpected network error occurred';
    }
    return error?.toString() ?? 'Something went wrong';
  }
}
