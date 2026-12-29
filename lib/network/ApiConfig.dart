enum AppEnvironment { dev, prod }

class ApiConfig {
  static const _environmentName = String.fromEnvironment(
    'APP_ENV',
    defaultValue: bool.fromEnvironment('dart.vm.product') ? 'prod' : 'dev',
  );

  /// Local PHP API used during development. Keep HTTP: the local Apache server
  /// is addressed by LAN IP and does not require an HTTPS certificate.
  static const String baseUrl = 'http://192.168.1.11/mhnatse/api';

  /// Resolves API-provided image/file paths against the configured PHP API.
  /// Preserve HTTP URLs for the local development server.
  static String resolveResourceUrl(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return '';

    final uri = Uri.tryParse(value);
    if (uri == null) return '';

    if (uri.hasScheme) {
      final scheme = uri.scheme.toLowerCase();
      if (scheme == 'https' || scheme == 'http') return uri.toString();
      return '';
    }

    if (uri.hasAuthority) return 'http:$value';

    final path = value.replaceFirst(RegExp(r'^/+'), '');
    if (path.isEmpty) return '';
    return '$baseUrl/$path';
  }

  static AppEnvironment get environment =>
      _environmentName.toLowerCase() == 'dev'
          ? AppEnvironment.dev
          : AppEnvironment.prod;

  static const register = '/auth/register.php';
  static const login = '/auth/userlogin.php';
  static const getcourse = '/getlistcourse.php';
  static const paymentStatus = '/course/payment_status.php';
  static const bulkCreateOrder = '/course/create_bulk_order.php';
  static const bulkPaymentStatus = '/course/bulk_payment_status.php';
  static const courseDetailsUrl = '/course/course_details.php';
  static const myCoursesUrl = '/course/my_courselist.php';
  static const livekitUrl = '/livekit/token.php';
  static const startEgressUrl = '/livekit/start_egress.php';
  static const stopEgressUrl = '/livekit/stop_egress.php';

  static String get createOrderUrl => '$baseUrl/create_order.php';
  static String get paymentStatusUrl => '$baseUrl$paymentStatus';
  static String get bulkCreateOrderUrl => '$baseUrl$bulkCreateOrder';
  static String get bulkPaymentStatusUrl => '$baseUrl$bulkPaymentStatus';

  static const paymnt_status = paymentStatus;
  static const coursedetailsUrl = courseDetailsUrl;
  static const mycourselistUrl = myCoursesUrl;
}
