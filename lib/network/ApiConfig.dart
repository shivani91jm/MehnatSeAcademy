enum AppEnvironment { dev, prod }
 
class ApiConfig {
  static const _environmentName = String.fromEnvironment(
    'APP_ENV',
    defaultValue: bool.fromEnvironment('dart.vm.product') ? 'prod' : 'dev',
  );
 
  /// Fixed HTTPS API root. Deliberately not configurable through Dart defines
  /// or GitHub Actions secrets, so a LAN/HTTP URL cannot enter release builds.
  static const String baseUrl = 'https://mehnatseapi.runasp.net/api';
 
  /// Resolves API-provided image/file paths without allowing insecure HTTP URLs
  /// to enter an HTTPS app. Relative paths are served from the same HTTPS API.
  static String resolveResourceUrl(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return '';
 
    final uri = Uri.tryParse(value);
    if (uri == null) return '';
 
    if (uri.hasScheme) {
      if (uri.scheme.toLowerCase() == 'https') return uri.toString();
      if (uri.scheme.toLowerCase() == 'http') {
        return uri.replace(scheme: 'https').toString();
      }
      return '';
    }
 
    if (uri.hasAuthority) return 'https:$value';
 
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
