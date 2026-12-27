/// Build-time switches for Razorpay. Debug builds default to disabled; release
/// builds default to enabled. Explicit dart-defines override either default.
/// Never place the Razorpay secret here; it must remain on the PHP server.
class PaymentConfig {
  PaymentConfig._();

  static const bool enabled = bool.fromEnvironment(
    'ENABLE_RAZORPAY',
    defaultValue: bool.fromEnvironment('dart.vm.product'),
  );

  /// Public Razorpay Key ID. The order API remains the source of truth and
  /// must return the matching key_id for the order it created.
  static const String razorpayKeyId = String.fromEnvironment(
    'RAZORPAY_KEY_ID',
    defaultValue: '',
  );
}
