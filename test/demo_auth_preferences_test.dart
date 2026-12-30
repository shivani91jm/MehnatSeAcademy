import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mehnatse_product/services/demo_session_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('remember me persists only the identifier and preference', () async {
    await DemoSessionStore.saveRememberMe(
      enabled: true,
      identifier: 'student@example.test',
    );
    expect(await DemoSessionStore.rememberMeEnabled(), isTrue);
    expect(await DemoSessionStore.rememberedIdentifier(), 'student@example.test');

    await DemoSessionStore.saveRememberMe(enabled: false, identifier: '');
    expect(await DemoSessionStore.rememberMeEnabled(), isFalse);
    expect(await DemoSessionStore.rememberedIdentifier(), isNull);
  });

  test('local password reset verifies email and mobile before changing password', () async {
    await DemoSessionStore.register(
      name: 'Reset Student',
      email: 'reset@example.test',
      mobile: '9876543210',
      password: 'old-pass',
    );

    expect(
      await DemoSessionStore.resetPassword(
        identifier: 'reset@example.test',
        mobile: '0000000000',
        newPassword: 'new-pass',
      ),
      isFalse,
    );
    expect(
      await DemoSessionStore.resetPassword(
        identifier: 'reset@example.test',
        mobile: '9876543210',
        newPassword: 'new-pass',
      ),
      isTrue,
    );

    await DemoSessionStore.logout();
    expect(
      await DemoSessionStore.login(
        identifier: 'reset@example.test',
        password: 'old-pass',
      ),
      isNull,
    );
    expect(
      (await DemoSessionStore.login(
        identifier: 'reset@example.test',
        password: 'new-pass',
      ))?['email'],
      'reset@example.test',
    );
  });
  
  test('duplicate email registration is rejected case-insensitively', () async {
    final first = await DemoSessionStore.register(
      name: 'First Student',
      email: 'same@example.test',
      mobile: '9876543210',
      password: 'Strong!Pass1',
    );
    expect(first, isNotNull);

    final duplicate = await DemoSessionStore.register(
      name: 'Second Student',
      email: 'SAME@example.test',
      mobile: '9123456780',
      password: 'Strong!Pass2',
    );
    expect(duplicate, isNull);
  });
}
