import 'package:get/get.dart';
import 'package:mehnatse_product/binding/HomeBinding.dart';
import 'package:mehnatse_product/binding/MyCoursesBinding.dart';
import 'package:mehnatse_product/pages/AboutPage.dart';
import 'package:mehnatse_product/pages/checkout/CheckoutView.dart';
import 'package:mehnatse_product/pages/HomeView.dart';
import 'package:mehnatse_product/pages/LoginPage.dart';
import 'package:mehnatse_product/pages/ProfilePage.dart';
import 'package:mehnatse_product/pages/ProfileSettingsPage.dart';
import 'package:mehnatse_product/checkoutpage.dart';
import 'package:mehnatse_product/models/course/Course.dart';
import 'package:mehnatse_product/pages/RgisterPage.dart';
import 'package:mehnatse_product/pages/course/CourseDetailsPage.dart';
import 'package:mehnatse_product/pages/course/CourseListPage.dart';
import 'package:mehnatse_product/pages/course/LiveClassPage.dart';
import 'package:mehnatse_product/pages/live/LiveLobbyPage.dart';
import 'package:mehnatse_product/pages/tests/TestsPage.dart';
import 'package:mehnatse_product/pages/userpurchase_dashborad/MyCoursesView.dart';
import 'package:mehnatse_product/routes/auth_middleware.dart';
import 'package:mehnatse_product/routes/app_routes.dart';

abstract final class AppPages {
  static final pages = <GetPage<dynamic>>[
    GetPage(
      name: AppRoutes.root,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: AppRoutes.main,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(name: AppRoutes.login, page: () => const LoginPage()),
    GetPage(name: AppRoutes.register, page: () => const RegistrationPage()),
    GetPage(name: AppRoutes.courses, page: () => const Courselistpage()),
    GetPage(name: AppRoutes.checkout, page: () => const CheckoutView()),
    GetPage(
      name: AppRoutes.myCourses,
      page: () => const MyCoursesView(),
      binding: MyCoursesBinding(),
    ),
    GetPage(
      name: AppRoutes.courseDetails,
      page: () {
        final args = Get.arguments;
        final courseId = args is Map ? (args['courseId'] as int? ?? 0) : 0;
        final userId = args is Map ? (args['userId'] as int? ?? 0) : 0;
        return CourseDetailsPage(courseId: courseId, userId: userId);
      },
    ),
    GetPage(
      name: AppRoutes.liveClass,
      middlewares: [AuthMiddleware()],
      page: () {
        final args = Get.arguments;
        final title = args is Map
            ? (args['title']?.toString() ?? 'Live Class')
            : 'Live Class';
        final roomName = args is Map
            ? (args['roomName']?.toString() ?? 'academy-demo')
            : 'academy-demo';
        final role = args is Map
            ? (args['role']?.toString() ?? 'student')
            : 'student';
        final courseId = args is Map ? int.tryParse(args['courseId']?.toString() ?? '') : null;
        final sectionId = args is Map ? int.tryParse(args['sectionId']?.toString() ?? '') : null;
        final lectureId = args is Map ? int.tryParse(args['lectureId']?.toString() ?? '') : null;
        return LiveClassPage(
          title: title,
          roomName: roomName,
          role: role,
          courseId: courseId,
          sectionId: sectionId,
          lectureId: lectureId,
        );
      },
    ),
    GetPage(
      name: AppRoutes.liveLobby,
      page: () => const LiveLobbyPage(),
    ),
    GetPage(name: AppRoutes.tests, page: () => const TestsPage()),
    GetPage(name: AppRoutes.about, page: () => const AboutPage()),
    GetPage(name: AppRoutes.profileSettings, page: () => const ProfileSettingsPage()),
    GetPage(
      name: AppRoutes.payment,
      page: () {
        final product = Get.arguments;
        if (product is! Course) {
          return const HomeView();
        }
        return CheckoutPage(product: product);
      },
    ),
    GetPage(
      name: AppRoutes.profile,
      page: () => const ProfilePage(),
    ),
  ];
}
