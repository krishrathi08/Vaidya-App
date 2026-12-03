# Changelog

## 1.0.0

### Security
- Gemini API key removed from source; read from `--dart-define=GEMINI_API_KEY`.
- WhatsApp refill number moved to `--dart-define=REFILL_WHATSAPP`.
- Raw API responses no longer end up in exceptions or logs.
- Added `firestore.rules.example` and `SECURITY.md`.

### Fixed
- Local profile cache never saved because of Firestore timestamps.
- Chat sent the system prompt and every message twice; history is now trimmed and reset per chat.
- Empty Gemini replies and slow requests are handled (30 s timeout).
- Firebase is initialised with `DefaultFirebaseOptions`.
- Android release signing through `key.properties`, Java 17.
- `use_build_context_synchronously` and deprecated `withOpacity` warnings.

### Changed
- One `ChatMessage`, one `ChatBubble`, consistent naming and file names.
- Removed unused assets, dependencies, dead methods and the unreachable My Medicine page.
- Analyzer is clean with stricter lints; code formatted.

### Added
- Unit and widget tests, CI (format, analyze, test, APK), Dependabot.
- Firebase emulator demo (`lib/main_demo.dart`, `tool/seed`), README, docs, templates, LICENSE.
