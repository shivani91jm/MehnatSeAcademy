enum AppEnvironment { dev, prod }

class ApiConfig {
  static const _environmentName = String.fromEnvironment(
    'APP_ENV',
    defaultValue: bool.fromEnvironment('dart.vm.product') ? 'prod' : 'dev',
  );
  static const _apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  static AppEnvironment get environment =>
      _environmentName.toLowerCase() == 'dev'
          ? AppEnvironment.dev
          : AppEnvironment.prod;

  static String get baseUrl {
    final configured = _apiBaseUrl.trim();
    if (configured.isNotEmpty) {
      return configured.replaceFirst(RegExp(r'/+$'), '');
    }
    if (environment == AppEnvironment.dev) {
      return 'http://192.168.1.11/mhnatse/api';
    }
    throw StateError(
      'Set API_BASE_URL when building with APP_ENV=prod.',
    );
  }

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
