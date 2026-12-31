import 'package:flutter_test/flutter_test.dart';
import 'package:mehnatse_product/network/ApiConfig.dart';
import 'package:mehnatse_product/models/course/Course.dart';
import 'package:mehnatse_product/models/course/MyCourse.dart';
import 'package:mehnatse_product/models/course/CourseMaster.dart';

void main() {
  group('API configuration', () {
    test('uses the fixed PHP API root', () {
      expect(ApiConfig.baseUrl, isNotEmpty);
      expect(Uri.parse(ApiConfig.baseUrl).hasScheme, isTrue);
      expect(Uri.parse(ApiConfig.baseUrl).hasAuthority, isTrue);
    });

    test('resolves relative resources against the PHP API root', () {
      expect(
        ApiConfig.resolveResourceUrl('/uploads/course.png'),
        '${ApiConfig.baseUrl}/uploads/course.png',
      );
    });

    test('preserves absolute HTTP resource URLs for local development', () {
      expect(
        ApiConfig.resolveResourceUrl(
          'http://mehnatseapi.wuaze.com/api/uploads/course.png',
        ),
        'http://mehnatseapi.wuaze.com/api/uploads/course.png',
      );
    });

    test('preserves already-secure resource URLs', () {
      expect(
        ApiConfig.resolveResourceUrl('https://cdn.example.test/course.png'),
        'https://cdn.example.test/course.png',
      );
    });
  });

  group('Course API model', () {
    test('parses real catalog fields without adding fallback values', () {
      final course = Course.fromJson({
        'course_id': 42,
        'course_title': 'Physics',
        'course_category': 'Science',
        'teacher_name': 'Faculty',
        'course_price': '499.00',
        'duration_days': '365',
        'course_image': 'https://cdn.example.test/physics.jpg',
        'status': 'active',
        'is_live': 0,
      });

      expect(course.id, 42);
      expect(course.title, 'Physics');
      expect(course.teacherName, 'Faculty');
      expect(course.price, 499);
      expect(course.image, 'https://cdn.example.test/physics.jpg');
      expect(course.isLive, isFalse);
    });

    test('reads the Admin short description for catalogue cards', () {
      final course = Course.fromJson({
        'id': 43,
        'title': 'Chemistry',
        'short_description': 'Clear lessons, examples and exam practice.',
        'full_description': '<p>Full formatted course description.</p>',
      });

      expect(
        course.shortDescription,
        'Clear lessons, examples and exam practice.',
      );
      expect(
        course.fullDescription,
        '<p>Full formatted course description.</p>',
      );
    });

    test('does not reuse the full description as a missing short description', () {
      final course = Course.fromJson({
        'id': 44,
        'title': 'Biology',
        'description': '<p><strong>Full Admin description</strong></p>',
      });

      expect(course.shortDescription, isEmpty);
      expect(course.fullDescription, '<p><strong>Full Admin description</strong></p>');
    });
  });

  group('Unified course master model', () {
    test('parses catalogue short and full descriptions', () {
      final course = CourseMaster.fromCatalogJson({
        'id': '28',
        'title': 'Android App',
        'category': 'App Development Course',
        'short_description': 'Android is open source',
        'full_description': '<p><strong>Android is open source</strong></p>',
        'price': '494',
        'duration_days': '365',
        'image': 'course.png',
      });

      expect(course.id, 28);
      expect(course.shortDescription, 'Android is open source');
      expect(course.description, '<p><strong>Android is open source</strong></p>');
      expect(course.price, 494);
      expect(course.durationDays, 365);
    });

    test('parses purchased course enrollment fields and nested lectures', () {
      final courses = CourseMaster.myCoursesFromResponse({
        'success': true,
        'user_id': 6,
        'total_courses': 1,
        'courses': [
          {
            'id': 28,
            'title': 'Android App',
            'description': '<p><strong>Android is open source</strong></p>',
            'purchase_status': 'paid',
            'enrolled': true,
            'expired': false,
            'remaining_days': 364,
            'sections': [
              {
                'id': 7,
                'title': 'Android Introduction',
                'lectures': [
                  {
                    'id': 18,
                    'title': 'Android Introduction',
                    'description': 'Introduction to Android.',
                    'video_url': 'https://cdn.example.test/lesson.mp4',
                    'completed': false,
                    'watched_seconds': 0,
                  }
                ],
              }
            ],
          }
        ],
      });

      expect(courses, hasLength(1));
      expect(courses.first.description, contains('Android is open source'));
      expect(courses.first.purchaseStatus, 'paid');
      expect(courses.first.enrolled, isTrue);
      expect(courses.first.sections.single.lectures.single.description,
          'Introduction to Android.');
    });

    test('parses course_details.php nested course response', () {
      final course = CourseMaster.fromDetailsResponse({
        'success': true,
        'course': {
          'id': 28,
          'title': 'Android App',
          'description': '<p><strong>Android is open source</strong></p>',
          'thumbnail': 'course.png',
          'price': 494,
          'enrolled': true,
          'sections': [
            {
              'id': 7,
              'title': 'Android Introduction',
              'lectures': [
                {
                  'id': 18,
                  'lecture_type': '',
                  'video_url': 'https://cdn.example.test/lesson.mp4',
                  'lecture_recording_status': 'pending',
                  'duration_seconds': 0,
                }
              ],
            }
          ],
        },
      });

      expect(course.id, 28);
      expect(course.description, contains('Android is open source'));
      expect(course.image, 'course.png');
      expect(course.sections.single.lectures.single.videoUrl,
          'https://cdn.example.test/lesson.mp4');
    });
  });

  group('Verified purchased course filtering', () {
    PurchaseCourses parse(Map<String, dynamic> data) =>
        PurchaseCourses.fromJson({'id': 1, ...data});

    test('accepts explicit paid and active enrollment statuses', () {
      expect(parse({'payment_status': 'paid'}).isVerifiedPurchase, isTrue);
      expect(parse({'enrollment_status': 'active'}).isVerifiedPurchase, isTrue);
      expect(parse({'is_purchased': true}).isVerifiedPurchase, isTrue);
    });

    test('rejects pending, failed, unpaid and in-cart records', () {
      for (final status in ['pending', 'failed', 'unpaid', 'in_cart', 'refunded']) {
        expect(
          parse({'payment_status': status}).isVerifiedPurchase,
          isFalse,
          reason: 'payment_status=$status must not unlock a course',
        );
      }
    });

    test('explicit false purchase flag overrides active-looking status', () {
      expect(
        parse({'is_purchased': false, 'payment_status': 'paid'}).isVerifiedPurchase,
        isFalse,
      );
    });
  });
}
