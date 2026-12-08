# Architecture

Vaidya is a single Flutter app. State is held in one GetX controller, data lives in Firestore with a copy in `shared_preferences`.

```mermaid
flowchart LR
  UI[Screens and widgets] --> C[Datacontroller GetX]
  UI --> S[Services]
  S --> FA[Firebase Auth]
  S --> FS[Cloud Firestore patients/code]
  S --> SP[shared_preferences cache]
  S --> G[Gemini API]
  UI --> UL[url_launcher: tel and WhatsApp]
```

## Start-up flow

```mermaid
flowchart TD
  M[main] --> Sp[SplashScreen 3s]
  Sp -->|session found| H[HomePage]
  Sp -->|no session| O[Onboarding 1-3]
  O --> L[LoginPage Google or phone OTP]
  L --> G[GetStartedScreen]
  G --> F[InformationForm]
  F --> H
```

## Layers

| Layer | Files | Notes |
|---|---|---|
| Config | `lib/config/app_config.dart` | `--dart-define` values |
| Services | `lib/services/*` | `PatientDatabase` (Firestore + local fallback), `UserSession`, `PhoneAuthService`, `SanjeevikaAIService`, `MedicineStatusService` |
| State | `lib/viewmodels/data_controller.dart` | patient fields as `Rx` values |
| UI | `lib/view/screens/*`, `lib/view/widgets/*` | home, medicine refill, appointments, emergency, chat, profile, onboarding |

## Testing seams

`PatientDatabase` takes an optional Firestore instance, the AI service has `clientOverride` / `apiKeyOverride`, and `MedicineStatusService.getMedicineStatus` takes the current time. Firebase is looked up lazily so widgets can be pumped in tests.
