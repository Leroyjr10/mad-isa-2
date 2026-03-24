# Campus Event

Campus Event is a Flutter app concept for college students to:

- view upcoming campus events
- register for events
- manage reminder preferences before event dates
- sign in with Firebase Auth
- load and update events from Cloud Firestore

## Current state

This workspace includes the Flutter app source in [lib/main.dart](./lib/main.dart) and package metadata in [pubspec.yaml](./pubspec.yaml).

The UI currently includes:

- an events dashboard with seeded campus events
- registration and cancellation actions
- reminder toggles
- a dedicated "My Plan" view for registered events
- Firebase Auth email/password screens
- Firestore-backed event loading, registration, and reminder state

When Firebase is not configured yet, the app automatically falls back to local demo mode so the UI still runs.

## Run later

Run Flutter through the local wrapper:

```bash
./flutterw --version
./flutterw pub get
./flutterw run
```

If you want to call the SDK binary directly instead:

```bash
flutter pub get
flutter run
```

## Firebase setup

The repo is now wired for:

- `firebase_core`
- `firebase_auth`
- `cloud_firestore`

The current [lib/firebase_options.dart](./lib/firebase_options.dart) file contains placeholders so the app can compile before you bind it to a real Firebase project.

To finish the live setup:

```bash
firebase login
dart pub global activate flutterfire_cli
flutterfire configure --project YOUR_PROJECT_ID --platforms=android,ios,macos,web
```

After that:

- enable Email/Password in Firebase Authentication
- create a Cloud Firestore database
- deploy the starter rules in [firestore.rules](./firestore.rules)

```bash
firebase deploy --only firestore
```

## Firestore shape

The app expects these collections:

- `events/{eventId}`
- `users/{uid}/registrations/{eventId}`

If your `events` collection is empty after setup, sign in and use the in-app "Seed sample events" action once.

## Next build steps

- tighten Firestore security rules before production
- add admin event creation/editing flows
- connect reminder toggles to scheduled local notifications
- replace email/password auth with campus SSO if needed
