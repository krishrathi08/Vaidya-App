import 'package:flutter_test/flutter_test.dart';
import 'package:sanjeevika/services/medicine_status_service.dart';

import 'helpers/prefs.dart';

DateTime at(int hour) => DateTime(2026, 6, 1, hour);

void main() {
  group('getMedicineStatus', () {
    test('morning dose is pending before noon and missed from noon', () {
      const timing = {'morning': true};
      expect(MedicineStatusService.getMedicineStatus(timing, now: at(9)),
          'pending');
      expect(MedicineStatusService.getMedicineStatus(timing, now: at(11)),
          'pending');
      expect(MedicineStatusService.getMedicineStatus(timing, now: at(12)),
          'missed');
    });

    test('afternoon dose is missed from 18:00', () {
      const timing = {'afternoon': true};
      expect(MedicineStatusService.getMedicineStatus(timing, now: at(17)),
          'pending');
      expect(MedicineStatusService.getMedicineStatus(timing, now: at(18)),
          'missed');
    });

    test('evening dose is missed from 22:00', () {
      const timing = {'evening': true};
      expect(MedicineStatusService.getMedicineStatus(timing, now: at(21)),
          'pending');
      expect(MedicineStatusService.getMedicineStatus(timing, now: at(22)),
          'missed');
    });

    test('no timing flags means pending', () {
      expect(
          MedicineStatusService.getMedicineStatus({}, now: at(23)), 'pending');
    });
  });

  group('missed medicine storage', () {
    setUp(() => mockPrefs());

    final dose = {
      'medicine': 'Metformin',
      'time': 'morning',
      'date': '2026-06-01'
    };

    test('starts empty', () async {
      expect(await MedicineStatusService.getMissedMedicines(), isEmpty);
    });

    test('adds a missed dose once (no duplicates)', () async {
      await MedicineStatusService.addMissedMedicine(dose);
      await MedicineStatusService.addMissedMedicine(dose);
      expect(await MedicineStatusService.getMissedMedicines(), hasLength(1));
    });

    test('removes by index and ignores a bad index', () async {
      await MedicineStatusService.addMissedMedicine(dose);
      await MedicineStatusService.removeMissedMedicine(5);
      expect(await MedicineStatusService.getMissedMedicines(), hasLength(1));
      await MedicineStatusService.removeMissedMedicine(0);
      expect(await MedicineStatusService.getMissedMedicines(), isEmpty);
    });

    test('clear removes everything', () async {
      await MedicineStatusService.addMissedMedicine(dose);
      await MedicineStatusService.clearAllMissedMedicines();
      expect(await MedicineStatusService.getMissedMedicines(), isEmpty);
    });
  });
}
