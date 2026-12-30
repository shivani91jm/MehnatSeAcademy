import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mehnatse_product/services/demo_session_store.dart';
import 'package:mehnatse_product/services/demo_data_service.dart';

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
  test('lecture progress is isolated between demo student accounts', () async {
    final first = await DemoSessionStore.register(
      name: 'First Student',
      email: 'first@example.test',
      mobile: '9876543210',
      password: 'password1',
    );
    expect(first, isNotNull);
    await DemoSessionStore.saveLectureProgress(101, 240);
    expect(await DemoSessionStore.lectureProgress(101), 240);

    await DemoSessionStore.logout();
    final second = await DemoSessionStore.register(
      name: 'Second Student',
      email: 'second@example.test',
      mobile: '9876543211',
      password: 'password2',
    );
    expect(second, isNotNull);
    expect(await DemoSessionStore.lectureProgress(101), 0);

    await DemoSessionStore.logout();
    await DemoSessionStore.login(
      identifier: 'first@example.test',
      password: 'password1',
    );
    expect(await DemoSessionStore.lectureProgress(101), 240);
  });

  test('unknown demo course id is rejected instead of showing another course', () async {
    await expectLater(DemoDataService.details(999999), throwsStateError);
  });

  test('demo course details and My Courses reflect saved lesson progress', () async {
    await DemoSessionStore.register(
      name: 'Progress Student',
      email: 'progress@example.test',
      mobile: '9876543212',
      password: 'password3',
    );
    await DemoSessionStore.enroll([1]);
    await DemoSessionStore.saveLectureProgress(101, 600);

    final details = await DemoDataService.details(1);
    expect(details.course.sections.first.lectures.first.completed, isTrue);

    final myCourses = await DemoDataService.myCourses(900001);
    expect(myCourses.courses, hasLength(1));
    expect(myCourses.courses!.first.completedLectures, 1);
    expect(myCourses.courses!.first.completionPercentage, greaterThan(0));
  });

}
