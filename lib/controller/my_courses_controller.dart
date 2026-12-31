import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:mehnatse_product/controller/cart_controller.dart';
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
  final hasLoaded = false.obs;
  final isAuthenticated = false.obs;
  final userId = 0.obs;
  final enrolledCourses = <PurchaseCourses>[].obs;
  final purchasedCourseIds = <int>{}.obs;
  final errorMessage = ''.obs;
  final searchQuery = ''.obs;
  final selectedFilter = 'All'.obs;
  Future<void>? _loadFuture;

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

  Future<void> loadCourses() {
    final pending = _loadFuture;
    if (pending != null) return pending;
    final request = _loadCourses();
    _loadFuture = request;
    return request.whenComplete(() {
      if (identical(_loadFuture, request)) _loadFuture = null;
    });
  }

  Future<void> _loadCourses() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final loggedIn = await _auth.isLoggedIn();
      isAuthenticated.value = loggedIn;
      if (!loggedIn) {
        enrolledCourses.clear();
        purchasedCourseIds.clear();
        userId.value = 0;
        await _removePurchasedFromCart();
        return;
      }

      final storedUserId = await _storage.read(key: 'user_id');
      final parsedUserId = int.tryParse(storedUserId ?? '');
      if (parsedUserId == null || parsedUserId <= 0) {
        isAuthenticated.value = false;
        enrolledCourses.clear();
        purchasedCourseIds.clear();
        await _removePurchasedFromCart();
        errorMessage.value = 'Your session could not be verified. Please sign in again.';
        return;
      }
      userId.value = parsedUserId;

      final response = await _courses.getMyCourselist(userId: parsedUserId);
      final sessionStillValid = await _auth.isLoggedIn();
      final currentUserId = int.tryParse(
        await _storage.read(key: 'user_id') ?? '',
      );
      if (!sessionStillValid || currentUserId != parsedUserId) {
        isAuthenticated.value = false;
        userId.value = 0;
        enrolledCourses.clear();
        purchasedCourseIds.clear();
        await _removePurchasedFromCart();
        return;
      }

      if (response.success &&
          response.data != null &&
          response.data!.userId == parsedUserId) {
        // This endpoint is the user's purchase/enrollment endpoint. Apply a
        // second strict allow-list check before anything reaches the UI.
        final verified = (response.data!.courses ?? <PurchaseCourses>[])
            .where((course) =>
                course.id != null &&
                course.id! > 0 &&
                course.isVerifiedPurchase)
            .toList(growable: false);
        enrolledCourses.assignAll(verified);
        purchasedCourseIds.assignAll(verified.map((course) => course.id!));
        await _removePurchasedFromCart();
      } else {
        enrolledCourses.clear();
        purchasedCourseIds.clear();
        await _removePurchasedFromCart();
        errorMessage.value = response.data?.userId != null &&
                response.data!.userId != parsedUserId
            ? 'The purchases response did not match the signed-in account.'
            : response.data?.userId == null
                ? 'The purchases response did not identify the signed-in account.'
                : response.message.isNotEmpty
                    ? response.message
                    : 'We could not load your enrolled courses.';
      }
    } catch (error) {
      enrolledCourses.clear();
      purchasedCourseIds.clear();
      await _removePurchasedFromCart();
      errorMessage.value = 'Unable to load courses. Please try again.';
    } finally {
      isLoading.value = false;
      hasLoaded.value = true;
    }
  }

  /// Wait for any startup load, then refresh the current account's purchases.
  Future<void> refreshCourses() async {
    final pending = _loadFuture;
    if (pending != null) await pending;
    await loadCourses();
  }

  void clearPurchasedState() {
    enrolledCourses.clear();
    purchasedCourseIds.clear();
    userId.value = 0;
    isAuthenticated.value = false;
    hasLoaded.value = false;
  }

  Future<void> _removePurchasedFromCart() async {
    if (!Get.isRegistered<CartController>()) return;
    await Get.find<CartController>()
        .removePurchasedCourses(purchasedCourseIds.toSet());
  }

  void setSearchQuery(String value) => searchQuery.value = value;

  void setFilter(String value) {
    if (filters.contains(value)) selectedFilter.value = value;
  }

  Future<void> openCourse(PurchaseCourses course) async {
    final id = course.id;
    if (id == null || id <= 0 || userId.value <= 0) {
      errorMessage.value = 'Course information is incomplete. Please refresh.';
      return;
    }
    await Get.toNamed(
      AppRoutes.courseDetails,
      arguments: {'courseId': id, 'userId': userId.value},
    );
    await refreshCourses();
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
