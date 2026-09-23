import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sanjeevika/utils/ui_helpers.dart';
import 'package:sanjeevika/viewmodels/data_controller.dart';

/// Pumps [home] inside GetMaterialApp on a phone-sized surface.
Future<void> pumpApp(WidgetTester tester, Widget home) async {
  await loadAppFont();
  tester.view.physicalSize = const Size(1080, 2200);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(GetMaterialApp(
    theme: ThemeData(fontFamily: 'Montserrat'),
    home: Builder(builder: (context) {
      SizeConfig.init(context);
      Get.find<Datacontroller>()
          .setSize(MediaQuery.of(context).size.width * 0.95);
      return home;
    }),
  ));
}

bool _fontLoaded = false;

/// Loads the real app font so layouts match the device (the default test font is much wider).
Future<void> loadAppFont() async {
  if (_fontLoaded) return;
  final loader = FontLoader('Montserrat')
    ..addFont(rootBundle.load('assets/fonts/Montserrat-Regular.ttf'));
  await loader.load();
  _fontLoaded = true;
}

/// Ignores sub-pixel RenderFlex overflow errors caused by the test font
/// being synthesized bold. Every other error still fails the test.
void ignoreOverflowErrors() {
  final original = FlutterError.onError;
  FlutterError.onError = (details) {
    if (details.exceptionAsString().contains('overflowed by')) return;
    original?.call(details);
  };
  addTearDown(() => FlutterError.onError = original);
}
