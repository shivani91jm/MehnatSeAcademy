
import 'package:flutter/foundation.dart';

enum AppEnvironment { dev, prod }

class ApiConfig {
  static const String _environmentName = String.fromEnvironment(
    'APP_ENV',
    defaultValue: bool.fromEnvironment('dart.vm.product') ? 'prod' : 'dev',
  );

  static const String _apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    //defaultValue: 'http://192.168.1.11/mhnatse/api',
    defaultValue: 'http://172.20.10.2/mhnatse/api',
  );

  static AppEnvironment get environment =>
      _environmentName.toLowerCase() == 'dev'
          ? AppEnvironment.dev
          : AppEnvironment.prod;

  static String get baseUrl {
    final configured = _apiBaseUrl.trim();
    final uri = Uri.tryParse(configured);

    if (uri == null ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        !uri.hasScheme) {
      throw StateError('Invalid API URL: $configured');
    }

    if (environment == AppEnvironment.prod && uri.scheme != 'https') {
      throw StateError('Production API must use HTTPS.');
    }

    if (uri.scheme != 'http' && uri.scheme != 'https') {
      throw StateError('Only HTTP and HTTPS are supported.');
    }

    return configured.replaceFirst(RegExp(r'/+$'), '');
  }

  static String resolveResourceUrl(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return '';

    final uri = Uri.tryParse(value);
    if (uri == null) return '';

    final apiUri = Uri.parse(baseUrl);

    if (uri.hasScheme) {
      final scheme = uri.scheme.toLowerCase();

      if (scheme == 'https') return uri.toString();

      if (scheme == 'http' &&
          apiUri.scheme == 'https' &&
          uri.host == apiUri.host) {
        return uri.replace(scheme: 'https').toString();
      }

      if (scheme == 'http') return uri.toString();

      return '';
    }

    if (uri.hasAuthority) return '${apiUri.scheme}:$value';

    final path = value.replaceFirst(RegExp(r'^/+'), '');
    if (path.isEmpty) return '';

    return '$baseUrl/$path';
  }

  // AUTH
  static const String register = '/auth/register.php';
  static const String login = '/auth/userlogin.php';

  // COURSES
  static const String getcourse = '/getlistcourse.php';
  static const String paymentStatus = '/course/payment_status.php';
  static const String bulkCreateOrder = '/course/create_bulk_order.php';
  static const String bulkPaymentStatus = '/course/bulk_payment_status.php';
  static const String courseDetailsUrl = '/course/course_details.php';
  static const String myCoursesUrl = '/course/my_courselist.php';

  // LIVEKIT
  static const String livekitUrl = '/livekit/token.php';
  static const String startEgressUrl = '/livekit/start_egress.php';
  static const String stopEgressUrl = '/livekit/stop_egress.php';

  // PAYMENT
  static String get createOrderUrl => '$baseUrl/create_order.php';

  static String get paymentStatusUrl => '$baseUrl$paymentStatus';

  static String get bulkCreateOrderUrl => '$baseUrl$bulkCreateOrder';

  static String get bulkPaymentStatusUrl => '$baseUrl$bulkPaymentStatus';

  // BACKWARD COMPATIBILITY
  static const String paymnt_status = paymentStatus;
  static const String coursedetailsUrl = courseDetailsUrl;
  static const String mycourselistUrl = myCoursesUrl;

  // ======================================
  // DEBUG LOGGING
  // ======================================

  static void printConfig() {
    if (!kDebugMode) return;

    debugPrint('========== API CONFIG ==========');
    debugPrint('Environment: $_environmentName');
    debugPrint('Base URL: $baseUrl');
    debugPrint('Create Order URL: $createOrderUrl');
    debugPrint('Payment Status URL: $paymentStatusUrl');
    debugPrint('================================');
  }

  static void printRequest(
      String endpoint, {
        Map<String, dynamic>? body,
      }) {
    if (!kDebugMode) return;

    debugPrint('========== API REQUEST ==========');
    debugPrint('URL: $endpoint');
    debugPrint('Method: POST');

    if (body != null) {
      debugPrint('Request Body: $body');
    }

    debugPrint('================================');
  }

  static void printResponse({
    required String url,
    required int statusCode,
    required String responseBody,
  }) {
    if (!kDebugMode) return;

    debugPrint('========== API RESPONSE ==========');
    debugPrint('URL: $url');
    debugPrint('Status Code: $statusCode');
    debugPrint('Response: $responseBody');
    debugPrint('=================================');
  }

  static void printError(
      String message, {
        Object? error,
        StackTrace? stackTrace,
      }) {
    if (!kDebugMode) return;

    debugPrint('========== API ERROR ==========');
    debugPrint('Message: $message');
    debugPrint('Error: $error');

    if (stackTrace != null) {
      debugPrint('StackTrace: $stackTrace');
    }

    debugPrint('===============================');
  }
}
