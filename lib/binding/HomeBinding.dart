import 'package:get/get.dart';
import 'package:mehnatse_product/controller/CourseControllerl.dart';
import 'package:mehnatse_product/controller/home_controller.dart';
import 'package:mehnatse_product/repositories/CourseRepository.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(() => HomeController());
    Get.lazyPut<CourseRepository>(() => CourseRepository());
    Get.lazyPut<CourseController>(
      () => CourseController(repository: Get.find<CourseRepository>()),
    );
  }
}
