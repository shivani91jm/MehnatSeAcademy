/// Build-time switches for Razorpay. Never place the Razorpay secret here;
/// the secret must remain on the PHP server.
class PaymentConfig {
  PaymentConfig._();

  static const bool enabled = bool.fromEnvironment(
    'ENABLE_RAZORPAY',
    defaultValue: false,
  );

  /// Public Razorpay Key ID. The order API remains the source of truth and
  /// must return the matching key_id for the order it created.
  static const String razorpayKeyId = String.fromEnvironment(
    'RAZORPAY_KEY_ID',
    defaultValue: '',
  );
}
