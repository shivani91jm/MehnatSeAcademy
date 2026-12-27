import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:mehnatse_product/config/demo_mode.dart';
import 'package:mehnatse_product/models/course/Course.dart';
import 'package:mehnatse_product/network/ApiConfig.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class PaymentSection extends StatefulWidget {
  final Course product;
  const PaymentSection({super.key, required this.product});
  @override
  State<PaymentSection> createState() => _PaymentSectionState();
}

class _PaymentSectionState extends State<PaymentSection> {
  static const _storage = FlutterSecureStorage();
  late final Razorpay _razorpay;
  bool acceptedTerms = false;
  bool loading = false;
  String? orderId;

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
    super.dispose();
  }

  double get _gst => widget.product.price * .05;
  double get _total => widget.product.price + _gst;

  Future<void> _startPayment() async {
    if (!acceptedTerms || loading) return;
    if (DemoMode.enabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Demo checkout only. No payment was initiated and no course purchase was created.')),
      );
      return;
    }
    setState(() => loading = true);
    try {
      final userId = await _storage.read(key: 'user_id');
      if (userId == null || userId.isEmpty) throw Exception('Please login before making a payment.');
      final response = await http.post(
        Uri.parse(ApiConfig.createOrderUrl),
        headers: const {'Content-Type': 'application/json', 'Accept': 'application/json'},
        body: jsonEncode({'user_id': userId, 'course_id': widget.product.id}),
      );
      if (response.statusCode != 200) throw Exception('Unable to create order (${response.statusCode}).');
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data['success'] != true) throw Exception(data['message']?.toString() ?? 'Unable to create payment order.');
      final key = data['key_id']?.toString() ?? '';
      orderId = data['order_id']?.toString();
      final amount = int.tryParse(data['amount']?.toString() ?? '') ?? 0;
      if (key.isEmpty || orderId == null || orderId!.isEmpty || amount <= 0) {
        throw Exception('The payment server returned incomplete order details.');
      }
      _razorpay.open({
        'key': key,
        'amount': amount,
        'name': 'Mehnat Se Academy',
        'description': widget.product.title,
        'order_id': orderId,
        'prefill': {'email': '', 'contact': ''},
        'theme': {'color': '#0875ee'},
      });
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _onPaymentSuccess(PaymentSuccessResponse result) async {
    final userId = await _storage.read(key: 'user_id');
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/course/payment_status.php'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({
        'user_id': userId,
        'course_id': widget.product.id,
        'order_id': orderId,
        'payment_id': result.paymentId,
        'signature': result.signature,
        'status': 'success',
      }),
    );
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(data['success'] == true
          ? 'Payment verified. Your course access will be refreshed.'
          : 'Payment received, but server verification is pending. Please contact support.')),
    );
  }

  void _onPaymentError(PaymentFailureResponse result) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result.message ?? 'Payment was not completed.')),
    );
  }

  void _onExternalWallet(ExternalWalletResponse result) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Selected wallet: ${result.walletName ?? 'External wallet'}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final price = widget.product.price;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Theme.of(context).dividerColor),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(.05), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Secure checkout', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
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
            onChanged: loading ? null : (value) => setState(() => acceptedTerms = value ?? false),
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text('I agree to the Terms & Conditions', style: TextStyle(fontSize: 12)),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: acceptedTerms && !loading ? _startPayment : null,
              icon: loading
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.lock_outline_rounded),
              label: Text(DemoMode.enabled ? 'Preview checkout • No charge' : 'Pay ₹${_total.toStringAsFixed(2)}'),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              DemoMode.enabled ? 'DEMO CHECKOUT • No real payment will be taken' : 'Powered by Razorpay',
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
        Expanded(child: Text(label, style: TextStyle(fontWeight: strong ? FontWeight.w800 : FontWeight.w500))),
        Text('₹${amount.toStringAsFixed(2)}', style: TextStyle(fontSize: strong ? 19 : 14, fontWeight: FontWeight.w900)),
      ],
    ),
  );
}
