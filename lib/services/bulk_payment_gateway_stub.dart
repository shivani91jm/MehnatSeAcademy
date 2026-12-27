import 'package:mehnatse_product/repositories/payment/payment_repository.dart';

class BulkPaymentGateway {
  void open({
    required PaymentOrder order,
    required String name,
    required String email,
    required String mobile,
    required void Function(String paymentId, String orderId, String signature) onSuccess,
    required void Function(String message) onFailure,
  }) {
    throw UnsupportedError('Bulk Razorpay checkout is not supported on this platform.');
  }

  void dispose() {}
}
