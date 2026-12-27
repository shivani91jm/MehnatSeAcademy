import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mehnatse_product/models/course/Course.dart';

/// Development sample data. Debug builds default to demo mode; release builds
/// default to the real API/payment path. Override explicitly with DEMO_MODE.
class DemoMode {
  DemoMode._();
  static const bool enabled = bool.fromEnvironment(
    'DEMO_MODE',
    defaultValue: !bool.fromEnvironment('dart.vm.product'),
  );
  static const storage = FlutterSecureStorage();

  static const demoUser = {
    'id': '9001',
    'name': 'Aarav Sharma',
    'email': 'student@mehnatse.com',
    'mobile': '9876543210',
    'user_type': 'student',
  };

  static Future<void> signIn({String? name, String? email, String? mobile}) async {
    await storage.write(key: 'auth_token', value: 'demo-session-token');
    await storage.write(key: 'user_id', value: demoUser['id']);
    await storage.write(key: 'user_name', value: name ?? demoUser['name']);
    await storage.write(key: 'user_email', value: email ?? demoUser['email']);
    await storage.write(key: 'user_mobile', value: mobile ?? demoUser['mobile']);
    await storage.write(key: 'user_type', value: demoUser['user_type']);
    await storage.write(key: 'demo_session', value: 'true');
  }

  static List<Course> get courses => [
    Course(id: 101, category: 'Computer Science', title: 'Complete Flutter & Dart Development', shortDescription: 'Build beautiful cross-platform apps from fundamentals to deployment.', fullDescription: 'A guided project-based Flutter course with Dart, state management and deployment.', teacherName: 'Arvind Bhadouria', price: 499, durationDays: 365, image: 'https://images.unsplash.com/photo-1551650975-87deedd944c3?w=900', status: 'active'),
    Course(id: 102, category: 'Physics', title: 'Physics Foundation & Problem Solving', shortDescription: 'Concepts, numericals and exam-focused practice.', fullDescription: 'Structured physics lessons and practice sessions.', teacherName: 'Arvind Bhadouria', price: 399, durationDays: 365, image: 'https://images.unsplash.com/photo-1635070041078-e363dbe005cb?w=900', status: 'active', isLive: true, activeRoom: 'physics-demo-room', liveStatus: 'live'),
    Course(id: 103, category: 'Competitive Exams', title: 'UPSC General Studies', shortDescription: 'Build a strong foundation across core GS subjects.', fullDescription: 'A complete general studies preparation path.', teacherName: 'Mehnat Se Faculty', price: 799, durationDays: 180, image: 'https://images.unsplash.com/photo-1456513080510-7bf3a84b82f8?w=900', status: 'active'),
    Course(id: 104, category: 'Mathematics', title: 'Quantitative Aptitude Masterclass', shortDescription: 'Improve speed, accuracy and confidence.', fullDescription: 'Practice-focused quantitative aptitude masterclass.', teacherName: 'Mehnat Se Faculty', price: 299, durationDays: 120, image: 'https://images.unsplash.com/photo-1509228468518-180dd4864904?w=900', status: 'active'),
  ];
}
