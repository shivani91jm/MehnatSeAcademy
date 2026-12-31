
/// App-wide local demo mode.
///
/// Real API mode is the default in both debug and release builds.
/// Enable local demo data explicitly with --dart-define=DEMO_MODE=true.
class DemoMode {
  DemoMode._();

  static const bool enabled = bool.fromEnvironment(
    'DEMO_MODE',
    defaultValue: false,
  );
}


