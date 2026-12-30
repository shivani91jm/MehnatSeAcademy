import 'dart:async';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import 'package:mehnatse_product/config/payment_config.dart';
import 'package:mehnatse_product/network/ApiConfig.dart';

class PaymentOrder {
  const PaymentOrder({
    required this.keyId,
    required this.orderId,
    required this.amount,
    required this.currency,
    this.pricePaise,
    this.gstPaise,
    this.discountAmount = 0,
  });

  final String keyId;
  final String orderId;
  final int amount;
  final String currency;
  final int? pricePaise;
  final int? gstPaise;
  final int discountAmount;
}

class PaymentRepository {
  PaymentRepository({http.Client? client}) : _client = client ?? http.Client();

  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static const Duration _timeout = Duration(seconds: 30);

  final http.Client _client;

  Future<Map<String, String>> _headers(String token) async {
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token.trim().isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  // --------------------------------------------------
  // CREATE SINGLE COURSE ORDER
  // --------------------------------------------------

  Future<PaymentOrder> createOrder({
    required int courseId,
    required String userId,
    required String token,
  }) async {
    if (courseId <= 0 ||
        int.tryParse(userId) == null ||
        int.parse(userId) <= 0) {
      throw const PaymentException('Invalid student or course.');
    }

    final response = await _client
        .post(
          Uri.parse(ApiConfig.createOrderUrl),
          headers: await _headers(token),
          body: jsonEncode({
            'user_id': int.parse(userId),
            'course_id': courseId,
          }),
        )
        .timeout(_timeout);

    final data = _decode(response);

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        data['success'] != true) {
      throw PaymentException(
        '${data['message'] ?? 'Unable to create payment order.'} '
        '(HTTP ${response.statusCode})',
      );
    }

    final serverKey = data['key_id']?.toString() ?? '';
    final orderId = data['order_id']?.toString() ?? '';
    final amount = _parseWholeNumber(data['amount']) ?? 0;
    final currency = data['currency']?.toString() ?? '';
    final pricePaise = _parseMoneyPaise(data['price']);
    final gstPaise = _parseMoneyPaise(data['gst']);
    final totalPaise = _parseMoneyPaise(data['total']);

    if (!PaymentConfig.isTestKey(serverKey)) {
      throw const PaymentException('Only Razorpay Test Keys are allowed.');
    }

    if (!PaymentConfig.hasValidConfiguredTestKey ||
        PaymentConfig.razorpayKeyId != serverKey) {
      throw const PaymentException(
        'Razorpay Test Key does not match the configured key.',
      );
    }

    if (orderId.isEmpty ||
        amount <= 0 ||
        currency != 'INR' ||
        pricePaise == null ||
        pricePaise <= 0 ||
        gstPaise == null ||
        gstPaise < 0 ||
        totalPaise != amount ||
        pricePaise + gstPaise != amount) {
      throw const PaymentException(
        'Invalid payment order details received from server.',
      );
    }

    return PaymentOrder(
      keyId: serverKey,
      orderId: orderId,
      amount: amount,
      currency: currency,
      pricePaise: pricePaise,
      gstPaise: gstPaise,
    );
  }

  // --------------------------------------------------
  // CREATE BULK ORDER
  // --------------------------------------------------

  Future<PaymentOrder> createBulkOrder({
    required List<int> courseIds,
    required String userId,
    required String token,
    required int amountPaise,
    String couponCode = '',
  }) async {
    if (courseIds.isEmpty ||
        courseIds.any((id) => id <= 0) ||
        int.tryParse(userId) == null ||
        amountPaise <= 0) {
      throw const PaymentException('Invalid bulk payment details.');
    }

    final response = await _client
        .post(
          Uri.parse(ApiConfig.bulkCreateOrderUrl),
          headers: await _headers(token),
          body: jsonEncode({
            'user_id': int.parse(userId),
            'course_ids': courseIds,
            'amount': amountPaise,
            if (couponCode.trim().isNotEmpty) 'coupon_code': couponCode.trim(),
          }),
        )
        .timeout(_timeout);

    final data = _decode(response);

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        data['success'] != true) {
      throw PaymentException(
        '${data['message'] ?? 'Unable to create bulk order.'} '
        '(HTTP ${response.statusCode})',
      );
    }

    final serverKey = data['key_id']?.toString() ?? '';
    final orderId = data['order_id']?.toString() ?? '';
    final amount = int.tryParse(data['amount']?.toString() ?? '') ?? 0;
    final currency = data['currency']?.toString() ?? 'INR';
    final discountAmount =
        int.tryParse(data['discount_amount']?.toString() ?? '0') ?? 0;

    if (!PaymentConfig.isTestKey(serverKey) ||
        !PaymentConfig.hasValidConfiguredTestKey ||
        serverKey != PaymentConfig.razorpayKeyId) {
      throw const PaymentException(
        'Invalid Razorpay Test Key returned by server.',
      );
    }

    if (orderId.isEmpty ||
        amount <= 0 ||
        currency != 'INR' ||
        discountAmount < 0) {
      throw const PaymentException(
        'Invalid bulk order details returned by server.',
      );
    }

