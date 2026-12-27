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
    this.discountAmount = 0,
  });

  final String keyId;
  final String orderId;
  final int amount;
  final String currency;
  final int discountAmount;
}

class PaymentRepository {
  PaymentRepository({http.Client? client})
      : _client = client ?? http.Client();

  static const _storage = FlutterSecureStorage();
  static const _timeout = Duration(seconds: 30);

  final http.Client _client;

  Future<Map<String, String>> _headers(String token) async => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

  Future<PaymentOrder> createOrder({
    required int courseId,
    required String userId,
    required String token,
    required int amountPaise,
  }) async {
    // The PHP endpoint must independently load and calculate the payable
    // amount from the database; this client amount is only a consistency hint.
    final response = await _client
        .post(
          Uri.parse(ApiConfig.createOrderUrl),
          headers: await _headers(token),
          body: jsonEncode({
            'user_id': userId,
            'course_id': courseId,
            'amount': amountPaise,
          }),
        )
        .timeout(_timeout);

    final data = _decode(response);
    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        data['success'] != true) {
      throw PaymentException(
        '${data['message']?.toString() ?? 'The payment order could not be created.'} '
        '(HTTP ${response.statusCode})',
      );
    }

    final serverKey = data['key_id']?.toString() ?? '';
    final configuredKey = PaymentConfig.razorpayKeyId;
    if (serverKey.isEmpty || !PaymentConfig.isTestKey(serverKey)) {
      throw const PaymentException(
        'Sandbox payments require a Razorpay Test Key (rzp_test_...). Live keys are blocked.',
      );
    }
    if (!PaymentConfig.hasValidConfiguredTestKey) {
      throw const PaymentException('RAZORPAY_KEY_ID must be a sandbox rzp_test_ key.');
    }
    if (configuredKey.isNotEmpty && configuredKey != serverKey) {
      throw const PaymentException(
        'The configured Razorpay key does not match the payment server.',
      );
    }
    final keyId = serverKey;
    final orderId = data['order_id']?.toString() ?? '';
    final amount = int.tryParse(data['amount']?.toString() ?? '') ?? 0;
    final currency = data['currency']?.toString() ?? 'INR';

    if (keyId.isEmpty || orderId.isEmpty || amount <= 0 ||
        amount != amountPaise || currency != 'INR') {
      throw const PaymentException(
        'The payment server returned incomplete order details.',
      );
    }

    return PaymentOrder(
      keyId: keyId,
      orderId: orderId,
      amount: amount,
      currency: currency,
    );
  }

  Future<PaymentOrder> createBulkOrder({
    required List<int> courseIds,
    required String userId,
    required String token,
    required int amountPaise,
    String couponCode = '',
  }) async {
    if (courseIds.isEmpty || courseIds.any((id) => id <= 0)) {
      throw const PaymentException('Select at least one valid course.');
    }
    final response = await _client
        .post(
          Uri.parse(ApiConfig.bulkCreateOrderUrl),
          headers: await _headers(token),
          body: jsonEncode({
            'user_id': userId,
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
        '${data['message']?.toString() ?? 'The bulk payment order could not be created.'} '
        '(HTTP ${response.statusCode})',
      );
    }

    final serverKey = data['key_id']?.toString() ?? '';
    final configuredKey = PaymentConfig.razorpayKeyId;
    if (serverKey.isEmpty || !PaymentConfig.isTestKey(serverKey)) {
      throw const PaymentException('Sandbox payments require a Razorpay Test Key (rzp_test_...). Live keys are blocked.');
    }
    if (!PaymentConfig.hasValidConfiguredTestKey ||
        (configuredKey.isNotEmpty && configuredKey != serverKey)) {
      throw const PaymentException(
        'The payment server returned an invalid Razorpay Key ID.',
      );
    }
    final orderId = data['order_id']?.toString() ?? '';
    final amount = int.tryParse(data['amount']?.toString() ?? '') ?? 0;
    final currency = data['currency']?.toString() ?? 'INR';
    final discountAmount = int.tryParse(data['discount_amount']?.toString() ?? '0') ?? 0;
    if (orderId.isEmpty || amount <= 0 || amount != amountPaise - discountAmount ||
        currency != 'INR' || discountAmount < 0) {
      throw const PaymentException(
        'The bulk payment server returned incomplete order details.',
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
            'user_id': userId,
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
        '${data['message']?.toString() ?? 'Bulk payment could not be verified. Course access has not been granted.'} '
        '(HTTP ${response.statusCode})',
      );
    }
  }

  Future<void> verifyPayment({
    required int courseId,
    required String userId,
    required String token,
    required String orderId,
    required String paymentId,
    required String signature,
  }) async {
    if (paymentId.isEmpty || signature.isEmpty || orderId.isEmpty) {
      throw const PaymentException(
        'Payment verification details are incomplete.',
      );
    }

    final response = await _client
        .post(
          Uri.parse('${ApiConfig.baseUrl}${ApiConfig.paymentStatus}'),
          headers: await _headers(token),
          body: jsonEncode({
            'user_id': userId,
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
        (data.containsKey('verified') && data['verified'] != true)) {
      throw PaymentException(
        '${data['message']?.toString() ?? 'The payment could not be verified. Course access has not been granted.'} '
        '(HTTP ${response.statusCode})',
      );
    }
  }

  Future<Map<String, String>> loadSignedInUser() async {
    final token = await _storage.read(key: 'auth_token') ?? '';
    final userId = await _storage.read(key: 'user_id') ?? '';
    final demoSession = await _storage.read(key: 'demo_session') == 'true';
    if (token.trim().isEmpty || userId.trim().isEmpty || demoSession) {
      throw const PaymentAuthenticationException();
    }

    return {
      'token': token,
      'userId': userId,
      'name': await _storage.read(key: 'user_name') ?? '',
      'email': await _storage.read(key: 'user_email') ?? '',
      'mobile': await _storage.read(key: 'user_mobile') ?? '',
    };
  }

  Map<String, dynamic> _decode(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) return decoded;
    } on FormatException {
      // Convert invalid JSON into a consistent payment error below.
    }
    final body = response.body.trim();
    final diagnostic = body.isEmpty
        ? 'empty response body'
        : body.length > 280
            ? '${body.substring(0, 280)}…'
            : body;
    throw PaymentException(
      'Payment API returned non-JSON data (HTTP ${response.statusCode}): $diagnostic',
    );
  }

  void close() => _client.close();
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
