import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mehnatse_product/config/demo_mode.dart';
import 'package:mehnatse_product/models/ApiResponse.dart';
import 'package:mehnatse_product/models/auth/LoginResponse.dart';
import 'package:mehnatse_product/models/auth/RegisterUser.dart';
import 'package:mehnatse_product/network/ApiConfig.dart';
import 'package:mehnatse_product/network/api_client.dart';
import 'package:mehnatse_product/services/demo_session_store.dart';

class AuthRepository {
  static const _storage = FlutterSecureStorage();

  Future<ApiResponse<LoginResponse>> register({
    required String name, required String email,
    required String mobile, required String password,
  }) async {
    if (DemoMode.enabled) {
      final user = await DemoSessionStore.register(
        name: name, email: email, mobile: mobile, password: password,
      );
      if (user == null) {
        return const ApiResponse(statusCode: 409, success: false, message: 'An account with this email already exists.');
      }
      final response = ApiResponse(
        statusCode: 200, success: true, message: 'Demo account created.',
        data: LoginResponse(token: 'demo-session-token', user: RegisterUser.fromJson(user)),
      );
      await _persist(response);
      return response;
    }
    // Original API registration remains active when DEMO_MODE=false.
    final response = await ApiClient.post<LoginResponse>(
      ApiConfig.register,
      body: {'name': name, 'email': email, 'mobile': mobile, 'password': password},
      fromJson: LoginResponse.fromJson,
    );
    await _persist(response);
    return response;
  }

  Future<ApiResponse<LoginResponse>> login({
    required String login, required String password,
  }) async {
    if (DemoMode.enabled) {
      final user = await DemoSessionStore.login(identifier: login, password: password);
      if (user == null) {
        return const ApiResponse(statusCode: 401, success: false, message: 'Invalid demo credentials. Use demo@mehnatse.com / demo123 or register a local account.');
      }
      final response = ApiResponse(
        statusCode: 200, success: true, message: 'Signed in to local demo.',
        data: LoginResponse(token: 'demo-session-token', user: RegisterUser.fromJson(user)),
      );
      await _persist(response);
      return response;
    }
    // Original API login remains active when DEMO_MODE=false.
    final response = await ApiClient.post<LoginResponse>(
      ApiConfig.login,
      body: {'identifier': login, 'password': password},
      fromJson: LoginResponse.fromJson,
    );
    await _persist(response);
    return response;
  }

  Future<bool> resetDemoPassword({
    required String identifier,
    required String mobile,
    required String newPassword,
  }) async {
    if (!DemoMode.enabled) return false;
    return DemoSessionStore.resetPassword(
      identifier: identifier,
      mobile: mobile,
      newPassword: newPassword,
    );
  }

  Future<void> _persist(ApiResponse<LoginResponse> response) async {
    final data = response.data;
    if (!response.isSuccess || data == null) return;
    await _storage.write(key: 'auth_token', value: data.token);
    await _storage.write(key: 'user_id', value: data.user.id.toString());
    await _storage.write(key: 'user_name', value: data.user.name);
    await _storage.write(key: 'user_email', value: data.user.email);
    await _storage.write(key: 'user_mobile', value: data.user.mobile);
    await _storage.write(key: 'user_type', value: data.user.userType);
  }

  Future<void> clearSession() async {
    if (DemoMode.enabled) await DemoSessionStore.logout();
    await _storage.deleteAll();
  }

  Future<bool> isLoggedIn() async {
    if (DemoMode.enabled) return await DemoSessionStore.session() != null;
    try {
      final token = await _storage.read(key: 'auth_token');
      final userId = await _storage.read(key: 'user_id');
      return token != null && token.trim().isNotEmpty &&
          userId != null && userId.trim().isNotEmpty;
    } catch (_) { return false; }
  }

  Future<Map<String, String?>> sessionProfile() async {
    if (DemoMode.enabled) {
      final user = await DemoSessionStore.session();
      return {
        'name': user?['name']?.toString(), 'email': user?['email']?.toString(),
        'mobile': user?['mobile']?.toString(), 'userType': user?['user_type']?.toString(),
      };
    }
    try {
      return {
        'name': await _storage.read(key: 'user_name'),
        'email': await _storage.read(key: 'user_email'),
        'mobile': await _storage.read(key: 'user_mobile'),
        'userType': await _storage.read(key: 'user_type'),
      };
    } catch (_) { return {}; }
  }
}
