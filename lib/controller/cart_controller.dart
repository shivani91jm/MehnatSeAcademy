import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mehnatse_product/config/payment_config.dart';
import 'package:mehnatse_product/config/demo_mode.dart';
import 'package:mehnatse_product/controller/my_courses_controller.dart';
import 'package:mehnatse_product/services/demo_session_store.dart';
import 'package:mehnatse_product/models/course/Course.dart';
import 'package:mehnatse_product/repositories/auth/auth_repository.dart';
import 'package:mehnatse_product/repositories/payment/payment_repository.dart';
import 'package:mehnatse_product/routes/app_routes.dart';
import 'package:mehnatse_product/services/bulk_payment_gateway.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class CartController extends GetxController {
  CartController({
    AuthRepository? authRepository,
    PaymentRepository? paymentRepository,
  })  : _auth = authRepository ?? AuthRepository(),
        _payments = paymentRepository ?? PaymentRepository();

  static const _legacyStorageKey = 'mehnatse_cart_v1';
  static const _cartKeyPrefix = 'mehnatse_cart_v1_user_';
  static const _secureStorage = FlutterSecureStorage();
  String? _activeUserId;
  String? _storageKeyFor(String userId) => '$_cartKeyPrefix$userId';
  static const double taxRate = .05;

  final AuthRepository _auth;
  final PaymentRepository _payments;
  final RxList<Course> items = <Course>[].obs;
  final RxBool isReady = false.obs;
  final RxBool isCheckingOut = false.obs;
  final RxString couponCode = ''.obs;
  final RxInt serverDiscountPaise = 0.obs;
  final RxString checkoutMessage = ''.obs;

  BulkPaymentGateway? _gateway;
  bool _verificationInProgress = false;
  Future<void>? _restoreFuture;

  int get itemCount => items.length;
  double get subtotal =>
      items.fold<double>(0, (sum, course) => sum + course.price);
  double get discount => serverDiscountPaise.value / 100;
  double get taxableAmount => (subtotal - discount).clamp(0, double.infinity).toDouble();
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
      serverDiscountPaise.value = 0;
      await _persist();
    }
  }

  Future<void> addCourseAndCheckout(Course course) async {
    try {
      if (!await _auth.isLoggedIn()) {
        await Get.toNamed(AppRoutes.login, arguments: const {'returnToPrevious': true});
        if (!await _auth.isLoggedIn()) return;
        await restoreCart();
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
      serverDiscountPaise.value = 0;
      await _persist();
    }
  }

  Future<void> removeCourse(int courseId) async {
    await _ready();
    items.removeWhere((course) => course.id == courseId);
    serverDiscountPaise.value = 0;
    await _persist();
  }

  Future<void> clearCart() async {
    items.clear();
    couponCode.value = '';
    serverDiscountPaise.value = 0;
    await _persist();
  }

  Future<void> _removePurchased(Iterable<int> courseIds) async {
    final purchased = courseIds.toSet();
    items.removeWhere((course) => purchased.contains(course.id));
    if (items.isEmpty) {
      couponCode.value = '';
      serverDiscountPaise.value = 0;
    }
    await _persist();
  }

  void setCouponCode(String value) {
    couponCode.value = value.trim();
    serverDiscountPaise.value = 0;
  }

  Future<void> browseCourses() async {
    await Get.toNamed(AppRoutes.courses);
  }

  Future<void> startBulkCheckout() async {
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
        if (Get.isRegistered<MyCoursesController>()) {
          await Get.find<MyCoursesController>().refreshCourses();
        }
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

    isCheckingOut.value = true;
    checkoutMessage.value = '';
    serverDiscountPaise.value = 0;
    try {
      if (!await _auth.isLoggedIn()) {
        await Get.toNamed(AppRoutes.login, arguments: const {'returnToPrevious': true});
        if (!await _auth.isLoggedIn()) throw const PaymentAuthenticationException();
        await restoreCart();
      }

      final user = await _payments.loadSignedInUser();
      final courseIds = items.map((course) => course.id).toList(growable: false);
      final expectedAmount = totalPaise;
      final order = await _payments.createBulkOrder(
        courseIds: courseIds,
        userId: user['userId']!,
        token: user['token']!,
        amountPaise: expectedAmount,
        couponCode: couponCode.value,
      );
      serverDiscountPaise.value = order.discountAmount;
      final validatedAmount = totalPaise;

      if (order.amount != validatedAmount) {
        throw PaymentException(
          'The server total does not match this cart. Expected ₹${(validatedAmount / 100).toStringAsFixed(2)} after the validated discount, received ₹${(order.amount / 100).toStringAsFixed(2)}. Please refresh the cart or contact support.',
        );
      }

      _gateway?.dispose();
      _gateway = BulkPaymentGateway();
      _gateway!.open(
        order: order,
        name: user['name']!.isEmpty ? 'Mehnat Se Student' : user['name']!,
        email: user['email']!,
        mobile: user['mobile']!,
        onSuccess: (paymentId, orderId, signature) {
          _verifyBulkPayment(
            courseIds: courseIds,
            user: user,
            paymentId: paymentId,
            orderId: orderId,
            signature: signature,
          );
        },
        onFailure: (message) {
          isCheckingOut.value = false;
          _showMessage(message);
        },
      );
    } catch (error) {
      isCheckingOut.value = false;
      _showMessage(error.toString());
    }
  }

  Future<void> _verifyBulkPayment({
    required List<int> courseIds,
    required Map<String, String> user,
    required String paymentId,
    required String orderId,
    required String signature,
  }) async {
    if (_verificationInProgress) return;
    _verificationInProgress = true;
    try {
      await _payments.verifyBulkPayment(
        courseIds: courseIds,
        userId: user['userId']!,
        token: user['token']!,
        orderId: orderId,
        paymentId: paymentId,
        signature: signature,
      );
      await _removePurchased(courseIds);
      isCheckingOut.value = false;
      _showMessage('Payment verified. Your courses are now available in My Courses.');
      Get.offAllNamed(AppRoutes.myCourses);
    } catch (error) {
      isCheckingOut.value = false;
      _showMessage(
        'Payment was received, but verification is not complete. Course access remains locked and your cart is saved. ${error.toString()}',
      );
    } finally {
      _verificationInProgress = false;
    }
  }

  Future<void> clearForLogout() async {
    items.clear();
    couponCode.value = '';
    serverDiscountPaise.value = 0;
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

  @override
  void onClose() {
    _gateway?.dispose();
    _payments.close();
    super.onClose();
  }
}
