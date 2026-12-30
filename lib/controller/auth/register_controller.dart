import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:mehnatse_product/repositories/auth/auth_repository.dart';
import 'package:mehnatse_product/controller/my_courses_controller.dart';
import 'package:mehnatse_product/routes/app_routes.dart';

class RegisterController extends GetxController {
  final AuthRepository repository;
  RegisterController({required this.repository});

  final isLoading = false.obs;
  final islogin = false.obs;
  final errorMessage = ''.obs;

  Future<void> register({
    required String name,
    required String email,
    required String mobile,
    required String password,
  }) async {
    if (isLoading.value) return;
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final response = await repository.register(
        name: name,
        email: email,
        mobile: mobile,
        password: password,
      );
      if (response.isSuccess) {
        if (Get.isRegistered<MyCoursesController>()) {
          await Get.find<MyCoursesController>().refreshCourses();
        }
        Get.offAllNamed(AppRoutes.main);
      } else {
        errorMessage.value = response.message;
        Get.snackbar(
          'Error',
          response.message,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFB00020),
          colorText: Colors.white,
          margin: const EdgeInsets.all(16),
          borderRadius: 12,
          duration: const Duration(seconds: 4),
        );
      }
    } catch (_) {
      errorMessage.value = 'Unable to create account. Please try again.';
      Get.snackbar('Registration failed', errorMessage.value,
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> resetDemoPassword({
    required String identifier,
    required String mobile,
    required String newPassword,
  }) {
    return repository.resetDemoPassword(
      identifier: identifier,
      mobile: mobile,
      newPassword: newPassword,
    );
  }

  Future<void> login({required String email, required String password}) async {
    if (islogin.value) return;
    islogin.value = true;
    errorMessage.value = '';
    try {
      final response = await repository.login(login: email, password: password);
      if (response.isSuccess) {
        if (Get.isRegistered<MyCoursesController>()) {
          await Get.find<MyCoursesController>().refreshCourses();
        }
        final arguments = Get.arguments;
        final returnToPrevious =
            arguments is Map && arguments['returnToPrevious'] == true;
        if (returnToPrevious && Get.key.currentState?.canPop() == true) {
          Get.back(result: true);
        } else {
          Get.offAllNamed(AppRoutes.main);
        }
      } else {
        errorMessage.value = response.message;
        Get.snackbar(
          'Sign in failed',
          response.message,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFB00020),
          colorText: Colors.white,
          margin: const EdgeInsets.all(16),
          borderRadius: 12,
          duration: const Duration(seconds: 4),
        );
      }
    } catch (_) {
      errorMessage.value = 'Unable to sign in. Please try again.';
      Get.snackbar('Login failed', errorMessage.value,
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      islogin.value = false;
    }
  }
}
