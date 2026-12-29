# Local demo mode

The app runs in local demo mode by default for Flutter debug builds. No PHP API is called for authentication, course catalogue, course details, or My Courses while demo mode is enabled.

## Run in demo mode

```bash
flutter pub get
flutter run -d chrome --dart-define=DEMO_MODE=true
```

Demo sign-in:
- Email: `demo@mehnatse.com`
- Password: `demo123`

You can also register a separate local demo account from the Register screen. Demo accounts, session state, enrollments, cart state, and lesson playback position are stored locally through SharedPreferences (browser storage on Flutter Web). Use fictional test details only.

## Test flow

1. Sign in with the demo credentials or register a local test account.
2. Open Courses and select one of the sample courses.
3. Open a lecture. Demo lessons use a sample MP4; playback position is saved locally.
4. Add courses to the cart and proceed to checkout, or open a course checkout directly.
5. Accept the terms and choose Complete demo enrollment. This only records a local demo enrollment; no payment gateway is opened and no money is charged.
6. Open My Courses to see enrolled demo courses.
7. Sign out and sign back in to verify the saved local account and enrollments.

## API mode

```bash
flutter run -d chrome --dart-define=DEMO_MODE=false
```

With demo mode disabled, the existing API-backed authentication and course repository paths are used. Razorpay remains governed separately by the existing payment configuration and server-side verification.

## Important boundaries

- Demo records are local to the browser/device and are not written to the production database.
- Demo credentials are for fictional testing only; do not enter real passwords or personal information.
- LiveKit is not faked. Live classes still require a real LiveKit token and reachable LiveKit service.
- Demo checkout is not a real or Razorpay test payment. It only grants local demo access.
