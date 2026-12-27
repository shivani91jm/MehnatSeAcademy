import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:media_kit/media_kit.dart';
import 'package:mehnatse_product/binding/AuthBinding.dart';
import 'package:mehnatse_product/controller/auth/LoginController.dart';
import 'package:mehnatse_product/controller/home_controller.dart';
import 'package:mehnatse_product/core/AppTheme.dart';
import 'package:mehnatse_product/repositories/auth/auth_repository.dart';
import 'package:mehnatse_product/routes/app_pages.dart';
import 'package:mehnatse_product/routes/app_routes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  Get.put(LoginController(repository: AuthRepository()), permanent: true);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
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
      themeMode: ThemeMode.system,
    );
  }
}
