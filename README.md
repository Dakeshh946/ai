# Ghost Race — Stage 1

A running app for athletes in India. Record a sprint on video, mark splits, and
race against a ghost (personal best or target time).

## Stage 1 scope
- Sign in / sign up (email or phone only — no anonymous auth)
- Profile: name, DOB, event, district, state; age group derived from DOB
- Parental consent: under-18 accounts locked until verified (waiting / verified / rejected / resend)
- Record: camera guide for a 100 m track, manual start/finish
- Mark splits: start / 30 m / 60 m / finish on the video; skippable, never estimated
- Result: total time + splits, marked unofficial for video-timed runs
- Choose ghost: personal best (hidden on first run), target time
- Race replay: runner vs ghost, gap at each split
- Profile: view details, delete account (runs + local videos + profile deleted)
- Firebase Firestore security rules
- Emulator tests for security rules

## Tech
Flutter + Firebase (Auth, Firestore).

## Prerequisites

1. **Flutter SDK** (3.0+) — https://docs.flutter.dev/get-started/install
2. **Android SDK** (or use Chrome/web)
3. **Firebase project** — create one in the Firebase console
4. **Firebase CLI** — `npm install -g firebase-tools`
5. **Firebase Emulator Suite** (for rule tests) — `firebase setup:emulators`

## 1. Set up Firebase

```bash
# In the project root
firebase login
firebase init firestore   # select Firestore
firebase init hosting     # optional, for web
```

Copy `android/app/google-services.json` from your Firebase project settings
(Project settings → Your apps → Android app → google-services.json).

Update `lib/firebase_options.dart` with your real `apiKey`, `appId`,
`projectId`, and `messagingSenderId`.

Update `android/local.properties`:
```
flutter.sdk=/path/to/flutter
sdk.dir=/path/to/android-sdk
```

## 2. Deploy security rules

```bash
firebase deploy --only firestore:rules
```

This deploys `firestore.rules`.

## 3. Run the app

```bash
flutter pub get
flutter run
```

- **Android device/emulator**: `flutter run`
- **Chrome web**: `flutter run -d chrome` (camera may be limited on web)
- **No device**: `flutter run -d web-server` then open the printed URL

## 4. Run the emulator tests

Start the emulators:

```bash
firebase emulators:start --only firestore
```

In another terminal, run the rule tests:

```bash
flutter pub get
flutter test test/rules_test.dart
```

The tests in `test/rules_test.dart` use local `assertSucceeds` / `assertFails`
helpers and cover:

1. Owner can create/read their own `users/{uid}` doc; others cannot.
2. Owner can create/read their own `runs` docs; others cannot.
3. Hard-delete of a run is denied (soft-delete only).
4. Owner can create/read their own `parentalConsentRequests`; others cannot.
5. Unauthenticated access is denied for all resources.

Each test initializes its own Firebase app connected to the Firestore emulator
(port 8080).

## 5. How to test Stage 1 manually

| Step | What to do | Expected |
|------|-----------|----------|
| Sign up | New user, enter DOB under 18 | Account created, consent status = waiting |
| Sign in (under-18) | Sign in with the new account | Redirected to Parental Consent, locked |
| Consent request | Enter parent phone/email, send request | Status = waiting |
| Resend | Tap resend (under limit) | Request re-sent |
| Resend limit | Tap resend 4+ times | "Resend limit reached" |
| Consent verified | Backend sets consentStatus = verified | Account unlocks → Home |
| Sign in (18+) | DOB 18+ | Goes straight to Home |
| Record | Tap record, capture a sprint | Video saved locally |
| Mark splits | Tap start/30m/60m/finish on video | Splits recorded; skipped = null |
| Result | See total time + splits | Marked unofficial |
| Choose ghost | First run: no PB option, target works | Target time available |
| Race replay | Runner vs ghost shown | Gap at each split |
| Profile | Open from Home tab or app bar | Shows details |
| Delete account | Tap delete, confirm | Profile + runs + local videos deleted, signed out |

## Offline behaviour

- Firestore persistence is enabled; runs save locally with `synced = false`.
- Sign in works offline if a session is cached (email/password).
- Runs upload when connectivity returns.
- Consent status is read from the last cached snapshot; unknown/unverified keeps the account locked.

## Notes

- Race videos are copied to the app's local documents directory; Firestore stores
  the local path with the run. Videos are not synced between devices.
- Age group is calculated from date of birth, never asked.
- No qualifying marks, records, or trial dates are invented.
- Automatic timing is deferred to Stage 2 (accuracy testing first).
- Challenges and Coach Dashboard are deferred to Stage 2.
