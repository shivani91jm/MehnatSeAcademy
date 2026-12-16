class ApiConfig  {
  static const String baseUrl = 'http://192.168.1.15/mhnatse/api';
  static const String register = '/auth/register.php';
  static const String login = '/auth/userlogin.php';
  static const String getcourse = '/getlistcourse.php';
  static const String paymnt_status = '/course/payment_status.php';
  static const String createOrderUrl = baseUrl+"/create_order.php";
  static const String coursedetailsUrl = "/course/course_details.php";
  static const String mycourselistUrl = "/course/my_courselist.php";
  static const String livekitUrl = "/livekit/token.php";
  static const String startEgressUrl  = "/livekit/start_egress.php";
  static const String stopEgressUrl  = "/livekit/stop_egress.php";
}
