import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:mehnatse_product/models/course/Course.dart';
import 'package:mehnatse_product/config/demo_mode.dart';
import 'package:mehnatse_product/network/ApiConfig.dart';
import 'package:mehnatse_product/pages/course/CourseDetailsPage.dart';
import 'package:mehnatse_product/services/RazorpayService.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:web/web.dart' as web;

class PaymentSection extends StatefulWidget {
  final Course product;

  const PaymentSection({super.key, required this.product});

  @override
  State<PaymentSection> createState() => _PaymentSectionState();
}

class _PaymentSectionState extends State<PaymentSection> {
  bool acceptedTerms = false;
  bool loading = false;

  // GLOBAL / CLASS LEVEL
  String? orderId;

  late final JSFunction _successListener;
  late final JSFunction _failedListener;
  @override
  void initState() {
    super.initState();

    // SUCCESS LISTENER
    _successListener = ((web.Event event) {
      final customEvent = event as web.CustomEvent;

      final detail = customEvent.detail;

      print("RAZORPAY SUCCESS EVENT");
      print(detail);

      // Yahan API call karenge
      _handlePaymentSuccess(detail);
    }).toJS;

    web.window.addEventListener('razorpay_success', _successListener);

    // FAILED LISTENER
    _failedListener = ((web.Event event) {
      final customEvent = event as web.CustomEvent;

      final detail = customEvent.detail;

      print("RAZORPAY FAILED EVENT");
      print(detail);

      _handlePaymentFailed(detail);
    }).toJS;

    web.window.addEventListener('razorpay_failed', _failedListener);
  }

  @override
  void dispose() {
    web.window.removeEventListener('razorpay_success', _successListener);

    web.window.removeEventListener('razorpay_failed', _failedListener);

    super.dispose();
  }

