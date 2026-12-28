# Razorpay course checkout configuration

The Flutter app has platform-specific checkout adapters:

- Web: Razorpay Checkout.js from `web/index.html`.
- Android/iOS: `razorpay_flutter`.
- Shared API calls and session checks: `PaymentRepository`.

## Build-time configuration

The API root is fixed in `lib/network/ApiConfig.dart` to:

`https://mehnatseapi.wuaze.com/api`

It is not configurable through `API_BASE_URL`, Dart defines, or GitHub Actions secrets. Do not use a LAN/HTTP API URL when building or running this app.

**Release builds use the real API/payment path**:
- Debug/profile builds default to `DEMO_MODE=true` and `ENABLE_RAZORPAY=false`.
- Release builds default to `DEMO_MODE=false` and `ENABLE_RAZORPAY=true`.
- Explicit demo/payment defines may override these defaults in every build mode.

No `kReleaseMode` check blocks checkout. The app still requires a registered, non-demo student session, a valid API response, a matching Razorpay Key ID when configured, and successful server-side payment verification.

### Web release with Razorpay test credentials

Build a release bundle that uses the **test** gateway. The deployed PHP API must also use the matching Razorpay test Key ID and Key Secret:

```bash
flutter build web --release \
  --dart-define=APP_ENV=prod \
  --dart-define=DEMO_MODE=false \
  --dart-define=ENABLE_RAZORPAY=true \
  --dart-define=RAZORPAY_KEY_ID=rzp_test_YOUR_PUBLIC_KEY_ID
```

For a release APK / App Bundle / iOS build, use the same defines with `flutter build apk --release`, `flutter build appbundle --release`, or `flutter build ipa --release`.

For local debug testing against the hosted API, use the same fixed HTTPS API; there is no LAN/HTTP API override:

```bash
flutter run -d chrome \
  --dart-define=DEMO_MODE=false \
  --dart-define=ENABLE_RAZORPAY=true \
  --dart-define=APP_ENV=prod \
  --dart-define=RAZORPAY_KEY_ID=rzp_test_YOUR_PUBLIC_KEY_ID
```

### Switching from test to live

Only switch to `rzp_live_...` after the backend is configured with the matching **live** Key ID and server-only Key Secret and the server verification endpoint has been audited. Never put the Razorpay Key Secret in Flutter, Dart defines, CI build arguments, or this repository. The public Key ID may be compiled into the client; the PHP server's Key Secret must remain private.

`RAZORPAY_KEY_ID` is optional at runtime because the order API returns its own public `key_id`; when a build-time key is supplied, the client requires an exact match with the server response. This prevents accidentally opening a test order with a live client key (or vice versa).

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

The repository contains the Flutter clients and API URL references, but does not contain `create_order.php`, `course/payment_status.php`, the database connection, or Razorpay server credentials. The server-side signature verification and enrollment transaction therefore must be audited in the PHP API project before production payments are enabled. Use the test-key release command above for an end-to-end test before switching the backend to live credentials.
