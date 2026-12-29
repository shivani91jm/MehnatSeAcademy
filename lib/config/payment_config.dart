/// Razorpay configuration for local development.
///
/// Debug/local runs enable the Razorpay test checkout by default. Release
/// builds remain disabled unless explicitly configured, and live keys are
/// rejected in every environment.
class PaymentConfig {
  PaymentConfig._();

  static const bool enabled = bool.fromEnvironment(
    'ENABLE_RAZORPAY',
    defaultValue: !bool.fromEnvironment('dart.vm.product'),
  );

  static const String razorpayKeyId = String.fromEnvironment(
    'RAZORPAY_KEY_ID',
    defaultValue: 'rzp_test_TZbEQ9ojyZ6So8',
  );

  static const bool testMode = true;

  static bool isTestKey(String key) => key.trim().startsWith('rzp_test_');

  static bool get hasValidConfiguredTestKey =>
      razorpayKeyId.isNotEmpty && isTestKey(razorpayKeyId);
}
