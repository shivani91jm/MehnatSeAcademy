import 'package:get/get.dart';
import 'package:mehnatse_product/controller/my_courses_controller.dart';

class MyCoursesBinding extends Bindings {
  @override
  void dependencies() {
    if (Get.isRegistered<MyCoursesController>()) {
      Get.find<MyCoursesController>().refreshCourses();
    } else {
      Get.put<MyCoursesController>(MyCoursesController(), permanent: true);
    }
  }
}
