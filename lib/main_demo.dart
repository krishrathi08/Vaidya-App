// Demo entry point that talks to the local Firebase emulators (project "demo-vaidya").
// It never touches the real Firebase project.
//
//   npx firebase-tools emulators:start --only auth,firestore --project demo-vaidya
//   node tool/seed/seed.mjs
//   flutter run -d chrome -t lib/main_demo.dart
//
// Options (--dart-define): EMULATOR_HOST (default localhost), DEMO_LOGGED_OUT=true to
// start on the onboarding and login screens instead of the seeded patient's home.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sanjeevika/main.dart';
import 'package:sanjeevika/services/patient_id.dart';
import 'package:sanjeevika/services/user_session.dart';
import 'package:sanjeevika/viewmodels/data_controller.dart';

const _emulatorHost =
    String.fromEnvironment('EMULATOR_HOST', defaultValue: 'localhost');
const _loggedOut = bool.fromEnvironment('DEMO_LOGGED_OUT');

const _demoOptions = FirebaseOptions(
  apiKey: 'demo-api-key',
  appId: '1:000000000000:web:demo',
  messagingSenderId: '000000000000',
  projectId: 'demo-vaidya',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: _demoOptions);
  FirebaseFirestore.instance.useFirestoreEmulator(_emulatorHost, 8080);
  FirebaseFirestore.instance.settings =
      const Settings(persistenceEnabled: false);
  await FirebaseAuth.instance.useAuthEmulator(_emulatorHost, 9099);

  Get.put(Datacontroller());

  if (!_loggedOut) {
    // Same details as the first patient in tool/seed/seed.mjs
    final patientId = getPatientID('Asha Verma', '12/4/1958', 'O+');
    await UserSession.saveUserSession(
      patientId: patientId,
      email: 'asha.demo@vaidya.test',
    );
  }

  runApp(const Myapp());
}
