import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

class RazorpayWebService {
  static void openCheckout({
    required String key,
    required String orderId,
    required int amount,
    required String name,
    required String email,
    required String mobile,
  }) {
    final jsFunction = web.window.getProperty('openRazorpayCheckout'.toJS);
    if (jsFunction == null) {
      throw StateError('Razorpay Checkout JavaScript function was not loaded.');
    }

    final payload = jsonEncode({
      'key': key,
      'orderId': orderId,
      'amount': amount,
      'name': name,
      'email': email,
      'mobile': mobile,
    });
    (jsFunction as JSFunction).callAsFunction(null, payload.toJS);
  }
}
