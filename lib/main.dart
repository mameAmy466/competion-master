import 'dart:developer';
import 'dart:io';

import 'package:competition_prix/controller/export_controller.dart';
import 'package:competition_prix/pages/export_pages.dart';
import 'package:competition_prix/pages/translation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/bindings_interface.dart';

import 'package:get/get_navigation/src/root/get_material_app.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'controller/auth_controller.dart';
import 'utilis/responsive.dart';
import 'services/pending_notes_service.dart';
import 'controller/language_controller.dart';

Future<void> main() async {

  WidgetsFlutterBinding.ensureInitialized();
  await SharedPreferences.getInstance();
  HttpOverrides.global = MyHttpOverrides();
  // Téléphone : toujours en portrait. Tablette : chaque écran choisit.
  if (Responsive.deviceIsPhone) {
    await Responsive.setOrientations(const []);
  }
  WakelockPlus.enable();
  /*SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]).then((_) {

  });*/
  // Récupérer le timestamp actuel en secondes
  int timestampInSeconds = DateTime.now().millisecondsSinceEpoch ~/ 1000;

  // Extraire les 9 chiffres les plus significatifs
  int timestampWithNineDigits = timestampInSeconds % 1000000000;

  print('Timestamp actuel avec 9 chiffres : $timestampWithNineDigits');
  // Notes du jury non envoyées (coupure réseau) : renvoyées automatiquement.
  Get.put(PendingNotesService(), permanent: true);
  runApp(MyTabletApp());
}

class MyTabletApp extends StatefulWidget {
  static final String title = 'Localization';

  @override
  State<MyTabletApp> createState() => _MyTabletAppState();
}

class _MyTabletAppState extends State<MyTabletApp> {
  String? code;
  @override
  void initState() {
    super.initState();
    getCode();
    getLanguageCode();
  }

  getCode() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('selectedLanguageCode') ?? 'ar';
  }
  Future<void> getLanguageCode() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? selectedLanguageCode = prefs.getString('selectedLanguageCode') ?? 'ar';
    setState(() {
      code = selectedLanguageCode;
    });
    log("Lang $code");
  }


  @override
  Widget build(BuildContext context) {

    return GetBuilder<LanguageController>(
      init: LanguageController(), // Ajoutez votre LanguageController ici
      builder: (controller)  {

        return GetMaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Tablet App Example',
          initialBinding: InitialBinding(),
          theme: ThemeData(
            primarySwatch: Colors.blue,
          ),
          translations: MyAppTranslations(),
          locale: Locale(code ?? 'ar'), // Utilisez la langue sélectionnée ou par défaut 'fr'.
          //fallbackLocale: Locale('fr'),
          home: SplashScreen(),
          // Bandeau « notes en attente d'envoi » visible sur tous les écrans.
          builder: (context, child) => Stack(
            children: [
              if (child != null) child,
              const PendingNotesBanner(),
            ],
          ),
        );
      },
    );
  }
}
class InitialBinding implements Bindings {
  @override
  void dependencies() {
    Get.put(AuthController());
    Get.put(LanguageController());
    // Enregistrez AuthController en tant que dépendance
    Get.put(CompetitionController());
  }
}

/*class TabletHomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Application pour tablette'),
      ),
      body: Row(
        children: [
          Expanded(
            flex: 2,
            child: SideMenu(),
          ),
          Expanded(
            flex: 5,
            child: Content(),
          ),
        ],
      ),
    );
  }
}

class SideMenu extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.blue,
      child: Column(
        children: [
          ListTile(
            title: Text('Option 1'),
            onTap: () {
              // Traitement de l'option 1
            },
          ),
          ListTile(
            title: Text('Option 2'),
            onTap: () {
              // Traitement de l'option 2
            },
          ),
        ],
      ),
    );
  }
}

class Content extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      child: Center(
        child: Text('Contenu principal de l\'application pour tablette'),
      ),
    );
  }
}*/
class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}