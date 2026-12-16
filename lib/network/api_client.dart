import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mehnatse_product/models/ApiResponse.dart';

import 'ApiConfig.dart';


// class ApiClient {
//   // ============================================================
//   // POST
//   // ============================================================
//
//   static Future<ApiResponse<T>> post<T>(
//       String endpoint, {
//         Map<String, dynamic>? body,
//         required T Function(Map<String, dynamic> json) fromJson,
//       }) async {
//     try {
//       final response = await http.post(
//         Uri.parse("${ApiConfig.baseUrl}$endpoint"),
//         headers: {
//           "Content-Type": "application/json",
//           "Accept": "application/json",
//         },
//         body: jsonEncode(body ?? {}),
//       );
//
//       return _handleResponse<T>(
//         response,
//         fromJson,
//       );
//     } catch (e) {
//       return ApiResponse<T>(
//         statusCode: 0,
//         success: false,
//         message: _errorMessage(e),
//       );
//     }
//   }
//
//   // ============================================================
//   // GET
//   // ============================================================
//
//   static Future<ApiResponse<T>> get<T>(
//       String endpoint, {
//         Map<String, String>? queryParameters,
//         required T Function(Map<String, dynamic> json) fromJson,
//       }) async {
//     try {
//       Uri uri = Uri.parse(
//         "${ApiConfig.baseUrl}$endpoint",
//       );
//
//       if (queryParameters != null) {
//         uri = uri.replace(
//           queryParameters: queryParameters,
//         );
//       }
//
//       final response = await http.get(
//         uri,
//         headers: {
//           "Accept": "application/json",
//         },
//       );
//
//       return _handleResponse<T>(
//         response,
//         fromJson,
//       );
//     } catch (e) {
//       return ApiResponse<T>(
//         statusCode: 0,
//         success: false,
//         message: _errorMessage(e),
//       );
//     }
//   }
//
//   // ============================================================
//   // COMMON RESPONSE HANDLER
//   // ============================================================
//
//   static ApiResponse<T> _handleResponse<T>(
//       http.Response response,
//       T Function(Map<String, dynamic> json) fromJson,
//       ) {
//     try {
//       final dynamic decoded = jsonDecode(response.body);
//
//       if (decoded is! Map<String, dynamic>) {
//         return ApiResponse<T>(
//           statusCode: response.statusCode,
//           success: false,
//           message: "Invalid server response",
//         );
//       }
//
//       final bool success = decoded["success"] == true;
//
//       final String message =
//           decoded["message"]?.toString() ??
//               "Something went wrong";
//
//       T? parsedData;
//
//       if (success) {
//         parsedData = fromJson(decoded);
//       }
//
//       return ApiResponse<T>(
//         statusCode: response.statusCode,
//         success: success,
//         message: message,
//         data: parsedData,
//       );
//     } catch (e) {
//       return ApiResponse<T>(
//         statusCode: response.statusCode,
//         success: false,
//         message: "Invalid JSON response from server",
//       );
//     }
//   }
//
//   // ============================================================
//   // ERROR MESSAGE
//   // ============================================================
//
//   static String _errorMessage(Object error) {
//     return "Unable to connect to server";
//   }
// }
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mehnatse_product/models/ApiResponse.dart';

import 'ApiConfig.dart';

class ApiClient {

  static Future<ApiResponse<T>> post<T>(
      String endpoint, {
        Map<String, dynamic>? body,
        required T Function(Map<String, dynamic> json) fromJson,
      }) async {
    try {
      final response = await http.post(
        Uri.parse("${ApiConfig.baseUrl}$endpoint"),
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode(body ?? {}),
      );

      return _handleResponse<T>(
        response,
        fromJson,
      );
    } catch (e) {
      print("POST ERROR: $e");

      return ApiResponse<T>(
        statusCode: 0,
        success: false,
        message: _errorMessage(e),
      );
    }
  }



  static Future<ApiResponse<T>> get<T>(
      String endpoint, {
        Map<String, String>? queryParameters,
        required T Function(dynamic json) fromJson,
      }) async {
    try {
      Uri uri = Uri.parse(
        "${ApiConfig.baseUrl}$endpoint",
      );

      if (queryParameters != null) {
        uri = uri.replace(
          queryParameters: queryParameters,
        );
      }

      print("=================================");
      print("GET URL: $uri");

      final response = await http.get(
        uri,
        headers: {
          "Accept": "application/json",
        },
      );

      print("STATUS: ${response.statusCode}");
      print("BODY: ${response.body}");
      print("=================================");

      if (response.statusCode < 200 ||
          response.statusCode >= 300) {
        return ApiResponse<T>(
          statusCode: response.statusCode,
          success: false,
          message: "Server error: ${response.statusCode}",
        );
      }

      final dynamic decoded = jsonDecode(response.body);

      print("DECODED TYPE: ${decoded.runtimeType}");

      final T data = fromJson(decoded);

      return ApiResponse<T>(
        statusCode: response.statusCode,
        success: true,
        message: "Success",
        data: data,
      );

    } catch (e, stackTrace) {

      print("GET ERROR: $e");
      print(stackTrace);

      return ApiResponse<T>(
        statusCode: 0,
        success: false,
        message: "Invalid server response: $e",
      );
    }
  }



  static ApiResponse<T> _handleResponse<T>(
      http.Response response,
      T Function(Map<String, dynamic> json) fromJson,
      ) {
    try {
      final dynamic decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        return ApiResponse<T>(
          statusCode: response.statusCode,
          success: false,
          message: "Invalid server response",
        );
      }

      final bool success =
          decoded["success"] == true;

      final String message =
          decoded["message"]?.toString() ??
              "Something went wrong";

      T? parsedData;

      if (success) {
        parsedData = fromJson(decoded);
      }

      return ApiResponse<T>(
        statusCode: response.statusCode,
        success: success,
        message: message,
        data: parsedData,
      );

    } catch (e) {

      print("RESPONSE PARSE ERROR: $e");

      return ApiResponse<T>(
        statusCode: response.statusCode,
        success: false,
        message: "Invalid JSON response from server",
      );
    }
  }



  static String _errorMessage(Object error) {
    return "Unable to connect to server";
  }
}