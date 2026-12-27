import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mehnatse_product/models/ApiResponse.dart';
import 'package:mehnatse_product/models/auth/LoginResponse.dart';
import 'package:mehnatse_product/models/auth/RegisterUser.dart';
import 'package:mehnatse_product/network/ApiConfig.dart';
import 'package:mehnatse_product/network/api_client.dart';

class AuthRepository {
  static const _storage = FlutterSecureStorage();

  Future<ApiResponse<LoginResponse>> register({
    required String name,
    required String email,
    required String mobile,
    required String password,
  }) async {
    final response = await ApiClient.post<LoginResponse>(
      ApiConfig.register,
      body: {
        'name': name,
        'email': email,
        'mobile': mobile,
        'password': password,
      },
      fromJson: LoginResponse.fromJson,
    );
    await _persist(response);
    return response;
  }

  Future<ApiResponse<LoginResponse>> login({
    required String login,
    required String password,
  }) async {
    final response = await ApiClient.post<LoginResponse>(
      ApiConfig.login,
      body: {'identifier': login, 'password': password},
      fromJson: LoginResponse.fromJson,
    );
    await _persist(response);
    return response;
  }

  Future<void> _persist(ApiResponse<LoginResponse> response) async {
    final data = response.data;
    if (!response.isSuccess || data == null) return;
    await _storage.delete(key: 'demo_session');
    await _storage.write(key: 'auth_token', value: data.token);
    await _storage.write(key: 'user_id', value: data.user.id.toString());
    await _storage.write(key: 'user_name', value: data.user.name);
    await _storage.write(key: 'user_email', value: data.user.email);
    await _storage.write(key: 'user_mobile', value: data.user.mobile);
    await _storage.write(key: 'user_type', value: data.user.userType);
  }

  Future<void> clearSession() => _storage.deleteAll();

  Future<bool> isLoggedIn() async {
    try {
      final token = await _storage.read(key: 'auth_token');
      final userId = await _storage.read(key: 'user_id');
      return token != null &&
          token.trim().isNotEmpty &&
          userId != null &&
          userId.trim().isNotEmpty;
    } catch (_) {
      // Secure storage may be unavailable in a browser context. Treat that
      // as a guest session so the profile page can still show Login/Register.
      return false;
    }
  }

  Future<Map<String, String?>> sessionProfile() async {
    try {
      return {
        'name': await _storage.read(key: 'user_name'),
        'email': await _storage.read(key: 'user_email'),
        'mobile': await _storage.read(key: 'user_mobile'),
        'userType': await _storage.read(key: 'user_type'),
      };
    } catch (_) {
      return {};
    }
  }
}
