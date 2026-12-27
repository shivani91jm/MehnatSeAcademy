# Razorpay course checkout configuration

The Flutter app has platform-specific checkout adapters:

- Web: Razorpay Checkout.js from `web/index.html`.
- Android/iOS: `razorpay_flutter`.
- Shared API calls and session checks: `PaymentRepository`.

## Build-time configuration

Demo mode remains the default for development. To enable the real payment path, build with all of the following:

```bash
flutter build web --release \
  --dart-define=DEMO_MODE=false \
  --dart-define=ENABLE_RAZORPAY=true \
  --dart-define=APP_ENV=prod \
  --dart-define=API_BASE_URL=https://YOUR-DOMAIN/api \
  --dart-define=RAZORPAY_KEY_ID=rzp_live_YOUR_PUBLIC_KEY_ID
```

For Android/iOS, use the same defines with `flutter build apk`, `flutter build appbundle`, or `flutter build ipa`.

For Razorpay test mode, use the matching `rzp_test_...` public Key ID and a backend configured with the corresponding Razorpay test secret. Switch both backend credentials and the client public Key ID together. **Never put the Razorpay Key Secret in Flutter, Dart defines, or this repository.**

## Existing PHP API contract used by the Flutter app

The current Flutter code already references these PHP endpoints. Their PHP source is not present in this GitHub repository, so confirm the deployed API implements this contract before accepting real payments.

### Create order

`POST /create_order.php`

Request JSON:

```json
{
  "user_id": "123",
  "course_id": 45,
  "amount": 52400
}
```

The server must load the course price from MySQL, independently calculate the payable amount in paise including the checkout's 5% GST, and reject the request if the supplied expected amount differs. It must never trust the client amount as authoritative. Create the Razorpay order using its server-side Key Secret and return:

```json
{
  "success": true,
  "key_id": "rzp_test_or_live_public_key",
  "order_id": "order_xxxxx",
  "amount": 52400,
  "currency": "INR"
}
```

`amount` is in paise and must equal the displayed course total.

### Verify payment and enroll

`POST /course/payment_status.php`

Request JSON:

```json
{
  "user_id": "123",
  "course_id": 45,
  "order_id": "order_xxxxx",
  "payment_id": "pay_xxxxx",
  "signature": "razorpay_signature",
  "status": "success"
}
```

The endpoint must verify the HMAC-SHA256 signature over `order_id|payment_id` using the Razorpay Key Secret on the server, confirm the order/payment amount and currency, ensure the payment belongs to the requested course and user, and create/update the `course_enrollments` record idempotently. Return `success: true` only after all checks and enrollment persistence have succeeded. A client-side Razorpay callback alone must never unlock a course.

Recommended success response:

```json
{
  "success": true,
  "verified": true,
  "message": "Payment verified and course enrolled"
}
```

The app only navigates to My Courses after the verification endpoint reports success.

## Important deployment note

The repository contains the Flutter clients and API URL references, but does not contain `create_order.php`, `course/payment_status.php`, the database connection, or Razorpay server credentials. The server-side signature verification and enrollment transaction therefore must be audited in the PHP API project before production payments are enabled.
