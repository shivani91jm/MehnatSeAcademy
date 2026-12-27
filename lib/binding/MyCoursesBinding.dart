import 'package:get/get.dart';
import 'package:mehnatse_product/controller/my_courses_controller.dart';

class MyCoursesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MyCoursesController>(() => MyCoursesController());
  }
}
