import 'package:mehnatse_product/models/course/Course.dart';
import 'package:mehnatse_product/models/course/CourseDetails.dart';
import 'package:mehnatse_product/models/course/MyCourse.dart';
import 'package:mehnatse_product/services/demo_session_store.dart';

class DemoDataService {
  static const sampleVideo = 'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4';

  static final List<Course> courses = [
    Course(id: 1, category: 'Physics', title: 'Complete Physics Course', shortDescription: 'Concepts, numericals and exam preparation.', fullDescription: 'A complete physics learning path with structured lectures and practice.', teacherName: 'Arvind Bhadouria', price: 400, durationDays: 365, image: 'https://images.unsplash.com/photo-1636466497217-26a8cbeaf0aa?w=900', status: 'published'),
    Course(id: 2, category: 'Mathematics', title: 'Mathematics Foundation', shortDescription: 'Build strong mathematical foundations.', fullDescription: 'Step-by-step mathematics lessons and problem solving.', teacherName: 'Mehnat Se Faculty', price: 499, durationDays: 365, image: 'https://images.unsplash.com/photo-1509228468518-180dd4864904?w=900', status: 'published'),
    Course(id: 3, category: 'Chemistry', title: 'Chemistry Complete Course', shortDescription: 'Learn chemistry with clear explanations.', fullDescription: 'Core chemistry concepts with revision lectures.', teacherName: 'Mehnat Se Faculty', price: 450, durationDays: 365, image: 'https://images.unsplash.com/photo-1532094349884-543bc11b234d?w=900', status: 'published'),
  ];

  static Future<CourseDetailsResponse> details(int id) async {
    final c = courses.firstWhere((e) => e.id == id, orElse: () => courses.first);
    final enrolled = (await DemoSessionStore.enrolledIds()).contains(c.id);
    return CourseDetailsResponse(success: true, course: CourseDetails(
      id: c.id, title: c.title, description: c.fullDescription,
      thumbnail: c.image, price: c.price, enrolled: enrolled, expired: false,
      sections: [
        CourseSection(id: c.id * 10, title: 'Getting Started', lectures: [
          Lecture(id: c.id * 100 + 1, title: 'Introduction to ${c.category}', videoUrl: sampleVideo, duration: 600, completed: false, watchedSeconds: 0),
          Lecture(id: c.id * 100 + 2, title: 'Core Concepts', videoUrl: sampleVideo, duration: 900, completed: false, watchedSeconds: 0),
        ]),
        CourseSection(id: c.id * 10 + 1, title: 'Practice and Revision', lectures: [
          Lecture(id: c.id * 100 + 3, title: 'Solved Examples', videoUrl: sampleVideo, duration: 720, completed: false, watchedSeconds: 0),
        ]),
      ],
    ));
  }

  static Future<MyCourse> myCourses(int userId) async {
    final ids = await DemoSessionStore.enrolledIds();
    final enrolled = courses.where((c) => ids.contains(c.id)).map((c) => PurchaseCourses(
      id: c.id, title: c.title, description: c.fullDescription, image: c.image,
      price: c.price.round(), purchaseStatus: 'demo_paid', paymentStatus: 'demo_paid',
      enrollmentStatus: 'active', isPurchased: true, enrolled: true, expired: false,
      remainingDays: c.durationDays, completionPercentage: 0,
      teacherName: c.teacherName, completedLectures: 0, totalLectures: 3,
    )).toList();
    return MyCourse(success: true, userId: userId, totalCourses: enrolled.length, courses: enrolled);
  }
}
