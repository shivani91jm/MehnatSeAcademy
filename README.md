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

## API configuration

The Flutter app uses one fixed API root on every platform and build mode:

`https://mehnatseapi.runasp.net/api`

The API URL is defined in `lib/network/ApiConfig.dart` and cannot be overridden with a Dart define or GitHub Actions secret. Do not add a LAN address, HTTP URL, or API URL secret to the build configuration. This prevents an HTTPS website from attempting insecure HTTP API requests.

Use HTTPS. Do not place API secrets, LiveKit signing secrets, Razorpay secret keys, cloud-storage credentials, or service-account files in the Flutter client. Those secrets belong on the backend and must never be shipped to a client application. The backend should generate LiveKit access tokens and verify payment signatures server-side.

## Production data mode

The shipped Flutter application does not contain demo users, sample courses, fake quiz questions, or simulated profile updates. Catalog, authentication, course details, purchases, and live-class availability must come from the fixed .NET 10 API. When the API has no records, the app shows an empty state instead of invented records.

The .NET 10 API currently exposes these compatible routes:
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

## Razorpay test payments

The GitHub Actions deployment uses only the `RAZORPAY_TEST_KEY_ID` secret, which must start with `rzp_test_`. There is no `API_BASE_URL` secret. Do not configure a live Razorpay key. The PHP backend must independently use sandbox credentials, calculate prices from MySQL, verify payment signatures, and only grant course access after server verification.

## Backend and storage

The .NET 10 backend is maintained separately in `shivani91jm/MehnatSeDotNetAPI`. The Flutter client uses the hosted HTTPS API; database credentials and server-only secrets must remain on the backend. No SQL dump, database export, database backup, database records, or storage bucket credentials are included. Configure storage access through the backend; use short-lived, scoped upload/download URLs where appropriate. Keep bucket names and non-secret public configuration in environment-specific deployment settings rather than embedding private storage credentials in the app.

## Security notes

- `.gitignore` excludes database files, exports, backups, local environment files, signing keys, and credentials.
- Never commit `.env` files or production secrets.
- If any credential was previously shared or committed elsewhere, rotate it at its provider; deleting it from the current source does not invalidate it.
- Review backend authorization, payment verification, file access rules, and token expiry before production deployment.

## Project ownership and attribution

This repository is prepared under the VaneBridge Systems GitHub organization. Confirm the project's ownership and permission to publish before describing it as a VaneBridge Systems-built client project or displaying client-owned materials publicly.
