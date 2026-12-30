import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

import 'package:mehnatse_product/config/payment_config.dart';
import 'package:mehnatse_product/controller/my_courses_controller.dart';
import 'package:mehnatse_product/config/demo_mode.dart';
import 'package:mehnatse_product/services/demo_session_store.dart';
import 'package:mehnatse_product/models/course/Course.dart';
import 'package:mehnatse_product/repositories/auth/auth_repository.dart';
import 'package:mehnatse_product/repositories/payment/payment_repository.dart';
import 'package:mehnatse_product/routes/app_routes.dart';

class PaymentSection extends StatefulWidget {
  final Course product;

  const PaymentSection({super.key, required this.product});

  @override
  State<PaymentSection> createState() => _PaymentSectionState();
}

class _PaymentSectionState extends State<PaymentSection> {
  late final Razorpay _razorpay;
  final PaymentRepository _payments = PaymentRepository();

  bool acceptedTerms = false;
  bool loading = false;
  String? orderId;
  PaymentOrder? _pendingOrder;
  double? _serverPrice;
  double? _serverGst;
  double? _serverTotal;

  double get _price => _serverPrice ?? widget.product.price;
  double get _gst => _serverGst ?? _price * .05;
  double get _total => _serverTotal ?? _price + _gst;
  bool get _demoCheckout => DemoMode.enabled || !PaymentConfig.enabled;

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay()
      ..on(Razorpay.EVENT_PAYMENT_SUCCESS, _onPaymentSuccess)
      ..on(Razorpay.EVENT_PAYMENT_ERROR, _onPaymentError)
      ..on(Razorpay.EVENT_EXTERNAL_WALLET, _onExternalWallet);
  }

  @override
  void dispose() {
    _razorpay.clear();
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

  Future<void> _startPayment() async {
    if (!acceptedTerms || loading) return;
    setState(() => loading = true);
    if (DemoMode.enabled) {
      try {
        final auth = AuthRepository();
        if (!await auth.isLoggedIn()) {
          await Get.toNamed(AppRoutes.login, arguments: const {'returnToPrevious': true});
        }
        if (!await auth.isLoggedIn()) throw const PaymentAuthenticationException();
        await DemoSessionStore.enroll([widget.product.id]);
        if (Get.isRegistered<MyCoursesController>()) {
          await Get.find<MyCoursesController>().refreshCourses();
        }
        if (!mounted) return;
        _showMessage('Demo enrollment complete. No money was charged.');
        Get.offAllNamed(AppRoutes.myCourses);
      } catch (error) { _showMessage(error.toString()); }
      finally { if (mounted) setState(() => loading = false); }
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
      _razorpay.open({
        'key': order.keyId,
        'amount': order.amount,
        'currency': order.currency,
        'name': 'Mehnat Se Academy',
        'description': widget.product.title,
        'order_id': order.orderId,
        'prefill': {
          'name': user['name'],
          'email': user['email'],
          'contact': user['mobile'],
        },
        'theme': {'color': '#0875ee'},
      });
    } catch (error) {
      _showMessage(error.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _onPaymentSuccess(PaymentSuccessResponse result) async {
    if (loading) return;
    setState(() => loading = true);
    try {
      final user = await _payments.loadSignedInUser();
      final callbackOrderId = result.orderId ?? orderId ?? '';
      if (orderId == null || callbackOrderId != orderId) {
        throw const PaymentException(
          'The payment order could not be matched. Course access was not changed.',
        );
      }

      await _payments.verifyPayment(
        courseId: widget.product.id,
        userId: user['userId']!,
        token: user['token']!,
        orderId: callbackOrderId,
        paymentId: result.paymentId ?? '',
        signature: result.signature ?? '',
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

  void _onPaymentError(PaymentFailureResponse result) {
    _showMessage(result.message?.trim().isNotEmpty == true
        ? 'Payment was not completed: ${result.message}'
        : 'Payment was cancelled or could not be completed. You have not been charged unless your bank confirms otherwise.');
  }

  void _onExternalWallet(ExternalWalletResponse result) {
    _showMessage(
      'Selected wallet: ${result.walletName ?? 'External wallet'}. Complete payment in the gateway window.',
    );
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final price = _price;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Theme.of(context).dividerColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Secure checkout',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Text(widget.product.title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 20),
          _row('Course price', price),
          _row('GST (5%)', _gst),
          const Divider(height: 28),
          _row('Total payable', _total, strong: true),
          const SizedBox(height: 14),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: acceptedTerms,
            onChanged: loading
                ? null
                : (value) => setState(() => acceptedTerms = value ?? false),
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text(
              'I agree to the Terms & Conditions',
              style: TextStyle(fontSize: 12),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: acceptedTerms && !loading ? _startPayment : null,
              icon: loading
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.lock_outline_rounded),
              label: Text(
                _demoCheckout
                    ? 'Complete demo enrollment'
                    : 'Pay ₹${_total.toStringAsFixed(2)}',
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              _demoCheckout
                  ? 'DEMO MODE · No payment will be collected. This creates a local test enrollment.'
                  : 'UPI / QR • Cards • Net banking • Wallets • Test mode',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, double amount, {bool strong = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontWeight: strong ? FontWeight.w800 : FontWeight.w500,
                ),
              ),
            ),
            Text(
              '₹${amount.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: strong ? 19 : 14,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      );
}
