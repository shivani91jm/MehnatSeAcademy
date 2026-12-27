import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:mehnatse_product/repositories/payment/payment_repository.dart';
import 'package:web/web.dart' as web;

class BulkPaymentGateway {
  late final JSFunction _successListener;
  late final JSFunction _failureListener;
  String? _expectedOrderId;
  late void Function(String, String, String) _onSuccess;
  late void Function(String) _onFailure;

  void open({
    required PaymentOrder order,
    required String name,
    required String email,
    required String mobile,
    required void Function(String paymentId, String orderId, String signature) onSuccess,
    required void Function(String message) onFailure,
  }) {
    _expectedOrderId = order.orderId;
    _onSuccess = onSuccess;
    _onFailure = onFailure;
    _successListener = ((web.Event event) {
      final detail = (event as web.CustomEvent).detail;
      final paymentId = _value(detail, 'payment_id');
      final orderId = _value(detail, 'order_id');
      final signature = _value(detail, 'signature');
      _detachListeners();
      if (orderId != _expectedOrderId) {
        _onFailure('Payment order mismatch. Your cart remains saved.');
        return;
      }
      _onSuccess(paymentId, orderId, signature);
    }).toJS;
    _failureListener = ((web.Event event) {
      final detail = (event as web.CustomEvent).detail;
      final message = _value(detail, 'description');
      _detachListeners();
      _onFailure(message.isEmpty
          ? 'Payment failed or was cancelled. Your cart remains saved.'
          : 'Payment failed: $message');
    }).toJS;

    web.window.addEventListener('razorpay_bulk_success', _successListener);
    web.window.addEventListener('razorpay_bulk_failed', _failureListener);

    final function = web.window.getProperty('openRazorpayBulkCheckout'.toJS);
    if (function == null) {
      throw StateError('Razorpay bulk checkout JavaScript was not loaded.');
    }
    final payload = jsonEncode({
      'key': order.keyId,
      'orderId': order.orderId,
      'amount': order.amount,
      'name': name,
      'email': email,
      'mobile': mobile,
    });
    (function as JSFunction).callAsFunction(null, payload.toJS);
  }

  String _value(JSAny? detail, String key) {
    if (detail == null) return '';
    try {
      return (detail as JSObject).getProperty(key.toJS).dartify()?.toString() ?? '';
    } catch (_) {
      return '';
    }
  }

  void _detachListeners() {
    web.window.removeEventListener('razorpay_bulk_success', _successListener);
    web.window.removeEventListener('razorpay_bulk_failed', _failureListener);
  }

  void dispose() => _detachListeners();
}
