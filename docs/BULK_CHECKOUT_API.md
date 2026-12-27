# Bulk cart checkout API contract

The Flutter app already has a single-course Razorpay API. Bulk checkout intentionally uses separate endpoints; the client must not send several course IDs to the legacy single-course endpoint and assume it is supported.

## Create a bulk order

**POST** `/course/create_bulk_order.php`

Headers:
- `Content-Type: application/json`
- `Authorization: Bearer <session-token>`

Request:
```json
{
  "user_id": "123",
  "course_ids": [11, 12, 13],
  "amount": 157185,
  "coupon_code": "STUDENT10"
}
```

The `amount` is a client-side consistency hint in paise only. The server MUST:
1. Authenticate the user from the bearer token and confirm the submitted user ID.
2. Load every course price from MySQL; reject unavailable, inactive, already-enrolled or duplicate course IDs as appropriate.
3. Calculate GST, discounts and the authoritative total on the server. Never trust the client amount or coupon field.
4. Validate the optional coupon code, calculate any discount, then calculate GST on the discounted subtotal (5% is the current Flutter display assumption; the server is authoritative).
5. Create one Razorpay order using the server-side Razorpay Key Secret.
6. Persist a pending bulk-order record associating the Razorpay order ID, user ID, exact course ID set, amount and currency.
7. Return:
```json
{
  "success": true,
  "key_id": "rzp_test_xxx",
  "order_id": "order_xxx",
  "amount": 157185,
  "discount_amount": 10000,
  "currency": "INR"
}
```

## Verify and enroll all courses atomically

**POST** `/course/bulk_payment_status.php`

Request:
```json
{
  "user_id": "123",
  "course_ids": [11, 12, 13],
  "order_id": "order_xxx",
  "payment_id": "pay_xxx",
  "signature": "<razorpay-signature>",
  "status": "success"
}
```

The server MUST:
1. Re-authenticate the user and load the saved pending order.
2. Verify the Razorpay HMAC-SHA256 signature over `order_id|payment_id` with the secret stored only on the server.
3. Confirm the order belongs to this user, and its exact course ID set, amount and currency match the persisted order and captured payment.
4. Persist all course enrollments in a database transaction, with a unique/idempotent constraint so retries cannot duplicate enrollment.
5. Mark the bulk order paid only after all enrollments are saved. Roll back if any enrollment fails.
6. Return `success: true` and `verified: true` only after successful verification and enrollment.

Example response:
```json
{
  "success": true,
  "verified": true,
  "message": "Payment verified and all courses enrolled"
}
```

Never unlock courses based only on the browser/native Razorpay success callback. Never expose the Razorpay Key Secret in Flutter or Git.

## Current Flutter behavior

- Cart items are persisted locally using SharedPreferences and survive checkout back-navigation/reload.
- The cart uses the existing 5% GST calculation currently shown in the legacy single-course checkout. Confirm the applicable tax rule with the backend before production.
- Coupon text is sent to the bulk-order endpoint. The endpoint must validate it and return `discount_amount` in paise. The client then checks the returned final amount against the server-validated discount and the current 5% GST display calculation.
- The PHP API project is separate from this Flutter repository. These two endpoints must be implemented and deployed before enabling live bulk checkout.
- Debug/profile builds default to demo mode. Release builds default to `DEMO_MODE=false` and `ENABLE_RAZORPAY=true`; explicit dart-defines override either default.
- Bulk checkout will attempt the configured bulk-order endpoint in an enabled release build, but this Flutter repository does not contain the PHP `create_bulk_order.php` or `bulk_payment_status.php` implementations. Bulk payments will return the API error until both endpoints are deployed with server-side order/signature verification. Single-course checkout uses the separate existing single-course endpoint contract.
- No demo payment is ever marked successful.
