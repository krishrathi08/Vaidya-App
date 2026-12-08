import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sanjeevika/view/screens/splash/splash_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'viewmodels/data_controller.dart';
import 'utils/ui_helpers.dart';
import 'package:flutter/services.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform);
  }
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  Get.put(Datacontroller());
  runApp(const Myapp());
}

class Myapp extends StatelessWidget {
  const Myapp({super.key});

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: 'Montserrat'),
      home: Builder(builder: (context) {
        double measuretxt = MediaQuery.of(context).size.width * 0.95;
        Get.find<Datacontroller>().setSize(measuretxt);

        return const SplashScreen();
      }),
    );
  }
}
