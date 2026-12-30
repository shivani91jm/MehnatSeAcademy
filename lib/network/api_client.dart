import 'dart:async';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import 'package:mehnatse_product/models/ApiResponse.dart';
import 'package:mehnatse_product/network/ApiConfig.dart';

class ApiClient {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static const Duration requestTimeout = Duration(seconds: 30);

  // =================================
  // TOKEN
  // =================================

  static Future<String?> _readToken() async {
    try {
      return await _storage.read(key: 'auth_token');
    } catch (_) {
      return null;
    }
  }

  // =================================
  // GET HEADERS
  // Public GET APIs do not need token
  // =================================

  static Map<String, String> _getHeaders() {
    return {'Accept': 'application/json'};
  }

  // =================================
  // POST HEADERS
  // =================================

  static Future<Map<String, String>> _postHeaders() async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };

    final token = await _readToken();

    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  // =================================
  // GET REQUEST
  // =================================

  static Future<ApiResponse<T>> get<T>(
    String endpoint, {
    Map<String, String>? queryParameters,
    required T Function(dynamic json) fromJson,
  }) async {
    Uri? uri;

    try {
      final baseUrl = ApiConfig.baseUrl;

      uri = Uri.parse('$baseUrl$endpoint');

      if (queryParameters != null) {
        uri = uri.replace(queryParameters: queryParameters);
      }

      final response = await http
          .get(
            uri,
            // Public GET APIs stay CORS-simple: no content type or auth header.
            headers: _getHeaders(),
          )
          .timeout(requestTimeout);

      return _handleGetResponse<T>(response, fromJson);
    } on TimeoutException {
      return const ApiResponse(
        statusCode: 408,
        success: false,
        message: 'Request timed out.',
      );
    } on http.ClientException catch (e) {
      return ApiResponse(
        statusCode: 0,
        success: false,
        message: 'ClientException: $e',
      );
    } catch (e) {
      return ApiResponse(
        statusCode: 0,
        success: false,
        message: 'Network error: $e',
      );
    }
  }

  // =================================
  // HANDLE GET RESPONSE
  // =================================

  static ApiResponse<T> _handleGetResponse<T>(
    http.Response response,
    T Function(dynamic json) fromJson,
  ) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      return ApiResponse(
        statusCode: response.statusCode,
        success: false,
        message: 'HTTP ${response.statusCode}: ${response.body}',
      );
    }

    try {
      if (response.body.trim().isEmpty) {
        return ApiResponse(
          statusCode: response.statusCode,
          success: false,
          message: 'Empty API response.',
        );
      }

      final dynamic decoded = jsonDecode(response.body);

      // API may return direct array or object.

      if (decoded is Map && decoded['success'] == false) {
        return ApiResponse(
          statusCode: response.statusCode,
          success: false,
          message:
              decoded['message']?.toString() ??
              decoded['error']?.toString() ??
              'API failed.',
        );
      }

      final data = fromJson(decoded);

      return ApiResponse<T>(
        statusCode: response.statusCode,
        success: true,
        message: 'Success',
        data: data,
      );
    } on FormatException catch (e) {
      return ApiResponse(
        statusCode: response.statusCode,
        success: false,
        message: 'Invalid JSON: ${e.message}',
      );
    } catch (e) {
      return ApiResponse(
        statusCode: response.statusCode,
        success: false,
        message: 'Parsing error: $e',
      );
    }
  }

  // =================================
  // POST REQUEST
  // =================================

  static Future<ApiResponse<T>> post<T>(
    String endpoint, {
    Map<String, dynamic>? body,
    required T Function(Map<String, dynamic> json) fromJson,
  }) async {
    Uri? uri;

    try {
      uri = Uri.parse('${ApiConfig.baseUrl}$endpoint');

      final response = await http
          .post(
            uri,
            headers: await _postHeaders(),
            body: jsonEncode(body ?? {}),
          )
          .timeout(requestTimeout);

      return _handlePostResponse<T>(response, fromJson);
    } on TimeoutException {
      return const ApiResponse(
        statusCode: 408,
        success: false,
        message: 'Server timeout.',
      );
    } on http.ClientException catch (e) {
      return ApiResponse(
        statusCode: 0,
        success: false,
        message: 'ClientException: $e',
      );
    } catch (e) {
      return ApiResponse(
        statusCode: 0,
        success: false,
        message: 'Network error: $e',
      );
    }
  }

  // =================================
  // HANDLE POST RESPONSE
  // =================================

  static ApiResponse<T> _handlePostResponse<T>(
    http.Response response,
    T Function(Map<String, dynamic> json) fromJson,
  ) {
    try {
      if (response.body.trim().isEmpty) {
        return ApiResponse(
          statusCode: response.statusCode,
          success: false,
          message: 'Empty server response.',
        );
      }

      final dynamic decoded = jsonDecode(response.body);

      if (decoded is! Map) {
        return ApiResponse(
          statusCode: response.statusCode,
          success: false,
          message: 'Invalid server response.',
        );
      }

      final json = Map<String, dynamic>.from(decoded);

      final bool success =
          response.statusCode >= 200 &&
          response.statusCode < 300 &&
          json['success'] == true;

      final message =
          json['message']?.toString() ??
          json['error']?.toString() ??
          'HTTP ${response.statusCode}';

      return ApiResponse<T>(
        statusCode: response.statusCode,
        success: success,
        message: message,
        data: success ? fromJson(json) : null,
      );
    } catch (e) {
      return ApiResponse(
        statusCode: response.statusCode,
        success: false,
        message: 'Response error: $e',
      );
    }
  }
}
