import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mehnatse_product/config/payment_config.dart';
import 'package:mehnatse_product/controller/my_courses_controller.dart';
import 'package:mehnatse_product/config/demo_mode.dart';
import 'package:mehnatse_product/services/demo_session_store.dart';
import 'package:mehnatse_product/models/course/Course.dart';
import 'package:mehnatse_product/repositories/auth/auth_repository.dart';
import 'package:mehnatse_product/repositories/payment/payment_repository.dart';
import 'package:mehnatse_product/routes/app_routes.dart';
import 'package:mehnatse_product/services/RazorpayService.dart';
import 'package:web/web.dart' as web;

class PaymentSection extends StatefulWidget {
  final Course product;

  const PaymentSection({super.key, required this.product});

  @override
  State<PaymentSection> createState() => _PaymentSectionState();
}

class _PaymentSectionState extends State<PaymentSection> {
  final PaymentRepository _payments = PaymentRepository();

  bool acceptedTerms = false;
  bool loading = false;
  String? orderId;
  PaymentOrder? _pendingOrder;
  double? _serverPrice;
  double? _serverGst;
  double? _serverTotal;

  late final JSFunction _successListener;
  late final JSFunction _failedListener;
  late final JSFunction _cancelListener;

  double get _price => _serverPrice ?? widget.product.price;
  double get _gst => _serverGst ?? _price * .05;
  double get _total => _serverTotal ?? _price + _gst;
  bool get _demoCheckout => DemoMode.enabled || !PaymentConfig.enabled;

  @override
  void initState() {
    super.initState();
    _successListener = ((web.Event event) {
      final detail = (event as web.CustomEvent).detail;
      _handlePaymentSuccess(detail);
    }).toJS;
    _failedListener = ((web.Event event) {
      final detail = (event as web.CustomEvent).detail;
      _handlePaymentFailed(detail);
    }).toJS;
    _cancelListener = ((web.Event event) {
      _handlePaymentCancelled();
    }).toJS;

    web.window.addEventListener('razorpay_success', _successListener);
    web.window.addEventListener('razorpay_failed', _failedListener);
    web.window.addEventListener('razorpay_cancel', _cancelListener);
  }

  @override
  void dispose() {
    web.window.removeEventListener('razorpay_success', _successListener);
    web.window.removeEventListener('razorpay_failed', _failedListener);
    web.window.removeEventListener('razorpay_cancel', _cancelListener);
    _payments.close();
    super.dispose();
  }

  Future<Map<String, String>> _requireUser() async {
    if (_demoCheckout) {
      throw const PaymentException(
        'Online payments are disabled in demo builds. Build with DEMO_MODE=false and ENABLE_RAZORPAY=true to enable Razorpay.',
      );
    }
    if (!await AuthRepository().isLoggedIn()) {
      await Get.toNamed(
        AppRoutes.login,
        arguments: const {'returnToPrevious': true},
      );
    }
    return _payments.loadSignedInUser();
  }

