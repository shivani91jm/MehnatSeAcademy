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
      final uri = Uri.tryParse(configured);
      if (uri == null || !uri.hasAuthority || uri.host.isEmpty) {
        throw StateError('API_BASE_URL must be a valid absolute URL.');
      }
      if (environment == AppEnvironment.prod && uri.scheme != 'https') {
        throw StateError('Production API_BASE_URL must use HTTPS.');
      }
      return configured.replaceFirst(RegExp(r'/+
    throw StateError(
      'API_BASE_URL is required. Configure the real HTTPS backend URL; no local or demo API fallback is allowed.',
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
), '');
    }
    throw StateError(
      'API_BASE_URL is required. Configure the real HTTPS backend URL; no local or demo API fallback is allowed.',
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
