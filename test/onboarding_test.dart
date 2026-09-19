import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sanjeevika/view/screens/onboarding/start_screen1.dart';
import 'package:sanjeevika/view/screens/onboarding/start_screen2.dart';
import 'package:sanjeevika/view/screens/splash/splash_screen.dart';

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

  group('SplashScreen', () {
    testWidgets('shows the logo, then goes to onboarding when logged out',
        (tester) async {
      await pumpApp(tester, const SplashScreen());

      expect(find.byType(Image), findsOneWidget);
      expect(find.byType(StartScreen1), findsNothing);

      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();

      expect(find.byType(StartScreen1), findsOneWidget);
    });
  });

  group('StartScreen1', () {
    testWidgets('shows the first onboarding message', (tester) async {
      await pumpApp(tester, const StartScreen1());

      expect(find.text('Never Miss Your Medicine'), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);
    });

    testWidgets('Next opens the second onboarding screen', (tester) async {
      await pumpApp(tester, const StartScreen1());

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(find.byType(StartScreen2), findsOneWidget);
    });
  });
}
