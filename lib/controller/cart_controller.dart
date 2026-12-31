import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mehnatse_product/config/payment_config.dart';
import 'package:mehnatse_product/config/demo_mode.dart';
import 'package:mehnatse_product/services/demo_session_store.dart';
import 'package:mehnatse_product/models/course/Course.dart';
import 'package:mehnatse_product/controller/my_courses_controller.dart';
import 'package:mehnatse_product/repositories/auth/auth_repository.dart';
import 'package:mehnatse_product/repositories/payment/payment_repository.dart';
import 'package:mehnatse_product/routes/app_routes.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class CartController extends GetxController {
  CartController({AuthRepository? authRepository})
      : _auth = authRepository ?? AuthRepository();

  static const _legacyStorageKey = 'mehnatse_cart_v1';
  static const _cartKeyPrefix = 'mehnatse_cart_v1_user_';
  static const _secureStorage = FlutterSecureStorage();
  String? _activeUserId;
  String? _storageKeyFor(String userId) => '$_cartKeyPrefix$userId';
  static const double taxRate = .05;

  final AuthRepository _auth;
  final RxList<Course> items = <Course>[].obs;
  final RxBool isReady = false.obs;
  final RxBool isCheckingOut = false.obs;
  final RxString checkoutMessage = ''.obs;

  Future<void>? _restoreFuture;

  int get itemCount => items.length;
  double get subtotal =>
      items.fold<double>(0, (sum, course) => sum + course.price);
  double get taxableAmount => subtotal;
  double get taxAmount => taxableAmount * taxRate;
  double get total => taxableAmount + taxAmount;
  int get totalPaise => (total * 100).round();
  bool containsCourse(int courseId) =>
      items.any((course) => course.id == courseId);

  @override
  void onInit() {
    super.onInit();
    _restoreFuture = restoreCart();
  }

  Future<void> restoreCart() async {
    // Never retain another session's in-memory cart while resolving storage.
    items.clear();
    _activeUserId = null;
    try {
      final userId = (await _secureStorage.read(key: 'user_id') ?? '').trim();
      final token = (await _secureStorage.read(key: 'auth_token') ?? '').trim();
      final prefs = await SharedPreferences.getInstance();
      if (userId.isEmpty || token.isEmpty) {
        await prefs.remove(_legacyStorageKey);
        _activeUserId = null;
        return;
      }
      _activeUserId = userId;
      final raw = prefs.getString(_storageKeyFor(userId)!);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is! List) return;
      final restored = decoded
          .whereType<Map>()
          .map((entry) => Course.fromJson(Map<String, dynamic>.from(entry)))
          .where((course) => course.id > 0)
          .toList();
      items.assignAll(restored);
    } catch (_) {
      checkoutMessage.value = 'Your saved cart could not be restored.';
    } finally {
      isReady.value = true;
    }
  }

  Future<void> _ready() async {
    if (!isReady.value) {
      await (_restoreFuture ??= restoreCart());
    }
  }

  Future<void> addCourse(Course course) async {
    await _ready();
    await _ensureSignedIn();
    if (course.id <= 0) {
      throw ArgumentError.value(course.id, 'course.id', 'Invalid course ID');
    }
    if (!containsCourse(course.id)) {
      items.add(course);
      await _persist();
    }
  }

  Future<void> addCourseAndCheckout(Course course) async {
    try {
      if (course.id <= 0) {
        throw ArgumentError.value(course.id, 'course.id', 'Invalid course ID');
      }

      if (!await _auth.isLoggedIn()) {
        await Get.toNamed(
          AppRoutes.login,
          arguments: const {'returnToPrevious': true},
        );
        if (!await _auth.isLoggedIn()) return;
        await restoreCart();
      }

      // A visitor can arrive here from the public catalogue. After login,
      // refresh the signed-in account's verified enrollments before adding
      // anything to the cart or opening checkout.
      if (Get.isRegistered<MyCoursesController>()) {
        final purchases = Get.find<MyCoursesController>();
        await purchases.refreshCourses();

        if (purchases.purchasedCourseIds.contains(course.id)) {
          await removePurchasedCourses({course.id});
          final userId = purchases.userId.value;
          if (userId > 0) {
            await Get.toNamed(
              AppRoutes.courseDetails,
              arguments: {'courseId': course.id, 'userId': userId},
            );
          } else {
            await Get.toNamed(AppRoutes.myCourses);
          }
          return;
        }
      }

      await addCourse(course);
      Get.toNamed(AppRoutes.checkout);
    } catch (error) {
      Get.snackbar(
        'Could not add course',
        error.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Remove courses once the purchases API confirms they are enrolled.
  Future<void> removePurchasedCourses(Set<int> purchasedIds) async {
    if (purchasedIds.isEmpty) return;
    await _ready();
    final previousLength = items.length;
    items.removeWhere((course) => purchasedIds.contains(course.id));
    if (items.length != previousLength) {
      await _persist();
    }
  }

  Future<void> removeCourse(int courseId) async {
    await _ready();
    items.removeWhere((course) => course.id == courseId);
    await _persist();
  }

  Future<void> clearCart() async {
    items.clear();
    await _persist();
  }

  Future<void> _removePurchased(Iterable<int> courseIds) async {
    final purchased = courseIds.toSet();
    items.removeWhere((course) => purchased.contains(course.id));
    await _persist();
  }

  Future<void> browseCourses() async {
    await Get.toNamed(AppRoutes.courses);
  }

  Future<void> startCheckout() async {
    await _ready();
    if (items.isEmpty || isCheckingOut.value) return;

    if (DemoMode.enabled) {
      isCheckingOut.value = true;
      checkoutMessage.value = '';
      try {
        if (!await _auth.isLoggedIn()) {
          await Get.toNamed(AppRoutes.login, arguments: const {'returnToPrevious': true});
          if (!await _auth.isLoggedIn()) throw const PaymentAuthenticationException();
          await restoreCart();
        }
        final courseIds = items.map((course) => course.id).toList(growable: false);
        await DemoSessionStore.enroll(courseIds);
        await _removePurchased(courseIds);
        isCheckingOut.value = false;
        _showMessage('Demo checkout complete. No money was charged. Your demo enrollments are available in My Courses.');
        Get.offAllNamed(AppRoutes.myCourses);
      } catch (error) {
        isCheckingOut.value = false;
        _showMessage('Demo checkout could not be completed: $error');
      }
      return;
    }

    if (!PaymentConfig.enabled) {
      _showMessage(
        'Online payments are disabled in this demo build. Your cart is saved; no payment has been attempted.',
      );
      return;
    }

    if (items.length != 1) {
      _showMessage(
        'Bulk checkout is not available yet. Please checkout one course at a time.',
      );
      return;
    }

    // The bulk-order endpoint is not deployed; use the existing single-order checkout.
    await Get.toNamed(AppRoutes.payment, arguments: items.single);
  }

  Future<void> clearForLogout() async {
    items.clear();
    final prefs = await SharedPreferences.getInstance();
    for (final key in prefs.getKeys()) {
      if (key == _legacyStorageKey || key.startsWith(_cartKeyPrefix)) {
        await prefs.remove(key);
      }
    }
    _activeUserId = null;
    isReady.value = true;
  }

  Future<void> _ensureSignedIn() async {
    final userId = (await _secureStorage.read(key: 'user_id') ?? '').trim();
    final token = (await _secureStorage.read(key: 'auth_token') ?? '').trim();
    if (userId.isEmpty || token.isEmpty) {
      await clearForLogout();
      throw const PaymentAuthenticationException();
    }
    if (_activeUserId != userId) {
      items.clear();
      _activeUserId = userId;
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKeyFor(userId)!);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          items.assignAll(decoded.whereType<Map>()
              .map((e) => Course.fromJson(Map<String, dynamic>.from(e)))
              .where((c) => c.id > 0));
        }
      }
    }
  }

  Future<void> _persist() async {
    final userId = (await _secureStorage.read(key: 'user_id') ?? '').trim();
    final token = (await _secureStorage.read(key: 'auth_token') ?? '').trim();
    if (userId.isEmpty || token.isEmpty) {
      items.clear();
      return;
    }
    _activeUserId = userId;
    final prefs = await SharedPreferences.getInstance();
    final payload = items.map((course) => {
      'id': course.id,
      'category': course.category,
      'title': course.title,
      'short_description': course.shortDescription,
      'full_description': course.fullDescription,
      'teacher_name': course.teacherName,
      'price': course.price,
      'duration_days': course.durationDays,
      'image': course.image,
      'status': course.status,
      'created_at': course.createdAt,
      'last_updated': course.lastUpdated,
      'review_start': course.reviewStart,
      'is_live': course.isLive,
      'active_room': course.activeRoom,
      'live_url': course.liveUrl,
      'live_status': course.liveStatus,
    }).toList();
    await prefs.setString(_storageKeyFor(userId)!, jsonEncode(payload));
  }

  void _showMessage(String message) {
    Get.snackbar(
      'Checkout',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xffedf6ff),
      colorText: const Color(0xff092b70),
      duration: const Duration(seconds: 5),
    );
  }

}
