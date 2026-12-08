# Security policy

## Reporting a vulnerability

Please use GitHub's private reporting: https://github.com/krishrathi08/Vaidya-App/security/advisories/new. Do not open a public issue. Expect a first reply within a week.

## Things to know about this project

- **Gemini key.** Older commits contained a Gemini API key. It was removed from the code, but it stays in git history, so it **must be revoked** and replaced with a restricted, quota-limited key. The app now reads `GEMINI_API_KEY` from `--dart-define`. Keys inside a mobile app can still be extracted; a server-side proxy is the proper fix.
- **Firebase config.** `google-services.json` and `firebase_options.dart` contain client identifiers, which is normal. Restrict the API keys to the app package and make sure Firestore rules are deployed.
- **Patient code.** Documents are stored at `patients/{code}` where the code is derived from name, date of birth and blood group. It is guessable and not tied to a Firebase user. Use rules that check an owner uid; see [firestore.rules.example](firestore.rules.example) and [docs/DATA_MODEL.md](docs/DATA_MODEL.md).
- **Release signing.** Use your own keystore through `android/key.properties`; never commit it.

## Checklist before shipping

- [ ] Old Gemini key revoked, new key restricted
- [ ] Firestore rules deployed and tested
- [ ] Firebase API keys restricted to the app
- [ ] Release signed with a private keystore