  Future<void> _handlePaymentSuccess(JSAny? detail) async {
    if (DemoMode.enabled) return;
    print("PAYMENT SUCCESS");

    print(detail);

    // detail se payment/order/signature nikalna
    final jsDetail = detail as JSObject;

    final paymentId = jsDetail
        .getProperty('payment_id'.toJS)
        .dartify()
        ?.toString();

    final signature = jsDetail
        .getProperty('signature'.toJS)
        .dartify()
        ?.toString();

    print("Payment ID: $paymentId");
    print("Order ID: $orderId");
    print("Signature: $signature");

    const storage = FlutterSecureStorage();
    final userid = await storage.read(key: 'user_id');

    final response = await http.post(
      Uri.parse(ApiConfig.baseUrl + "/course/payment_status.php"),

      headers: {"Content-Type": "application/json"},

      body: jsonEncode({
        "user_id": userid,

        "course_id": widget.product.id,

        "order_id": orderId,

        "payment_id": paymentId,

        "signature": signature,

        "status": "success",
      }),
    );

    print("SERVER RESPONSE");
    print(response.body);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data["success"] == true) {
        print("Payment verified successfully");

        print("Course activated");

        if (!context!.mounted) return;

        Navigator.pushAndRemoveUntil(
          context!,
          MaterialPageRoute(
            builder: (context) => CourseDetailsPage(
              courseId: widget.product.id,
              userId: int.parse(userid!),
            ),
          ),
          (Route<dynamic> route) => false, // Clears the entire stack
        );
      } else {
        print("Payment verification failed");
      }
    }
  }

  Future<void> _handlePaymentFailed(JSAny? detail) async {
    if (DemoMode.enabled) return;
    print("PAYMENT FAILED");

    final jsDetail = detail as JSObject;

    final code = jsDetail.getProperty('code'.toJS).dartify()?.toString();

    final description = jsDetail
        .getProperty('description'.toJS)
        .dartify()
        ?.toString();

    print("Code: $code");
    print("Description: $description");

    const storage = FlutterSecureStorage();
    final userid = await storage.read(key: 'user_id');
    final response = await http.post(
      Uri.parse(ApiConfig.baseUrl + "/course/payment_status.php"),

      headers: {"Content-Type": "application/json"},

      body: jsonEncode({
        "user_id": userid,

        "course_id": widget.product.id,

        "order_id": orderId,

        "payment_id": "",

        "signature": "",

        "status": "failed",

        "error_code": code,

        "error_description": description,
      }),
    );

    print("FAILED SERVER RESPONSE");
    print(response.body);
  }

  @override
  Widget build(BuildContext context) {
    final double price = widget.product.price ?? 0;

    final double gst = price * 0.05;

    final double total = price + gst;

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
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withOpacity(.94),
                  const Color(0xffe7f2ff).withOpacity(.88),
                ],
              ),
              border: Border.all(color: const Color(0xffc5e3ff), width: 1.4),
              borderRadius: BorderRadius.circular(26),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: const Color(0xffe0efff),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.lock_rounded, color: Color(0xff086fe8), size: 14),
                      SizedBox(width: 6),
                      Text('SECURE CHECKOUT', style: TextStyle(
                        color: Color(0xff086fe8), fontSize: 10,
                        fontWeight: FontWeight.w900, letterSpacing: 1,
                      )),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const Text('Payment summary', style: TextStyle(
                  color: Color(0xff092b70), fontSize: 21, fontWeight: FontWeight.w900,
                )),
                const SizedBox(height: 5),
                const Text('Review your order before continuing.',
                  style: TextStyle(color: Color(0xff496481), fontSize: 12)),
                const SizedBox(height: 20),
                _summaryRow('Course price', '₹${price.toStringAsFixed(2)}'),
                _summaryRow('GST (5%)', '₹${gst.toStringAsFixed(2)}'),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Divider(color: Color(0xffc5e3ff)),
                ),
                _summaryRow('Total payable', '₹${total.toStringAsFixed(2)}', strong: true),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(.72),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: const Color(0xffd5e8fb)),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.verified_user_rounded, color: Color(0xff0875ee), size: 19),
                      SizedBox(width: 9),
                      Expanded(child: Text(
                        'Your payment is processed securely. Course access is activated after server-side payment verification.',
                        style: TextStyle(color: Color(0xff496481), fontSize: 11, height: 1.45),
                      )),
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
                  onChanged: loading ? null : (value) => setState(() => acceptedTerms = value ?? false),
                  title: const Text('I agree to the Terms & Conditions',
                    style: TextStyle(color: Color(0xff092b70), fontSize: 12, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: acceptedTerms && !loading ? (DemoMode.enabled ? _showDemoPaymentNotice : startPayment) : null,
                    icon: loading
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.arrow_forward_rounded, size: 18),
                    label: Text(DemoMode.enabled ? 'Preview checkout • No charge' : (loading ? 'Preparing secure payment...' : 'Pay ₹${total.toStringAsFixed(2)}')),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff086fe8),
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: const Color(0xffb8cce3),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      textStyle: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Center(child: Text(DemoMode.enabled ? 'DEMO CHECKOUT • No real payment will be taken' : 'Powered by Razorpay • One-time payment',
                  style: TextStyle(color: Color(0xff71869d), fontSize: 10, fontWeight: FontWeight.w600))),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDemoPaymentNotice() {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Demo checkout only. No payment was initiated and no course purchase was created.')));
  }

  Future<void> startPayment() async {
    if (DemoMode.enabled) {
      _showDemoPaymentNotice();
      return;
    }
    if (!acceptedTerms) {
      return;
    }

    setState(() {
      loading = true;
    });

    try {
      // ==========================================
      // USER + COURSE
      // ==========================================

      const storage = FlutterSecureStorage();
      final userId = await storage.read(key: 'user_id');
      if (userId == null || userId.trim().isEmpty) {
        throw Exception('Please sign in again before making a payment.');
      }
      final int courseId = widget.product.id;

      // ==========================================
      // CREATE ORDER REQUEST
      // ==========================================

      final response = await http.post(
        Uri.parse(ApiConfig.createOrderUrl),

        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },

        body: jsonEncode({"user_id": userId, "course_id": courseId}),
      );

      debugPrint("Create Order Status: ${response.statusCode}");

      debugPrint("Create Order Response: ${response.body}");

      // ==========================================
      // SERVER ERROR
      // ==========================================

      if (response.statusCode != 200) {
        throw Exception("Server error: ${response.statusCode}");
      }

      // ==========================================
      // DECODE RESPONSE
      // ==========================================

      final Map<String, dynamic> data = jsonDecode(response.body);

      // ==========================================
      // CHECK SUCCESS
      // ==========================================

      if (data["success"] != true) {
        throw Exception(data["message"] ?? "Unable to create Razorpay order");
      }

      // ==========================================
      // GET RAZORPAY DATA
      // ==========================================

      final String key = data["key_id"].toString();

      orderId = data["order_id"].toString();

      final int amount = int.tryParse(data["amount"].toString()) ?? 0;

      // ==========================================
      // VALIDATE
      // ==========================================

      if (key.isEmpty) {
        throw Exception("Razorpay key missing");
      }

      if (orderId!.isEmpty) {
        throw Exception("Razorpay order ID missing");
      }

      if (amount <= 0) {
        throw Exception("Invalid Razorpay amount");
      }

      // ==========================================
      // DEBUG
      // ==========================================

      debugPrint("Razorpay Key: $key");

      debugPrint("Razorpay Order ID: $orderId");

      debugPrint("Razorpay Amount: $amount");

      // ==========================================
      // OPEN RAZORPAY
      // ==========================================

      RazorpayWebService.openCheckout(
        key: key,

        orderId: orderId!,

        amount: amount,

        name: "MehnatSe User",

        email: "user@example.com",

        mobile: "9999999999",
      );
    } catch (e) {
      debugPrint("Payment Error: $e");

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  // ==========================================
  // PAYMENT ROW
  // ==========================================

  Widget _summaryRow(String title, String value, {bool strong = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(child: Text(title, style: TextStyle(
            color: strong ? const Color(0xff092b70) : const Color(0xff496481),
            fontSize: strong ? 14 : 12,
            fontWeight: strong ? FontWeight.w900 : FontWeight.w600,
          ))),
          Text(value, style: TextStyle(
            color: const Color(0xff092b70),
            fontSize: strong ? 19 : 13,
            fontWeight: strong ? FontWeight.w900 : FontWeight.w700,
          )),
        ],
      ),
    );
  }
}
