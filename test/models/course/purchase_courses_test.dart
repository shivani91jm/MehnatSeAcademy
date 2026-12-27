import 'package:flutter_test/flutter_test.dart';
import 'package:mehnatse_product/models/course/MyCourse.dart';

void main() {
  group('PurchaseCourses.isVerifiedPurchase', () {
    test('accepts an explicit purchased flag', () {
      final course = PurchaseCourses.fromJson({'id': 1, 'is_purchased': true});
      expect(course.isVerifiedPurchase, isTrue);
    });

    test('accepts paid payment status', () {
      final course = PurchaseCourses.fromJson({
        'id': 2,
        'payment_status': 'paid',
      });
      expect(course.isVerifiedPurchase, isTrue);
    });

    test('accepts completed payment status', () {
      final course = PurchaseCourses.fromJson({
        'id': 3,
        'payment_status': 'completed',
      });
      expect(course.isVerifiedPurchase, isTrue);
    });

    test('accepts active enrollment status', () {
      final course = PurchaseCourses.fromJson({
        'id': 4,
        'enrollment_status': 'active',
      });
      expect(course.isVerifiedPurchase, isTrue);
    });

    test('accepts the explicit enrolled flag from purchases endpoint', () {
      final course = PurchaseCourses.fromJson({'id': 5, 'enrolled': true});
      expect(course.isVerifiedPurchase, isTrue);
    });

    for (final status in ['pending', 'failed', 'unpaid', 'in_cart', 'refunded', 'not_purchased', 'not_enrolled', 'inactive']) {
      test('rejects $status purchase status', () {
        final course = PurchaseCourses.fromJson({
          'id': 6,
          'purchase_status': status,
        });
        expect(course.isVerifiedPurchase, isFalse);
      });
    }

    test('explicit false purchased flag overrides a paid status', () {
      final course = PurchaseCourses.fromJson({
        'id': 7,
        'is_purchased': false,
        'payment_status': 'paid',
      });
      expect(course.isVerifiedPurchase, isFalse);
    });

    test('does not treat generic catalog status as purchase proof', () {
      final course = PurchaseCourses.fromJson({
        'id': 8,
        'status': 'active',
      });
      expect(course.isVerifiedPurchase, isFalse);
    });
  });
}