    return PaymentOrder(
      keyId: serverKey,
      orderId: orderId,
      amount: amount,
      currency: currency,
      discountAmount: discountAmount,
    );
  }

  // --------------------------------------------------
  // VERIFY BULK PAYMENT
  // --------------------------------------------------

  Future<void> verifyBulkPayment({
    required List<int> courseIds,
    required String userId,
    required String token,
    required String orderId,
    required String paymentId,
    required String signature,
  }) async {
    if (courseIds.isEmpty ||
        paymentId.isEmpty ||
        signature.isEmpty ||
        orderId.isEmpty) {
      throw const PaymentException(
        'Bulk payment verification details are incomplete.',
      );
    }

    final response = await _client
        .post(
          Uri.parse(ApiConfig.bulkPaymentStatusUrl),
          headers: await _headers(token),
          body: jsonEncode({
            'user_id': int.parse(userId),
            'course_ids': courseIds,
            'order_id': orderId,
            'payment_id': paymentId,
            'signature': signature,
            'status': 'success',
          }),
        )
        .timeout(_timeout);

    final data = _decode(response);

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        data['success'] != true ||
        data['verified'] != true) {
      throw PaymentException(
        '${data['message'] ?? 'Bulk payment verification failed.'} '
        '(HTTP ${response.statusCode})',
      );
    }
  }

  // --------------------------------------------------
  // VERIFY SINGLE COURSE PAYMENT
  // --------------------------------------------------

  Future<void> verifyPayment({
    required int courseId,
    required String userId,
    required String token,
    required String orderId,
    required String paymentId,
    required String signature,
  }) async {
    final parsedUserId = int.tryParse(userId);

    if (parsedUserId == null ||
        parsedUserId <= 0 ||
        courseId <= 0 ||
        paymentId.trim().isEmpty ||
        signature.trim().isEmpty ||
        orderId.trim().isEmpty) {
      throw const PaymentException(
        'Payment verification details are incomplete.',
      );
    }

    final response = await _client
        .post(
          Uri.parse(ApiConfig.paymentStatusUrl),
          headers: await _headers(token),
          body: jsonEncode({
            'user_id': parsedUserId,
            'course_id': courseId,
            'order_id': orderId,
            'payment_id': paymentId,
            'signature': signature,
            'status': 'success',
          }),
        )
        .timeout(_timeout);

    final data = _decode(response);

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        data['success'] != true ||
        data['verified'] != true ||
        data['enrolled'] != true) {
      throw PaymentException(
        '${data['message'] ?? 'Payment verification or enrollment failed.'} '
        '(HTTP ${response.statusCode})',
      );
    }

    // Confirm that the server response belongs to this checkout.
    final responseUserId = int.tryParse(data['user_id']?.toString() ?? '');
    final responseCourseId = int.tryParse(data['course_id']?.toString() ?? '');

    if (responseUserId != parsedUserId ||
        responseCourseId != courseId ||
        data['order_id']?.toString() != orderId ||
        data['payment_id']?.toString() != paymentId) {
      throw const PaymentException(
        'Server verification response does not match this payment.',
      );
    }
  }

  // --------------------------------------------------
  // GET CURRENT LOGGED-IN USER
  // --------------------------------------------------

  Future<Map<String, String>> loadSignedInUser() async {
    final token = await _storage.read(key: 'auth_token') ?? '';

    final userId = await _storage.read(key: 'user_id') ?? '';

    final demoSession = await _storage.read(key: 'demo_session') == 'true';

    final parsedUserId = int.tryParse(userId);

    if (token.trim().isEmpty ||
        parsedUserId == null ||
        parsedUserId <= 0 ||
        demoSession) {
      throw const PaymentAuthenticationException();
    }

    return {
      'token': token,
      'userId': parsedUserId.toString(),
      'name': await _storage.read(key: 'user_name') ?? '',
      'email': await _storage.read(key: 'user_email') ?? '',
      'mobile': await _storage.read(key: 'user_mobile') ?? '',
    };
  }

  // --------------------------------------------------
  // JSON RESPONSE HANDLER
  // --------------------------------------------------

  Map<String, dynamic> _decode(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } on FormatException {
      // Handle invalid JSON below.
    }

    final body = response.body.trim();

    final diagnostic = body.isEmpty
        ? 'Empty response body'
        : body.length > 280
        ? '${body.substring(0, 280)}...'
        : body;

    throw PaymentException(
      'Payment API returned invalid JSON '
      '(HTTP ${response.statusCode}): $diagnostic',
    );
  }

  int? _parseWholeNumber(dynamic value) {
    if (value is int) return value;
    if (value is num && value.isFinite && value == value.roundToDouble()) {
      return value.toInt();
    }

    final parsed = num.tryParse(value?.toString() ?? '');
    if (parsed == null ||
        !parsed.isFinite ||
        parsed != parsed.roundToDouble()) {
      return null;
    }
    return parsed.toInt();
  }

  int? _parseMoneyPaise(dynamic value) {
    final parsed = value is num ? value : num.tryParse(value?.toString() ?? '');
    if (parsed == null || !parsed.isFinite) return null;
    return (parsed * 100).round();
  }

  void close() {
    _client.close();
  }
}

class PaymentException implements Exception {
  const PaymentException(this.message);

  final String message;

  @override
  String toString() => message;
}

class PaymentAuthenticationException extends PaymentException {
  const PaymentAuthenticationException()
    : super('Please sign in with your registered student account to pay.');
}
