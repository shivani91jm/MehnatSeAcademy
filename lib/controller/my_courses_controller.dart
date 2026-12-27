import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:mehnatse_product/config/demo_mode.dart';
import 'package:mehnatse_product/models/course/MyCourse.dart';
import 'package:mehnatse_product/repositories/CourseRepository.dart';
import 'package:mehnatse_product/repositories/auth/auth_repository.dart';
import 'package:mehnatse_product/routes/app_routes.dart';

class MyCoursesController extends GetxController {
  MyCoursesController({
    CourseRepository? courseRepository,
    AuthRepository? authRepository,
  })  : _courses = courseRepository ?? CourseRepository(),
        _auth = authRepository ?? AuthRepository();

  final CourseRepository _courses;
  final AuthRepository _auth;
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  final isLoading = false.obs;
  final isAuthenticated = false.obs;
  final userId = 0.obs;
  final enrolledCourses = <PurchaseCourses>[].obs;
  final errorMessage = ''.obs;
  final searchQuery = ''.obs;
  final selectedFilter = 'All'.obs;

  static const filters = ['All', 'In Progress', 'Completed'];

  List<PurchaseCourses> get filteredCourses {
    final query = searchQuery.value.trim().toLowerCase();
    return enrolledCourses.where((course) {
      final title = (course.title ?? '').toLowerCase();
      final instructor = (course.teacherName ?? '').toLowerCase();
      final matchesQuery =
          query.isEmpty || title.contains(query) || instructor.contains(query);
      final progress = _progressOf(course);
      final matchesFilter = switch (selectedFilter.value) {
        'Completed' => progress >= 100,
        'In Progress' => progress > 0 && progress < 100,
        _ => true,
      };
      return matchesQuery && matchesFilter;
    }).toList();
  }

  int get completedCount =>
      enrolledCourses.where((course) => _progressOf(course) >= 100).length;

  int get inProgressCount => enrolledCourses
      .where((course) {
        final progress = _progressOf(course);
        return progress > 0 && progress < 100;
      })
      .length;

  @override
  void onInit() {
    super.onInit();
    loadCourses();
  }

  Future<void> loadCourses() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final loggedIn = await _auth.isLoggedIn();
      isAuthenticated.value = loggedIn;
      if (!loggedIn) {
        enrolledCourses.clear();
        userId.value = 0;
        return;
      }

      final storedUserId = await _storage.read(key: 'user_id');
      final parsedUserId = int.tryParse(storedUserId ?? '');
      if (parsedUserId == null || parsedUserId <= 0) {
        isAuthenticated.value = false;
        enrolledCourses.clear();
        errorMessage.value = 'Your session could not be verified. Please sign in again.';
        return;
      }
      userId.value = parsedUserId;

      if (DemoMode.enabled) {
        enrolledCourses.assignAll([
          PurchaseCourses(
            id: 101,
            title: 'Complete Flutter & Dart Development',
            description: 'Build cross-platform applications with guided lessons.',
            image: DemoMode.courses[0].image,
            price: 499,
            purchaseStatus: 'demo_enrolled',
            enrolled: true,
            expired: false,
            remainingDays: 320,
            teacherName: DemoMode.courses[0].teacherName,
            batchName: 'Development Batch',
            completionPercentage: 35,
          ),
          PurchaseCourses(
            id: 102,
            title: 'Physics Foundation & Problem Solving',
            description: 'Concepts, numericals and exam-focused practice.',
            image: DemoMode.courses[1].image,
            price: 399,
            purchaseStatus: 'demo_enrolled',
            enrolled: true,
            expired: false,
            remainingDays: 275,
            teacherName: DemoMode.courses[1].teacherName,
            batchName: 'Foundation Batch',
            completionPercentage: 100,
          ),
        ]);
        return;
      }

      final response = await _courses.getMyCourselist(userId: parsedUserId);
      if (response.success && response.data != null) {
        enrolledCourses.assignAll(response.data!.courses ?? <PurchaseCourses>[]);
      } else {
        enrolledCourses.clear();
        errorMessage.value = response.message.isNotEmpty
            ? response.message
            : 'We could not load your enrolled courses.';
      }
    } catch (error) {
      enrolledCourses.clear();
      errorMessage.value = 'Unable to load courses. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshCourses() => loadCourses();

  void setSearchQuery(String value) => searchQuery.value = value;

  void setFilter(String value) {
    if (filters.contains(value)) selectedFilter.value = value;
  }

  void openCourse(PurchaseCourses course) {
    final id = course.id;
    if (id == null || id <= 0 || userId.value <= 0) {
      errorMessage.value = 'Course information is incomplete. Please refresh.';
      return;
    }
    Get.toNamed(
      AppRoutes.courseDetails,
      arguments: {'courseId': id, 'userId': userId.value},
    );
  }

  Future<void> openLogin() async {
    await Get.toNamed(
      AppRoutes.login,
      arguments: const {'returnToPrevious': true},
    );
    await loadCourses();
  }

  static double progressOf(PurchaseCourses course) =>
      _progressOf(course).toDouble();

  static int _progressOf(PurchaseCourses course) {
    final percentage = course.completionPercentage;
    if (percentage != null) return percentage.clamp(0, 100).toInt();
    final total = course.totalLectures ?? 0;
    if (total > 0) {
      final completed = course.completedLectures ?? 0;
      return ((completed / total) * 100).round().clamp(0, 100).toInt();
    }
    final status = (course.purchaseStatus ?? '').toLowerCase();
    return status.contains('complete') ? 100 : 0;
  }
}