  Future<void> startPayment() async {
    if (!acceptedTerms || loading) return;
    setState(() => loading = true);
    if (DemoMode.enabled) {
      try {
        final auth = AuthRepository();
        if (!await auth.isLoggedIn()) {
          await Get.toNamed(
            AppRoutes.login,
            arguments: const {'returnToPrevious': true},
          );
        }
        if (!await auth.isLoggedIn())
          throw const PaymentAuthenticationException();
        await DemoSessionStore.enroll([widget.product.id]);
        if (Get.isRegistered<MyCoursesController>()) {
          await Get.find<MyCoursesController>().refreshCourses();
        }
        if (!mounted) return;
        _showMessage('Demo enrollment complete. No money was charged.');
        Get.offAllNamed(AppRoutes.myCourses);
      } catch (error) {
        _showMessage(error.toString());
      } finally {
        if (mounted) setState(() => loading = false);
      }
      return;
    }
    try {
      final user = await _requireUser();
      final expectedAmount = (_total * 100).round();
      final pendingOrder = _pendingOrder;
      final order =
          pendingOrder ??
          await _payments.createOrder(
            courseId: widget.product.id,
            userId: user['userId']!,
            token: user['token']!,
          );

      if (order.amount != expectedAmount) {
        if (pendingOrder != null) {
          throw const PaymentException(
            'The server order amount changed. Please try checkout again.',
          );
        }

        setState(() {
          _serverPrice = order.pricePaise! / 100;
          _serverGst = order.gstPaise! / 100;
          _serverTotal = order.amount / 100;
          _pendingOrder = order;
          acceptedTerms = false;
        });
        _showMessage(
          'Price updated from the server. Review the new total, agree to the '
          'terms again, then tap Pay to continue.',
        );
        return;
      }

      setState(() {
        _serverPrice = order.pricePaise! / 100;
        _serverGst = order.gstPaise! / 100;
        _serverTotal = order.amount / 100;
        _pendingOrder = null;
      });
      orderId = order.orderId;
      RazorpayWebService.openCheckout(
        key: order.keyId,
        orderId: order.orderId,
        amount: order.amount,
        name: user['name']!.isEmpty ? 'Mehnat Se Student' : user['name']!,
        email: user['email']!,
        mobile: user['mobile']!,
      );
    } catch (error) {
      _showMessage(error.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  String _value(JSAny? detail, String key) {
    if (detail == null) return '';
    try {
      return (detail as JSObject).getProperty(key.toJS).dartify()?.toString() ??
          '';
    } catch (_) {
      return '';
    }
  }

  Future<void> _handlePaymentSuccess(JSAny? detail) async {
    if (!mounted || loading) return;
    setState(() => loading = true);
    try {
      final paymentId = _value(detail, 'payment_id');
      final callbackOrderId = _value(detail, 'order_id');
      final signature = _value(detail, 'signature');

      if (orderId == null || callbackOrderId != orderId) {
        throw const PaymentException(
          'The payment order could not be matched. Course access was not changed.',
        );
      }

      final user = await _payments.loadSignedInUser();
      await _payments.verifyPayment(
        courseId: widget.product.id,
        userId: user['userId']!,
        token: user['token']!,
        orderId: callbackOrderId,
        paymentId: paymentId,
        signature: signature,
      );

      if (!mounted) return;
      Get.snackbar(
        'Payment verified',
        'Your course enrollment is confirmed.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xffe8f7ee),
        colorText: const Color(0xff14532d),
      );
      Get.offAllNamed(AppRoutes.myCourses);
    } catch (error) {
      _showMessage(
        'Payment was received, but verification is not complete. '
        'Course access remains locked. ${error.toString()}',
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void _handlePaymentFailed(JSAny? detail) {
    final description = _value(detail, 'description');
    _showMessage(
      description.isEmpty
          ? 'Payment failed or was not completed. Please try again.'
          : 'Payment failed: $description',
    );
  }

  void _handlePaymentCancelled() {
    _showMessage('Payment was cancelled. No course enrollment was created.');
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final price = _price;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: const Color(0xff086fe8).withOpacity(.12),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                (dark ? const Color(0xff173454) : Colors.white).withOpacity(
                  .94,
                ),
                (dark ? const Color(0xff102b4b) : const Color(0xffe7f2ff))
                    .withOpacity(.88),
              ],
            ),
            border: Border.all(
              color: dark ? const Color(0x665e91c8) : const Color(0xffc5e3ff),
              width: 1.4,
            ),
            borderRadius: BorderRadius.circular(26),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: dark
                      ? const Color(0xff29496c)
                      : const Color(0xffe0efff),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.lock_rounded,
                      color: Color(0xff086fe8),
                      size: 14,
                    ),
                    SizedBox(width: 6),
                    Text(
                      _demoCheckout
                          ? 'LOCAL DEMO CHECKOUT'
                          : PaymentConfig.razorpayKeyId,
                      style: TextStyle(
                        color: Color(0xff086fe8),
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Payment summary',
                style: TextStyle(
                  color: dark ? Color(0xfff4f7ff) : Color(0xff092b70),
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Review your order before continuing.',
                style: TextStyle(
                  color: dark ? Color(0xffa8bcd8) : Color(0xff496481),
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 20),
              _summaryRow('Course price', '₹${price.toStringAsFixed(2)}'),
              _summaryRow('GST (5%)', '₹${_gst.toStringAsFixed(2)}'),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Divider(color: Color(0xffc5e3ff)),
              ),
              _summaryRow(
                'Total payable',
                '₹${_total.toStringAsFixed(2)}',
                strong: true,
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: (dark ? const Color(0xff102b4b) : Colors.white)
                      .withOpacity(.82),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: dark
                        ? const Color(0x665e91c8)
                        : const Color(0xffd5e8fb),
                  ),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.verified_user_rounded,
                      color: Color(0xff0875ee),
                      size: 19,
                    ),
                    SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        'Demo enrollment is stored on this device only. No Razorpay request or real charge is made.',
                        style: TextStyle(
                          color: Color(0xff496481),
                          fontSize: 11,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: const Color(0xff086fe8),
                value: acceptedTerms,
                onChanged: loading
                    ? null
                    : (value) => setState(() => acceptedTerms = value ?? false),
                title: const Text(
                  'I agree to the Terms & Conditions',
                  style: TextStyle(
                    color: Color(0xff092b70),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: acceptedTerms && !loading ? startPayment : null,
                  icon: loading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.arrow_forward_rounded, size: 18),
                  label: Text(
                    _demoCheckout
                        ? 'Complete demo enrollment'
                        : loading
                        ? 'Preparing secure payment...'
                        : 'Pay ₹${_total.toStringAsFixed(2)}',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff086fe8),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: const Color(0xffb8cce3),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    textStyle: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  _demoCheckout
                      ? 'DEMO MODE · No payment will be collected. This creates a local test enrollment.'
                      : 'UPI / QR • Cards • Net banking • Wallets • Test mode',
                  style: const TextStyle(
                    color: Color(0xff71869d),
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summaryRow(String title, String value, {bool strong = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: strong
                    ? const Color(0xff092b70)
                    : const Color(0xff496481),
                fontSize: strong ? 14 : 12,
                fontWeight: strong ? FontWeight.w900 : FontWeight.w600,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xfff4f7ff)
                  : const Color(0xff092b70),
              fontSize: strong ? 19 : 13,
              fontWeight: strong ? FontWeight.w900 : FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
