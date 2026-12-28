import 'dart:async';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:mehnatse_product/models/ApiResponse.dart';
import 'package:mehnatse_product/network/ApiConfig.dart';

class ApiClient {
  static const _storage = FlutterSecureStorage();
  static const requestTimeout = Duration(seconds: 30);

  static Future<Map<String, String>> _headers({
    bool includeContentType = true,
    bool includeAuth = true,
  }) async {
    final headers = <String, String>{'Accept': 'application/json'};
    if (includeContentType) {
      headers['Content-Type'] = 'application/json';
    }
    if (!includeAuth) return headers;

    String? token;
    try {
      token = await _storage.read(key: 'auth_token');
    } catch (_) {
      token = null;
    }
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  static Future<ApiResponse<T>> post<T>(
    String endpoint, {
    Map<String, dynamic>? body,
    required T Function(Map<String, dynamic> json) fromJson,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}$endpoint'),
            headers: await _headers(),
            body: jsonEncode(body ?? {}),
          )
          .timeout(requestTimeout);
      return _handleResponse(response, fromJson);
    } on TimeoutException {
      return const ApiResponse(
        statusCode: 408,
        success: false,
        message: 'The server took too long to respond. Please try again.',
      );
    } catch (error) {
      return ApiResponse(
        statusCode: 0,
        success: false,
        message: 'Network request failed: $error',
      );
    }
  }

  /// Sends a URL-encoded form POST. This is CORS-safelisted in browsers
  /// and matches the legacy PHP-style authentication endpoints.
  static Future<ApiResponse<T>> postForm<T>(
    String endpoint, {
    required Map<String, String> body,
    required T Function(Map<String, dynamic> json) fromJson,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}$endpoint'),
            headers: const {
              'Accept': 'application/json',
              'Content-Type': 'application/x-www-form-urlencoded',
            },
            body: body,
          )
          .timeout(requestTimeout);
      return _handleResponse(response, fromJson);
    } on TimeoutException {
      return const ApiResponse(
        statusCode: 408,
        success: false,
        message: 'The server took too long to respond. Please try again.',
      );
    } catch (error) {
      return ApiResponse(
        statusCode: 0,
        success: false,
        message: 'Network request failed: $error',
      );
    }
  }

  static Future<ApiResponse<T>> get<T>(
    String endpoint, {
    Map<String, String>? queryParameters,
    required T Function(dynamic json) fromJson,
  }) async {
    try {
      var uri = Uri.parse('${ApiConfig.baseUrl}$endpoint');
      if (queryParameters != null) {
        uri = uri.replace(queryParameters: queryParameters);
      }
      final response = await http
          .get(
            uri,
            // The public course catalogue does not support OPTIONS preflight.
            // Keep this GET CORS-simple: no JSON Content-Type or Authorization.
            headers: await _headers(
              includeContentType: false,
              includeAuth: false,
            ),
          )
          .timeout(requestTimeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return ApiResponse(
          statusCode: response.statusCode,
          success: false,
          message: 'Server returned HTTP ${response.statusCode}.',
        );
      }
      final dynamic decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic> && decoded.containsKey('success') &&
          decoded['success'] != true) {
        final message = decoded['message']?.toString().trim();
        return ApiResponse(
          statusCode: response.statusCode,
          success: false,
          message: message?.isNotEmpty == true
              ? message!
              : 'The server did not return the requested data.',
        );
      }
      final message = decoded is Map<String, dynamic>
          ? decoded['message']?.toString() ?? 'Success'
          : 'Success';
      return ApiResponse(
        statusCode: response.statusCode,
        success: true,
        message: message,
        data: fromJson(decoded),
      );
    } on TimeoutException {
      return const ApiResponse(
        statusCode: 408,
        success: false,
        message: 'The server took too long to respond. Please try again.',
      );
    } catch (error) {
      return ApiResponse(
        statusCode: 0,
        success: false,
        message: 'Network request failed: $error',
      );
    }
  }

  static ApiResponse<T> _handleResponse<T>(
    http.Response response,
    T Function(Map<String, dynamic> json) fromJson,
  ) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        return ApiResponse(
          statusCode: response.statusCode,
          success: false,
          message: 'Invalid server response.',
        );
      }
      final success = response.statusCode >= 200 &&
          response.statusCode < 300 && decoded['success'] == true;
      final message = decoded['message']?.toString().trim().isNotEmpty == true
          ? decoded['message'].toString()
          : success
              ? 'Success'
              : 'The server rejected the request (HTTP ${response.statusCode}).';
      return ApiResponse(
        statusCode: response.statusCode,
        success: success,
        message: message,
        data: success ? fromJson(decoded) : null,
      );
    } catch (_) {
      return ApiResponse(
        statusCode: response.statusCode,
        success: false,
        message: 'Invalid server response.',
      );
    }
  }
}
