import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mehnatse_product/repositories/auth/auth_repository.dart';
import 'package:mehnatse_product/routes/app_routes.dart';

class LoginController extends GetxController {
  final AuthRepository repository;
  LoginController({required this.repository});

  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final identifierController = TextEditingController();
  final passwordController = TextEditingController();

  Future<void> submitLogin() async {
    if (isLoading.value) return;
    isLoading.value = true;
    errorMessage.value = '';
    final response = await repository.login(
      login: identifierController.text.trim(),
      password: passwordController.text,
    );
    isLoading.value = false;
    if (response.isSuccess) {
      Get.offAllNamed(AppRoutes.main);
    } else {
      errorMessage.value = response.message;
      Get.snackbar('Sign in failed', response.message);
    }
  }

  @override
  void onClose() {
    identifierController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
