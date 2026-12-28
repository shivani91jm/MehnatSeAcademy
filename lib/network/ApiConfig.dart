enum AppEnvironment { dev, prod }

class ApiConfig {
  static const _environmentName = String.fromEnvironment(
    'APP_ENV',
    defaultValue: bool.fromEnvironment('dart.vm.product') ? 'prod' : 'dev',
  );

  /// Fixed HTTPS API root. Deliberately not configurable through Dart defines
  /// or GitHub Actions secrets, so a LAN/HTTP URL cannot enter release builds.
  static const String baseUrl = 'https://mehnatseapi.wuaze.com/api';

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
