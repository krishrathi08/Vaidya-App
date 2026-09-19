import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sanjeevika/utils/ui_helpers.dart';
import 'package:sanjeevika/viewmodels/data_controller.dart';

/// Pumps [home] inside GetMaterialApp on a phone-sized surface.
Future<void> pumpApp(WidgetTester tester, Widget home) async {
  tester.view.physicalSize = const Size(1080, 2200);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(GetMaterialApp(
    home: Builder(builder: (context) {
      SizeConfig.init(context);
      Get.find<Datacontroller>()
          .setSize(MediaQuery.of(context).size.width * 0.95);
      return home;
    }),
  ));
}
