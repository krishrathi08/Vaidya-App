import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sanjeevika/services/user_session.dart';
import 'package:sanjeevika/viewmodels/data_controller.dart';

import 'helpers/prefs.dart';

void main() {
  late Datacontroller data;

  setUp(() {
    mockPrefs();
    Get.reset();
    data = Get.put(Datacontroller());
  });

  tearDown(Get.reset);

  test('no session by default', () async {
    expect(await UserSession.hasValidSession(), isFalse);
    expect(await UserSession.getPatientId(), isNull);
    expect(await UserSession.getUserEmail(), isNull);
    expect(await UserSession.getLocalProfileData(), isNull);
  });

  test('saveUserSession stores the session and updates the controller',
      () async {
    await UserSession.saveUserSession(
        patientId: 'SJVK123456', email: 'a@b.com');

    expect(await UserSession.hasValidSession(), isTrue);
    expect(await UserSession.getPatientId(), 'SJVK123456');
    expect(await UserSession.getUserEmail(), 'a@b.com');
    expect(data.patientId.value, 'SJVK123456');
    expect(data.patientEmail.value, 'a@b.com');
    final info = await UserSession.getCurrentSessionInfo();
    expect(info['lastSync'], isNotNull);
  });

  test('profile data survives a save / load round trip', () async {
    await UserSession.saveUserSession(
      patientId: 'SJVK123456',
      email: 'a@b.com',
      profileData: {
        'name': 'Asha',
        'allergies': ['penicillin'],
      },
    );

    final profile = await UserSession.getLocalProfileData();
    expect(profile?['name'], 'Asha');
    expect(profile?['allergies'], ['penicillin']);
  });

  test('saveProfileData works without a session', () async {
    await UserSession.saveProfileData({'bloodGroup': 'O+'});
    expect((await UserSession.getLocalProfileData())?['bloodGroup'], 'O+');
  });

  test('clearUserSession removes everything and resets the patient id',
      () async {
    await UserSession.saveUserSession(
      patientId: 'SJVK123456',
      email: 'a@b.com',
      profileData: {'name': 'Asha'},
    );

    await UserSession.clearUserSession();

    expect(await UserSession.hasValidSession(), isFalse);
    expect(await UserSession.getLocalProfileData(), isNull);
    expect(data.patientId.value, '');
  });

  test('a logged-in flag with an empty patient id is not a valid session',
      () async {
    mockPrefs({'isLoggedIn': true, 'patientId': ''});
    expect(await UserSession.hasValidSession(), isFalse);
  });

  test('updateSessionEmail changes the stored and the in-memory email',
      () async {
    await UserSession.updateSessionEmail('new@b.com');
    expect(await UserSession.getUserEmail(), 'new@b.com');
    expect(data.patientEmail.value, 'new@b.com');
  });
}
