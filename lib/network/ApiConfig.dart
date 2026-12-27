enum AppEnvironment { dev, prod }

class ApiConfig {
  static const _environmentName = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'dev',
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
    if (_apiBaseUrl.isNotEmpty) return _apiBaseUrl;
    // XAMPP/LAN development API used by the running app unless overridden.
    return environment == AppEnvironment.dev
        ? 'http://192.168.1.11/mhnatse/api'
        : 'http://192.168.1.11/mhnatse/api';
  }

  static const register = '/auth/register.php';
  static const login = '/auth/userlogin.php';
  static const getcourse = '/getlistcourse.php';
  static const paymentStatus = '/course/payment_status.php';
  static const courseDetailsUrl = '/course/course_details.php';
  static const myCoursesUrl = '/course/my_courselist.php';
  static const livekitUrl = '/livekit/token.php';
  static const startEgressUrl = '/livekit/start_egress.php';
  static const stopEgressUrl = '/livekit/stop_egress.php';
  static String get createOrderUrl => '$baseUrl/create_order.php';
  static const paymnt_status = '/course/payment_status.php';
  static const coursedetailsUrl = '/course/course_details.php';
  static const mycourselistUrl = '/course/my_courselist.php';
}
