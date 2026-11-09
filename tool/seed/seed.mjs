// Seeds the local Firebase emulators with demo data. Needs Node 18+, no npm install.
//
//   npx firebase-tools emulators:start --only auth,firestore --project demo-vaidya
//   node tool/seed/seed.mjs
//
// Only talks to localhost. The project id starts with "demo-", so nothing here can
// reach a real Firebase project.
import { createHash } from 'node:crypto';

const PROJECT = process.env.FIREBASE_PROJECT ?? 'demo-vaidya';
const FIRESTORE = process.env.FIRESTORE_URL ?? 'http://127.0.0.1:8080';
const AUTH = process.env.AUTH_URL ?? 'http://127.0.0.1:9099';

if (!PROJECT.startsWith('demo-')) {
  console.error(`Refusing to seed project "${PROJECT}": only demo-* projects are allowed.`);
  process.exit(1);
}

// Same algorithm as lib/services/patient_id.dart
function patientCode(name, dob, bloodGroup) {
  const input = `${name.trim().toLowerCase()}|${dob.trim()}|${bloodGroup.trim().toUpperCase()}`;
  const digest = createHash('sha1').update(input).digest('hex');
  return `SJVK${digest.substring(0, 6).toUpperCase()}`;
}

// Firestore REST value encoding
function encode(value) {
  if (value === null || value === undefined) return { nullValue: null };
  if (typeof value === 'boolean') return { booleanValue: value };
  if (typeof value === 'number') return { integerValue: String(value) };
  if (typeof value === 'string') return { stringValue: value };
  if (Array.isArray(value)) return { arrayValue: { values: value.map(encode) } };
  if (value instanceof Date) return { timestampValue: value.toISOString() };
  return {
    mapValue: {
      fields: Object.fromEntries(Object.entries(value).map(([k, v]) => [k, encode(v)])),
    },
  };
}

const medicine = (name, quantity, { before = false, morning = false, afternoon = false, evening = false }) => ({
  name,
  quantity,
  timing: { beforeMeal: before, afterMeal: !before, morning, afternoon, evening },
});

const patients = [
  {
    personalInfo: {
      name: 'Asha Verma',
      bloodGroup: 'O+',
      phone: '9876543210',
      dateOfBirth: '12/4/1958',
      age: 68,
      gender: 'Female',
      email: 'asha.demo@vaidya.test',
      address: '14 Lotus Lane, Pune, Maharashtra',
      profileImagePath: 'profile_image.png',
    },
    diseases: [
      {
        name: 'Type 2 Diabetes',
        medicines: [
          medicine('Metformin 500mg', '30', { before: true, morning: true, evening: true }),
          medicine('Glimepiride 1mg', '15', { morning: true }),
        ],
      },
      {
        name: 'Hypertension',
        medicines: [medicine('Amlodipine 5mg', '30', { afternoon: true })],
      },
      {
        name: 'Hypothyroidism',
        medicines: [medicine('Thyroxine 50mcg', '30', { before: true, morning: true })],
      },
    ],
    emergencyContacts: [
      { name: 'Rohan Verma (son)', phone: '+91 9876500001' },
      { name: 'Dr. Meera Mehta', phone: '+91 9876500002' },
    ],
  },
  {
    personalInfo: {
      name: 'Ravi Kumar',
      bloodGroup: 'B+',
      phone: '9123456780',
      dateOfBirth: '3/9/1951',
      age: 75,
      gender: 'Male',
      email: 'ravi.demo@vaidya.test',
      address: '7 Park Road, Lucknow, Uttar Pradesh',
      profileImagePath: 'profile_image.png',
    },
    diseases: [
      {
        name: 'Arthritis',
        medicines: [medicine('Diclofenac 50mg', '20', { morning: true, evening: true })],
      },
    ],
    emergencyContacts: [{ name: 'Sunita Kumar (wife)', phone: '+91 9123400001' }],
  },
];

async function putPatient(profile) {
  const code = patientCode(profile.personalInfo.name, profile.personalInfo.dateOfBirth, profile.personalInfo.bloodGroup);
  const doc = { ...profile, lastModified: new Date().toISOString(), savedAt: new Date() };
  const url = `${FIRESTORE}/v1/projects/${PROJECT}/databases/(default)/documents/patients/${code}`;
  const res = await fetch(url, {
    method: 'PATCH',
    headers: { 'Content-Type': 'application/json', Authorization: 'Bearer owner' },
    body: JSON.stringify({ fields: encode(doc).mapValue.fields }),
  });
  if (!res.ok) throw new Error(`Firestore ${res.status}: ${await res.text()}`);
  console.log(`patients/${code}  ${profile.personalInfo.name}`);
  return code;
}

async function createAuthUser(email, password) {
  const res = await fetch(`${AUTH}/identitytoolkit.googleapis.com/v1/accounts:signUp?key=demo`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ email, password, returnSecureToken: true }),
  });
  const body = await res.json();
  if (!res.ok && body?.error?.message !== 'EMAIL_EXISTS') {
    throw new Error(`Auth ${res.status}: ${JSON.stringify(body)}`);
  }
  console.log(`auth user ${email}`);
}

const codes = [];
for (const p of patients) codes.push(await putPatient(p));
await createAuthUser('asha.demo@vaidya.test', 'demo-password');
console.log(`\nDemo patient code: ${codes[0]} (lib/main_demo.dart signs in as this patient)`);
