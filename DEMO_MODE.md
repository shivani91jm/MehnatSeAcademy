# API mode and optional local demo mode

The app uses the configured PHP API by default for authentication, course catalogue, course details, and My Courses. Local demo data is opt-in only.

## Run with the PHP API (default)

The default API URL is:

```
http://192.168.1.11/mhnatse/api
```

Run the Flutter web app on the same reachable network as the PHP server:

```bash
flutter pub get
flutter run -d chrome --dart-define=DEMO_MODE=false --dart-define=APP_ENV=dev --dart-define=API_BASE_URL=http://192.168.1.11/mhnatse/api
```

Replace the API URL with the reachable address of your PHP server if it changes. The browser must be able to reach that server. A hosted HTTPS website cannot make browser requests to an HTTP API because browsers block mixed content; use a publicly reachable HTTPS API for a hosted HTTPS deployment.

## Optional local demo mode

Demo mode is disabled by default. Enable it only when intentionally testing local sample data:

```bash
flutter run -d chrome --dart-define=DEMO_MODE=true
```

Demo sign-in:
- Email: `demo@mehnatse.com`
- Password: `demo123`

Demo accounts, session state, enrollments, cart state, and lesson playback position are stored locally through SharedPreferences (browser storage on Flutter Web). Use fictional test details only.

## Important boundaries

- Demo records are local to the browser/device and are not written to the production database.
- LiveKit is not faked. Live classes still require a real LiveKit token and reachable LiveKit service.
- Demo checkout is not a real or Razorpay test payment. It only grants local demo access.
- Razorpay remains governed separately by the payment configuration and server-side verification.
