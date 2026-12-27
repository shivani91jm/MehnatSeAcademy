import 'package:get/get.dart';
import 'package:mehnatse_product/repositories/auth/auth_repository.dart';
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
    isLoading.value = true;
    errorMessage.value = '';
    final response = await repository.register(
      name: name,
      email: email,
      mobile: mobile,
      password: password,
    );
    isLoading.value = false;
    if (response.isSuccess) {
      Get.offAllNamed(AppRoutes.main);
    } else {
      errorMessage.value = response.message;
      Get.snackbar('Error', response.message);
    }
  }

  Future<void> login({required String email, required String password}) async {
    if (islogin.value) return;
    islogin.value = true;
    final response = await repository.login(login: email, password: password);
    islogin.value = false;
    if (response.isSuccess) {
      final arguments = Get.arguments;
      final returnToPrevious = arguments is Map &&
          arguments['returnToPrevious'] == true;
      if (returnToPrevious && Get.key.currentState?.canPop() == true) {
        Get.back(result: true);
      } else {
        Get.offAllNamed(AppRoutes.main);
      }
    } else {
      errorMessage.value = response.message;
      Get.snackbar('Error', response.message);
    }
  }
}
