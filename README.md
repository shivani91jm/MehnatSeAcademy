# Mehnat Se Academy — Flutter Student Application

A cross-platform Flutter application for a student learning experience. The repository contains the Flutter client, platform scaffolding, UI assets, and a standalone HTML UI concept in `mockuplook/`.

## Current application areas

- Student registration and login
- Course discovery and course details
- Purchased-course area
- Video lessons and course learning views
- Live-class integration using LiveKit client libraries
- Payment flow integration points (Razorpay)
- Responsive Flutter layouts for supported platforms

Some flows depend on backend services that are not included in this repository. The HTML concept may contain demonstration interactions and must not be treated as a production backend or payment implementation.

## Requirements

- Flutter SDK compatible with the constraints in `pubspec.yaml`
- Dart SDK compatible with the Flutter SDK
- Android Studio / Xcode as required by the target platform

## Configuration

The API host is deliberately not hardcoded. Provide it at runtime/build time:

```bash
flutter pub get
flutter run --dart-define=API_BASE_URL=https://your-api-host.example/api
```

For a release build:

```bash
flutter build apk --dart-define=API_BASE_URL=https://your-api-host.example/api
```

Use HTTPS. Do not place API secrets, LiveKit signing secrets, Razorpay secret keys, cloud-storage credentials, or service-account files in the Flutter client. Those secrets belong on the backend and must never be shipped to a client application. The backend should generate LiveKit access tokens and verify payment signatures server-side.

## Production data mode

The shipped Flutter application does not contain demo users, sample courses, fake quiz questions, or simulated profile updates. Catalog, authentication, course details, purchases, and live-class availability must come from the configured PHP API. When the API has no records, the app shows an empty state instead of invented records.

Set `API_BASE_URL` to the absolute HTTPS API root for release builds. The app deliberately has no private-LAN or sample API fallback. The current client expects these API routes:
- `GET /getlistcourse.php`
- `POST /auth/userlogin.php`
- `POST /auth/register.php`
- `POST /course/course_details.php`
- `POST /course/my_courselist.php`
- `POST /livekit/token.php`
- `POST /create_order.php`
- `POST /course/payment_status.php`
- `POST /course/create_bulk_order.php`
- `POST /course/bulk_payment_status.php`

The Tests page remains an honest empty state until a real test-list/questions/submission API is provided. Profile details are read-only until the backend exposes an authenticated profile-update endpoint.

For the current release pipeline, configure the GitHub Actions secrets `API_BASE_URL` and `RAZORPAY_TEST_KEY_ID` (must start with `rzp_test_`). Do not configure a live Razorpay key. The PHP backend must independently use sandbox credentials, calculate prices from MySQL, verify payment signatures, and only grant course access after server verification.

## Backend and storage

The backend source and database are not part of this repository. No SQL dump, database export, database backup, database records, or storage bucket credentials are included. Configure storage access through the backend; use short-lived, scoped upload/download URLs where appropriate. Keep bucket names and non-secret public configuration in environment-specific deployment settings rather than embedding private storage credentials in the app.

## Security notes

- `.gitignore` excludes database files, exports, backups, local environment files, signing keys, and credentials.
- Never commit `.env` files or production secrets.
- If any credential was previously shared or committed elsewhere, rotate it at its provider; deleting it from the current source does not invalidate it.
- Review backend authorization, payment verification, file access rules, and token expiry before production deployment.

## Project ownership and attribution

This repository is prepared under the VaneBridge Systems GitHub organization. Confirm the project's ownership and permission to publish before describing it as a VaneBridge Systems-built client project or displaying client-owned materials publicly.
