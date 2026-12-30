# Razorpay course checkout configuration

The Flutter app has platform-specific checkout adapters:

- Web: Razorpay Checkout.js from `web/index.html`.
- Android/iOS: `razorpay_flutter`.
- Shared API calls and session checks: `PaymentRepository`.

## API configuration

The API root is fixed in `lib/network/ApiConfig.dart` to:

`https://mehnatseapi.wuaze.com/api`

The Flutter app uses the existing PHP API. Course discovery is available at `GET /getlistcourse.php`. The payment paths used by the app are configured in `ApiConfig.dart`.

## Payment security requirements

The PHP backend must independently:
- Load the course price from the database and calculate the payable amount in paise, including the checkout's 5% GST where applicable.
- Return the database price, GST, and total with the created order so checkout can display the server-authoritative amounts.
- Create Razorpay orders using its server-side Key Secret.
- Verify the HMAC-SHA256 signature over `order_id|payment_id` using the server-side Key Secret.
- Confirm the order/payment amount and currency and ensure the payment belongs to the requested course and user.
- Create or update the course enrollment only after successful server-side verification.

Never put the Razorpay Key Secret in Flutter, Dart defines, CI build arguments, or this repository. Only the public Key ID may be compiled into the client.

## Client payment flow

The Flutter app must navigate to My Courses only after the configured payment verification endpoint reports success. A client-side Razorpay callback alone must never unlock a course.

Use Razorpay test credentials for end-to-end testing before enabling live payments. Ensure the PHP backend uses the matching test Key ID and server-only Key Secret during testing.
