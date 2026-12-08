# Data model

Vaidya keeps patient data in one Firestore collection and mirrors it into `shared_preferences` on the device.

## Firestore

### `patients/{patientCode}`

One document per patient. The document id is the **patient code**:

```
patientCode = "SJVK" + first 6 hex chars (uppercase) of SHA-1("<name lower>|<dob>|<BLOOD GROUP UPPER>")
```

Implemented in [`lib/services/patient_id.dart`](../lib/services/patient_id.dart), mirrored in [`tool/seed/seed.mjs`](../tool/seed/seed.mjs).

| Field | Type | Notes |
|---|---|---|
| `personalInfo.name` | string | |
| `personalInfo.dateOfBirth` | string | `d/m/yyyy`, as typed by the date picker |
| `personalInfo.bloodGroup` | string | `O+`, `A-`, ... |
| `personalInfo.phone` | string | 10 digits, no country code |
| `personalInfo.profileImagePath` | string | local path only; images are not uploaded |
| `diseases[]` | array of map | `{ name, medicines[] }` |
| `diseases[].medicines[]` | array of map | `{ name, quantity, timing }` |
| `…timing` | map | booleans: `beforeMeal`, `afterMeal`, `morning`, `afternoon`, `evening` |
| `emergencyContacts[]` | array of map | `{ name, phone }` |
| `lastModified` | string | ISO 8601, set by the app |
| `savedAt` | timestamp | server timestamp, set on save |

Today's medicines, refill lists and the SOS screen are all derived from this one document
(`PatientDatabase.getAllMedicines`, `getTodaysMedications`, `getEmergencyContacts`).

### Known limitations

- The patient code is **derived from public facts** (name, date of birth, blood group) and is
  not tied to the signed-in Firebase user. Two people with identical details collide and share
  a document. See [SECURITY.md](../SECURITY.md).
- The document does not store an owner uid, so Firestore rules cannot restrict access per user
  yet. [`firestore.rules.example`](../firestore.rules.example) shows the rules to adopt together
  with an `ownerUid` field.
- Appointments are currently static UI and are not stored.

## Device storage (`shared_preferences`)

| Key | Content |
|---|---|
| `isLoggedIn`, `patientId`, `userEmail`, `lastSync` | session |
| `profileData` | JSON copy of the patient document (timestamps as ISO strings), used as the offline fallback |
| `missedMedicines` | JSON list of doses whose time window passed |

## Demo data

`tool/seed/seed.mjs` writes two demo patients and one demo Auth user into the Firebase emulators
(project `demo-vaidya`). See [DEVELOPMENT.md](DEVELOPMENT.md).
