import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:media_kit/media_kit.dart';
import 'package:mehnatse_product/binding/AuthBinding.dart';
import 'package:mehnatse_product/controller/auth/LoginController.dart';
import 'package:mehnatse_product/controller/home_controller.dart';
import 'package:mehnatse_product/controller/app_theme_controller.dart';
import 'package:mehnatse_product/controller/cart_controller.dart';
import 'package:mehnatse_product/controller/my_courses_controller.dart';
import 'package:mehnatse_product/core/AppTheme.dart';
import 'package:mehnatse_product/pages/widget/AnimatedBlueBackground.dart';
import 'package:mehnatse_product/repositories/auth/auth_repository.dart';
import 'package:mehnatse_product/routes/app_pages.dart';
import 'package:mehnatse_product/routes/app_routes.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  Get.put(LoginController(repository: AuthRepository()), permanent: true);
  Get.put(CartController(), permanent: true);
  Get.put(MyCoursesController(), permanent: true);
  final preferences = await SharedPreferences.getInstance();
  final savedAppearance = preferences.getString('appearance_mode');
  final initialMode = savedAppearance == 'dark'
      ? ThemeMode.dark
      : savedAppearance == 'light'
          ? ThemeMode.light
          : ThemeMode.system;
  Get.put(
    AppThemeController(preferences, initialMode: initialMode),
    permanent: true,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isDark = Get.find<AppThemeController>().themeMode.value == ThemeMode.dark;
      return GetMaterialApp(
        debugShowCheckedModeBanner: false,
        initialBinding: AuthBinding(),
        initialRoute: AppRoutes.root,
        routingCallback: (routing) {
          if (Get.isRegistered<HomeController>()) {
            Get.find<HomeController>().syncSelectedNav(routing?.current ?? AppRoutes.root);
          }
        },
        getPages: AppPages.pages,
        title: 'Mehnat Se Academy',
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: Get.find<AppThemeController>().themeMode.value,
        builder: (context, child) {
          if (!isDark) return child ?? const SizedBox.shrink();
          return Stack(
            fit: StackFit.expand,
            children: [
              const Positioned.fill(child: AnimatedBlueBackground()),
              if (child != null) child,
            ],
          );
        },
      );
    });
  }
}
