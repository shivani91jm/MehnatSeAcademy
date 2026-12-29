/// App-wide local demo mode. API-backed paths remain available when disabled.
class DemoMode {
  DemoMode._();

  static const bool enabled = bool.fromEnvironment(
    'DEMO_MODE',
    defaultValue: true,
  );
}
