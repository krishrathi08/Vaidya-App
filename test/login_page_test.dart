import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sanjeevika/view/screens/auth/login_page.dart';
import 'package:sanjeevika/viewmodels/data_controller.dart';

import 'helpers/pump_app.dart';
import 'helpers/prefs.dart';

void main() {
  setUp(() {
    mockPrefs();
    Get.reset();
    Get.put(Datacontroller());
  });

  tearDown(Get.reset);

  testWidgets('shows the phone field and the send button', (tester) async {
    ignoreOverflowErrors();
    await pumpApp(tester, const LoginPage());
    await tester.pumpAndSettle();

    expect(find.byType(TextFormField), findsOneWidget);
    expect(find.text('Send Verification Code'), findsOneWidget);
  });

  testWidgets('an empty phone number is rejected', (tester) async {
    ignoreOverflowErrors();
    await pumpApp(tester, const LoginPage());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Send Verification Code'));
    await tester.pump();

    expect(find.text('Please enter phone number'), findsOneWidget);
  });

  testWidgets('a number that is not 10 digits is rejected', (tester) async {
    ignoreOverflowErrors();
    await pumpApp(tester, const LoginPage());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), '12345');
    await tester.tap(find.text('Send Verification Code'));
    await tester.pump();

    expect(find.text('Please enter a valid phone number'), findsOneWidget);
    expect(find.text('Enter OTP'), findsNothing,
        reason: 'the OTP step must not open for an invalid number');
  });
}
