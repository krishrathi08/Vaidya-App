import 'package:flutter_test/flutter_test.dart';
import 'package:sanjeevika/viewmodels/data_controller.dart';

void main() {
  late Datacontroller controller;

  setUp(() => controller = Datacontroller());

  test('starts with empty patient fields', () {
    expect(controller.patientName.value, '');
    expect(controller.patientId.value, '');
    expect(controller.size, 0);
  });

  test('setters update the observable values', () {
    controller
      ..setPatientName('Asha')
      ..setPatientEmail('asha@example.com')
      ..setPatientId('SJVK123456')
      ..setPatientDob('1950-04-12')
      ..setPatientAge('76')
      ..setPatientPhoneNumber('+911234567890')
      ..setPatientBloodGroup('O+');

    expect(controller.patientName.value, 'Asha');
    expect(controller.patientEmail.value, 'asha@example.com');
    expect(controller.patientId.value, 'SJVK123456');
    expect(controller.patientDob.value, '1950-04-12');
    expect(controller.patientAge.value, '76');
    expect(controller.patientPhoneNumber.value, '+911234567890');
    expect(controller.patientBloodGroup.value, 'O+');
  });

  test('sidebar click and get-started click toggle the flag', () {
    controller.sidebarClicked();
    expect(controller.getStartedClicked.value, isFalse);
    controller.getStartedClickStateChange();
    expect(controller.getStartedClicked.value, isTrue);
  });

  test('setSize stores the width', () {
    controller.setSize(342.5);
    expect(controller.size, 342.5);
  });
}
