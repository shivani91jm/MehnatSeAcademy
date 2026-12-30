import 'package:mehnatse_product/models/course/Course.dart';
import 'package:mehnatse_product/models/course/CourseDetails.dart';
import 'package:mehnatse_product/models/course/MyCourse.dart';
import 'package:mehnatse_product/services/demo_session_store.dart';

class DemoDataService {
  static const sampleVideo = 'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4';
  static const _lectureDurations = [600, 900, 720];

  static final List<Course> courses = [
    Course(id: 1, category: 'Physics', title: 'Complete Physics Course', shortDescription: 'Concepts, numericals and exam preparation.', fullDescription: 'A complete physics learning path with structured lectures and practice.', teacherName: 'Arvind Bhadouria', price: 400, durationDays: 365, image: 'https://images.unsplash.com/photo-1636466497217-26a8cbeaf0aa?w=900', status: 'published'),
    Course(id: 2, category: 'Mathematics', title: 'Mathematics Foundation', shortDescription: 'Build strong mathematical foundations.', fullDescription: 'Step-by-step mathematics lessons and problem solving.', teacherName: 'Mehnat Se Faculty', price: 499, durationDays: 365, image: 'https://images.unsplash.com/photo-1509228468518-180dd4864904?w=900', status: 'published'),
    Course(id: 3, category: 'Chemistry', title: 'Chemistry Complete Course', shortDescription: 'Learn chemistry with clear explanations.', fullDescription: 'Core chemistry concepts with revision lectures.', teacherName: 'Mehnat Se Faculty', price: 450, durationDays: 365, image: 'https://images.unsplash.com/photo-1532094349884-543bc11b234d?w=900', status: 'published'),
  ];

  static Future<CourseDetailsResponse> details(int id) async {
    final matches = courses.where((course) => course.id == id);
    if (matches.isEmpty) {
      throw StateError('Course not found.');
    }
    final c = matches.first;
    final enrolled = (await DemoSessionStore.enrolledIds()).contains(c.id);
    final lectureIds = [c.id! * 100 + 1, c.id! * 100 + 2, c.id! * 100 + 3];
    final progress = await Future.wait(lectureIds.map(DemoSessionStore.lectureProgress));
    return CourseDetailsResponse(success: true, course: CourseDetails(
      id: c.id, title: c.title, description: c.fullDescription,
      thumbnail: c.image, price: c.price, enrolled: enrolled, expired: false,
      sections: [
        CourseSection(id: c.id! * 10, title: 'Getting Started', lectures: [
          Lecture(id: lectureIds[0], title: 'Introduction to ${c.category}', videoUrl: sampleVideo, duration: _lectureDurations[0], completed: progress[0] >= _lectureDurations[0], watchedSeconds: progress[0]),
          Lecture(id: lectureIds[1], title: 'Core Concepts', videoUrl: sampleVideo, duration: _lectureDurations[1], completed: progress[1] >= _lectureDurations[1], watchedSeconds: progress[1]),
        ]),
        CourseSection(id: c.id! * 10 + 1, title: 'Practice and Revision', lectures: [
          Lecture(id: lectureIds[2], title: 'Solved Examples', videoUrl: sampleVideo, duration: _lectureDurations[2], completed: progress[2] >= _lectureDurations[2], watchedSeconds: progress[2]),
        ]),
      ],
    ));
  }

  static Future<MyCourse> myCourses(int userId) async {
    final ids = await DemoSessionStore.enrolledIds();
    final enrolled = <PurchaseCourses>[];
    for (final c in courses.where((course) => ids.contains(course.id))) {
      final lectureIds = [c.id! * 100 + 1, c.id! * 100 + 2, c.id! * 100 + 3];
      final progress = await Future.wait(lectureIds.map(DemoSessionStore.lectureProgress));
      final completed = List.generate(3, (index) => progress[index] >= _lectureDurations[index]).where((value) => value).length;
      final watched = List.generate(3, (index) => progress[index].clamp(0, _lectureDurations[index]).toInt()).fold<int>(0, (sum, seconds) => sum + seconds);
      final totalSeconds = _lectureDurations.fold<int>(0, (sum, seconds) => sum + seconds);
      enrolled.add(PurchaseCourses(
        id: c.id, title: c.title, description: c.fullDescription, image: c.image,
        price: c.price.round(), purchaseStatus: 'demo_paid', paymentStatus: 'demo_paid',
        enrollmentStatus: 'active', isPurchased: true, enrolled: true, expired: false,
        remainingDays: c.durationDays, completionPercentage: ((watched / totalSeconds) * 100).round(),
        teacherName: c.teacherName, completedLectures: completed, totalLectures: 3,
      ));
    }
    return MyCourse(success: true, userId: userId, totalCourses: enrolled.length, courses: enrolled);
  }
}
