# Vaidya

A Flutter app that helps patients and caregivers keep track of medicines, refills, emergency contacts and health questions in one place.

<p align="center"><img src="docs/images/06-home.png" alt="Home screen" width="240"></p>

## Features

- **Today's medicines** with morning / afternoon / evening slots and a pending / missed state
- **Refill requests** sent to a WhatsApp number you configure at build time
- **Emergency SOS** with 108 / 100 shortcuts, saved contacts and a confirm dialog before every call
- **Patient profile** with diseases, medicines and a shareable patient code
- **AI assistant** (Gemini) written for elderly users, disabled unless you pass a key
- Google and phone-number sign-in through Firebase Auth, with an offline copy of the profile on the device

## Screenshots

Taken from a local run against the Firebase emulators (demo data, not real patients).

| Home | Quick access | Refills | Emergency |
|---|---|---|---|
| <img src="docs/images/06-home.png" width="170"> | <img src="docs/images/06b-home-scrolled.png" width="170"> | <img src="docs/images/09-refills.png" width="170"> | <img src="docs/images/11-emergency.png" width="170"> |

| Sidebar | Patient details | Profile | AI assistant |
|---|---|---|---|
| <img src="docs/images/07-sidebar.png" width="170"> | <img src="docs/images/12-patient-details.png" width="170"> | <img src="docs/images/13-my-profile.png" width="170"> | <img src="docs/images/10-ai-chat.png" width="170"> |

| Onboarding 1 | Onboarding 2 |
|---|---|
| <img src="docs/images/02-onboarding-medicine.png" width="170"> | <img src="docs/images/03-onboarding-ai.png" width="170"> |

## Quick start

```bash
flutter pub get
flutter test
flutter run --dart-define-from-file=config/dart_defines.local.json
```

Copy `config/dart_defines.example.json` to `config/dart_defines.local.json` first. Without a Gemini key the assistant says it is not set up; without a WhatsApp number the refill button explains that refills are not configured.

To try the app without any real Firebase project, see [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md) (emulators plus seed data).

## Configuration

| `--dart-define` | Purpose | Default |
|---|---|---|
| `GEMINI_API_KEY` | Key for the chat assistant. Restrict and rate-limit it, anything inside an app binary can be extracted. | empty (assistant off) |
| `REFILL_WHATSAPP` | WhatsApp number for refill requests, digits with country code | empty (refills off) |
| `EMULATOR_HOST` | Host of the Firebase emulators (`lib/main_demo.dart` only) | `localhost` |
| `DEMO_LOGGED_OUT` | Start the demo on onboarding instead of the seeded patient (`lib/main_demo.dart` only) | `false` |

Firebase itself is configured by `lib/firebase_options.dart` and `android/app/google-services.json` (project `team-sanjeevni`).

## Architecture

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) and [docs/DATA_MODEL.md](docs/DATA_MODEL.md).

```
lib/
  config/       build-time settings (AppConfig)
  models/       ChatMessage
  services/     Gemini client, auth, Firestore + local profile storage, session, patient code
  viewmodels/   GetX controller
  view/         screens and widgets
  main.dart     real entry point
  main_demo.dart  entry point for the emulators
test/           unit and widget tests
tool/seed/      demo data for the emulators
```

## Development

```bash
dart format lib test
flutter analyze
flutter test
```

CI runs the same checks and builds a debug APK. See [CONTRIBUTING.md](CONTRIBUTING.md) and [SECURITY.md](SECURITY.md).

## License

[MIT](LICENSE). See also the [changelog](CHANGELOG.md).
