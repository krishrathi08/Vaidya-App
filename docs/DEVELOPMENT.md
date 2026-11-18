# Development

## Setup

1. Install Flutter (stable) and, for Android builds, JDK 17.
2. On Windows enable Developer Mode (needed for plugin symlinks).
3. `flutter pub get`

## Running against the emulators (no real Firebase needed)

```bash
npx firebase-tools emulators:start --only auth,firestore --project demo-vaidya
node tool/seed/seed.mjs
flutter run -d chrome -t lib/main_demo.dart
```

`lib/main_demo.dart` signs in as the first seeded patient. Add `--dart-define=DEMO_LOGGED_OUT=true` to start on onboarding. The seed script refuses any project id that does not start with `demo-`.

## Checks

```bash
dart format --set-exit-if-changed lib test
flutter analyze
flutter test --coverage
```

## Release build

Create `android/key.properties` (never commit it) with `keyAlias`, `keyPassword`, `storeFile`, `storePassword`; without it release builds are signed with the debug key.
```bash
flutter build apk --release --dart-define-from-file=config/dart_defines.local.json
```
