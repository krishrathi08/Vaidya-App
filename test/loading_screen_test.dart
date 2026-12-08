import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sanjeevika/view/widgets/common/loading_screen.dart';
import 'package:sanjeevika/viewmodels/data_controller.dart';

void main() {
  setUp(() {
    Get.reset();
    Get.put(Datacontroller()).setSize(400);
  });

  tearDown(Get.reset);

  testWidgets('shows the logo and the tagline', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoadingScreen()));

    expect(find.textContaining('Bringing wellness'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
  });
}
