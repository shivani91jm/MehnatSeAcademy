import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mehnatse_product/config/payment_config.dart';
import 'package:mehnatse_product/repositories/payment/payment_repository.dart';

PaymentRepository _repositoryWithAmount(
  dynamic amount, {
  void Function(http.Request)? onRequest,
}) {
  return PaymentRepository(
    client: MockClient((request) async {
      onRequest?.call(request);
      return http.Response(
        jsonEncode({
          'success': true,
          'key_id': PaymentConfig.razorpayKeyId,
          'order_id': 'order_test_123',
          'amount': amount,
          'currency': 'INR',
          'price': 10.0,
          'gst': 0.5,
          'total': 10.5,
        }),
        200,
      );
    }),
  );
}

void main() {
  group('PaymentRepository.createOrder', () {
    test('accepts a whole-number amount encoded as a JSON decimal', () async {
      final repository = _repositoryWithAmount(1050.0);
      addTearDown(repository.close);

      final order = await repository.createOrder(
        courseId: 4,
        userId: '12',
        token: 'test-token',
      );

      expect(order.amount, 1050);
      expect(order.currency, 'INR');
      expect(order.pricePaise, 1000);
      expect(order.gstPaise, 50);
    });

    test('returns the server-generated amount and price breakdown', () async {
      http.Request? sentRequest;
      final repository = _repositoryWithAmount(
        1050,
        onRequest: (request) => sentRequest = request,
      );
      addTearDown(repository.close);

      final order = await repository.createOrder(
        courseId: 4,
        userId: '12',
        token: 'test-token',
      );

      expect(order.amount, 1050);
      expect(order.pricePaise! + order.gstPaise!, order.amount);
      expect(jsonDecode(sentRequest!.body), {'user_id': 12, 'course_id': 4});
    });

    test('rejects fractional paise from the server', () async {
      final repository = _repositoryWithAmount(1050.5);
      addTearDown(repository.close);

      await expectLater(
        repository.createOrder(courseId: 4, userId: '12', token: 'test-token'),
        throwsA(
          isA<PaymentException>().having(
            (error) => error.message,
            'message',
            contains('Invalid payment order details'),
          ),
        ),
      );
    });
  });
}
