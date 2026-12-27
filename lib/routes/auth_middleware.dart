import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:mehnatse_product/repositories/auth/auth_repository.dart';
import 'package:mehnatse_product/routes/app_routes.dart';

class AuthMiddleware extends GetMiddleware {
  @override
  Future<GetNavConfig?> redirectDelegate(GetNavConfig route) async {
    final loggedIn = await AuthRepository().isLoggedIn();
    if (loggedIn) return route;
    return GetNavConfig.fromRoute(AppRoutes.login);
  }

  @override
  RouteSettings? redirect(String? route) => null;
}
