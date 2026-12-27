import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:mehnatse_product/repositories/payment/payment_repository.dart';

class BulkPaymentGateway {
  late final Razorpay _razorpay;
  late void Function(String, String, String) _onSuccess;
  late void Function(String) _onFailure;
  String? _expectedOrderId;

  BulkPaymentGateway() {
    _razorpay = Razorpay()
      ..on(Razorpay.EVENT_PAYMENT_SUCCESS, _success)
      ..on(Razorpay.EVENT_PAYMENT_ERROR, _failure)
      ..on(Razorpay.EVENT_EXTERNAL_WALLET, _wallet);
  }

  void open({
    required PaymentOrder order,
    required String name,
    required String email,
    required String mobile,
    required void Function(String paymentId, String orderId, String signature) onSuccess,
    required void Function(String message) onFailure,
  }) {
    _onSuccess = onSuccess;
    _onFailure = onFailure;
    _expectedOrderId = order.orderId;
    _razorpay.open({
      'key': order.keyId,
      'amount': order.amount,
      'currency': order.currency,
      'name': 'Mehnat Se Academy',
      'description': 'Bulk course enrollment',
      'order_id': order.orderId,
      'prefill': {'name': name, 'email': email, 'contact': mobile},
      'theme': {'color': '#0875ee'},
    });
  }

  void _success(PaymentSuccessResponse result) {
    final orderId = result.orderId ?? '';
    if (orderId != _expectedOrderId) {
      _onFailure('Payment order mismatch. Your cart remains saved.');
      return;
    }
    _onSuccess(result.paymentId ?? '', orderId, result.signature ?? '');
  }

  void _failure(PaymentFailureResponse result) {
    _onFailure(result.message?.trim().isNotEmpty == true
        ? 'Payment was not completed: ${result.message}'
        : 'Payment was cancelled or could not be completed. Your cart remains saved.');
  }

  void _wallet(ExternalWalletResponse result) {
    _onFailure('Selected wallet: ${result.walletName ?? 'External wallet'}. Complete payment in the gateway window.');
  }

  void dispose() => _razorpay.clear();
}
