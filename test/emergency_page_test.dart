import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sanjeevika/view/screens/emergency/emergency.dart';
import 'package:sanjeevika/viewmodels/data_controller.dart';

import 'helpers/prefs.dart';
import 'helpers/pump_app.dart';

void main() {
  final launched = <String>[];

  setUp(() {
    launched.clear();
    // Cached profile with one emergency contact; no patient id so no Firestore call.
    mockPrefs({
      'profileData': jsonEncode({
        'emergencyContacts': [
          {'name': 'Rohan Verma', 'phone': '+91 9876543210'},
        ],
      }),
    });
    Get.reset();
    Get.put(Datacontroller());

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/url_launcher'),
      (call) async {
        if (call.method == 'canLaunch') return true;
        if (call.method == 'launch') {
          launched.add((call.arguments as Map)['url'] as String);
          return true;
        }
        return null;
      },
    );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/url_launcher'), null);
    Get.reset();
  });

  testWidgets('shows the SOS header and the saved contact', (tester) async {
    ignoreOverflowErrors();
    await pumpApp(tester, const EmergencyPage());
    await tester.pumpAndSettle();

    expect(find.text('Emergency SOS'), findsOneWidget);
    expect(find.text('Rohan Verma'), findsOneWidget);
  });

  testWidgets('tapping a number asks for confirmation before calling',
      (tester) async {
    ignoreOverflowErrors();
    await pumpApp(tester, const EmergencyPage());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Police Emergency'));
    await tester.pumpAndSettle();

    expect(find.text('Confirm Emergency Call'), findsOneWidget);
    expect(launched, isEmpty, reason: 'no call may start before confirming');
  });

  testWidgets('Cancel closes the dialog without calling', (tester) async {
    ignoreOverflowErrors();
    await pumpApp(tester, const EmergencyPage());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Police Emergency'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.text('Confirm Emergency Call'), findsNothing);
    expect(launched, isEmpty);
  });

  testWidgets('Call Now dials the number', (tester) async {
    ignoreOverflowErrors();
    await pumpApp(tester, const EmergencyPage());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Police Emergency'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Call Now'));
    await tester.pumpAndSettle();

    expect(launched, ['tel:100']);
  });
}
