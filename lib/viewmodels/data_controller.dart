import 'package:get/get.dart';

class Datacontroller extends GetxController {
  double size = 0;

  var patientName = ''.obs;
  var patientDob = ''.obs;
  var patientAge = ''.obs;
  var patientPhoneNumber = ''.obs;
  var patientEmail = ''.obs;
  var patientBloodGroup = ''.obs;
  var patientId = ''.obs;
  var getStartedClicked = true.obs;

  void setPatientName(String name) {
    patientName.value = name;
  }

  void setPatientEmail(String name) {
    patientEmail.value = name;
  }

  void getStartedClickStateChange() {
    getStartedClicked.value = true;
  }

  void sidebarClicked() {
    getStartedClicked.value = false;
  }

  void setPatientId(String name) {
    patientId.value = name;
  }

  void setPatientDob(String dob) {
    patientDob.value = dob;
  }

  void setPatientAge(String age) {
    patientAge.value = age;
  }

  void setPatientPhoneNumber(String phonenumber) {
    patientPhoneNumber.value = phonenumber;
  }

  void setPatientBloodGroup(String bloodGroup) {
    patientBloodGroup.value = bloodGroup;
  }

  void setSize(double size) {
    this.size = size;
    update();
  }
}
