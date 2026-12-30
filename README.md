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

## Requirements

- Flutter SDK compatible with the constraints in `pubspec.yaml`
- Dart SDK compatible with the Flutter SDK
- Android Studio / Xcode as required by the target platform

## API configuration

The Flutter app uses the existing PHP API on every platform and build mode:

`https://mehnatseapi.wuaze.com/api`

The default API URL is defined in `lib/network/ApiConfig.dart`. Override it at
build time with `--dart-define=API_BASE_URL=<url>`. Local HTTP endpoints require
`--dart-define=APP_ENV=dev`; production API URLs must use HTTPS. Course discovery uses:

`GET https://mehnatseapi.wuaze.com/api/getlistcourse.php`

The app's other PHP API paths are configured in the same file. Use HTTPS and keep API secrets, LiveKit signing secrets, Razorpay secret keys, cloud-storage credentials, and service-account files on the server; never ship them in the Flutter client.

## Production data mode

Course catalog, authentication, course details, purchases, and live-class availability are requested from the configured PHP API. When the API has no records, the app should show an empty state rather than invented records.

The Tests page remains an honest empty state until a real test-list/questions/submission API is provided. Profile details are read-only until the backend exposes an authenticated profile-update endpoint.

## Razorpay payments

The Flutter client must use only a public Razorpay Key ID. The PHP backend must independently calculate prices, create orders using its server-side Key Secret, verify payment signatures, and only grant course access after server-side verification. Never put the Razorpay Key Secret in Flutter, Dart defines, CI build arguments, or this repository.

## Backend and storage

The Flutter client connects to the PHP API at `https://mehnatseapi.wuaze.com/api`. Database credentials and server-only secrets must remain on the backend. Configure storage access through the backend; use short-lived, scoped upload/download URLs where appropriate.

## Security notes

- `.gitignore` excludes database files, exports, backups, local environment files, signing keys, and credentials.
- Never commit `.env` files or production secrets.
- If any credential was previously shared or committed elsewhere, rotate it at its provider; deleting it from the current source does not invalidate it.
- Review backend authorization, payment verification, file access rules, and token expiry before production deployment.
