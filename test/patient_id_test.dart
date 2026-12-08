import 'package:flutter_test/flutter_test.dart';
import 'package:sanjeevika/services/patient_id.dart';

void main() {
  group('getPatientID', () {
    test('has the SJVK prefix and 6 uppercase hex characters', () {
      final id = getPatientID('Asha Verma', '1950-04-12', 'O+');
      expect(id, matches(RegExp(r'^SJVK[0-9A-F]{6}$')));
    });

    test('is deterministic', () {
      expect(getPatientID('Asha Verma', '1950-04-12', 'O+'),
          getPatientID('Asha Verma', '1950-04-12', 'O+'));
    });

    test('ignores case and surrounding spaces in name and blood group', () {
      expect(getPatientID('  asha verma ', '1950-04-12', 'o+'),
          getPatientID('Asha Verma', '1950-04-12', 'O+'));
    });

    test('changes when name, dob or blood group change', () {
      final base = getPatientID('Asha Verma', '1950-04-12', 'O+');
      expect(getPatientID('Asha Varma', '1950-04-12', 'O+'), isNot(base));
      expect(getPatientID('Asha Verma', '1950-04-13', 'O+'), isNot(base));
      expect(getPatientID('Asha Verma', '1950-04-12', 'A+'), isNot(base));
    });

    test('same inputs always collide (known limitation, see SECURITY.md)', () {
      // Two different people with identical name, dob and blood group share a code.
      expect(getPatientID('Ravi Kumar', '1980-01-01', 'B+'),
          getPatientID('ravi kumar', '1980-01-01', 'b+'));
    });
  });
}
