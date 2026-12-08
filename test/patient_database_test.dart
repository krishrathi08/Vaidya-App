import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sanjeevika/services/patient_crud.dart';
import 'package:sanjeevika/services/user_session.dart';
import 'package:sanjeevika/viewmodels/data_controller.dart';

import 'helpers/prefs.dart';

const pid = 'SJVKTEST01';

Map<String, dynamic> sampleProfile() => {
      'personalInfo': {'name': 'Asha Verma', 'bloodGroup': 'O+'},
      'emergencyContacts': [
        {'name': 'Rohan', 'phone': '+911111111111'},
      ],
      'diseases': [
        {
          'name': 'Diabetes',
          'medicines': [
            {
              'name': 'Metformin',
              'quantity': '2',
              'timing': {'morning': true, 'evening': true, 'beforeMeal': true},
            },
          ],
        },
        {
          'name': 'Blood pressure',
          'medicines': [
            {
              'name': 'Amlodipine',
              'timing': {'afternoon': true},
            },
          ],
        },
      ],
    };

void main() {
  late FakeFirebaseFirestore firestore;
  late PatientDatabase db;

  setUp(() {
    mockPrefs();
    Get.reset();
    Get.put(Datacontroller()).patientId.value = pid;
    firestore = FakeFirebaseFirestore();
    db = PatientDatabase(firestore: firestore);
  });

  tearDown(Get.reset);

  group('save and get', () {
    test('saves to Firestore and to local storage', () async {
      expect(await db.savePatientProfile(sampleProfile()), isTrue);

      final doc = await firestore.collection('patients').doc(pid).get();
      expect(doc.exists, isTrue);
      expect(doc.data()?['personalInfo']['name'], 'Asha Verma');
      expect(doc.data()?['lastModified'], isNotNull);
      expect((await UserSession.getLocalProfileData())?['diseases'], isNotNull);
    });

    test('refuses to save when there is no patient id', () async {
      Get.find<Datacontroller>().patientId.value = '';
      expect(await db.savePatientProfile(sampleProfile()), isFalse);
      expect((await firestore.collection('patients').get()).docs, isEmpty);
    });

    test('reads from Firestore and caches locally', () async {
      await firestore.collection('patients').doc(pid).set(sampleProfile());

      final profile = await db.getPatientProfile();

      expect(profile?['personalInfo']['bloodGroup'], 'O+');
      expect((await UserSession.getLocalProfileData())?['personalInfo'],
          isNotNull);
    });

    test('falls back to local storage when Firestore has no document',
        () async {
      await UserSession.saveProfileData({
        'personalInfo': {'name': 'Cached'}
      });

      final profile = await db.getPatientProfile();

      expect(profile?['personalInfo']['name'], 'Cached');
    });

    test('falls back to local storage when the patient id is empty', () async {
      await UserSession.saveProfileData({'cached': true});
      Get.find<Datacontroller>().patientId.value = '';

      expect((await db.getPatientProfile())?['cached'], isTrue);
    });
  });

  group('update and delete', () {
    test('update merges into the existing document and local copy', () async {
      await db.savePatientProfile(sampleProfile());

      final ok = await db.updatePatientProfile({
        'personalInfo': {'name': 'Asha V.'},
      });

      expect(ok, isTrue);
      final doc =
          (await firestore.collection('patients').doc(pid).get()).data()!;
      expect(doc['personalInfo']['name'], 'Asha V.');
      expect(doc['personalInfo']['bloodGroup'], 'O+');
      final local = (await UserSession.getLocalProfileData())!;
      expect(local['personalInfo']['name'], 'Asha V.');
      expect(local['personalInfo']['bloodGroup'], 'O+');
    });

    test('delete removes the document and clears the session', () async {
      await UserSession.saveUserSession(patientId: pid, email: 'a@b.com');
      await db.savePatientProfile(sampleProfile());

      expect(await db.deletePatientProfile(), isTrue);

      expect((await firestore.collection('patients').doc(pid).get()).exists,
          isFalse);
      expect(await UserSession.hasValidSession(), isFalse);
    });
  });

  group('derived data', () {
    setUp(() async => db.savePatientProfile(sampleProfile()));

    test('emergency contacts', () async {
      final contacts = await db.getEmergencyContacts();
      expect(contacts, hasLength(1));
      expect(contacts.first['name'], 'Rohan');
    });

    test('all medicines are flattened with their disease', () async {
      final medicines = await db.getAllMedicines();
      expect(medicines.map((m) => m['name']), ['Metformin', 'Amlodipine']);
      expect(medicines.first['disease'], 'Diabetes');
      expect(medicines.last['quantity'], '1'); // default
    });

    test("today's medications has one entry per scheduled slot", () async {
      final today = await db.getTodaysMedications();
      expect(today.map((m) => m['time']),
          unorderedEquals(['Morning', 'Evening', 'Afternoon']));
      final metforminMorning = today.firstWhere((m) => m['time'] == 'Morning');
      expect(metforminMorning['timing'], 'Before Meal');
      expect(metforminMorning['medicine'], contains('Metformin'));
    });

    test('empty profile gives empty lists', () async {
      await firestore.collection('patients').doc(pid).set({'name': 'x'});
      await UserSession.clearUserSession();
      Get.find<Datacontroller>().patientId.value = pid;
      expect(await db.getEmergencyContacts(), isEmpty);
      expect(await db.getAllMedicines(), isEmpty);
    });
  });
}
