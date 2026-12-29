/// App-wide local demo mode.
/// Enabled by default in debug builds and disabled in release builds.
/// Override with --dart-define=DEMO_MODE=true|false.
class DemoMode {
  DemoMode._();

  static const bool enabled = bool.fromEnvironment(
    'DEMO_MODE',
    defaultValue: !bool.fromEnvironment('dart.vm.product'),
  );
}
