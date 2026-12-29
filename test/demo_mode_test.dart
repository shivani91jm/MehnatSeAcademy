import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mehnatse_product/services/demo_session_store.dart';
import 'package:mehnatse_product/services/demo_data_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('registration creates a persistent local demo session', () async {
    final user = await DemoSessionStore.register(
      name: 'Test Student',
      email: 'student@example.test',
      mobile: '9876543210',
      password: 'demo-pass',
    );

    expect(user, isNotNull);
    expect(user!['name'], 'Test Student');
    expect((await DemoSessionStore.session())?['email'], 'student@example.test');

    await DemoSessionStore.logout();
    expect(await DemoSessionStore.session(), isNull);

    final loggedIn = await DemoSessionStore.login(
      identifier: 'student@example.test',
      password: 'demo-pass',
    );
    expect(loggedIn?['id'], user['id']);
  });

  test('demo enrollment appears only for the signed-in local account', () async {
    await DemoSessionStore.register(
      name: 'Student One',
      email: 'one@example.test',
      mobile: '9876543210',
      password: 'one-pass',
    );
    await DemoSessionStore.enroll([1]);

    final firstUser = await DemoSessionStore.session();
    final firstCourses = await DemoDataService.myCourses(
      int.parse(firstUser!['id'].toString()),
    );
    expect(firstCourses.totalCourses, 1);
    expect(firstCourses.courses?.single.id, 1);

    await DemoSessionStore.logout();
    await DemoSessionStore.register(
      name: 'Student Two',
      email: 'two@example.test',
      mobile: '9876543211',
      password: 'two-pass',
    );
    final secondUser = await DemoSessionStore.session();
    final secondCourses = await DemoDataService.myCourses(
      int.parse(secondUser!['id'].toString()),
    );
    expect(secondCourses.totalCourses, 0);
  });

  test('sample course details contain playable demo lessons', () async {
    final details = await DemoDataService.details(1);
    expect(details.success, isTrue);
    expect(details.course.sections, isNotEmpty);
    expect(details.course.sections.first.lectures.first.videoUrl, contains('.mp4'));
  });
}
