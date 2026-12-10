import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'package:competition_prix/pages/export_pages.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../controller/export_controller.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final AuthController authController = Get.find();
  final CompetitionController competitionController = Get.find();
  final LanguageController languageController = Get.find();
  bool isAuthenticated = false;
  String? authToken;
  Future<void> checkLogin() async{

    try {
      final result = await InternetAddress.lookup("daara.acan.group");
      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        navigation();
      }
    } on SocketException catch (_) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
                    scrollable: true,
          title: Text('Pas de connexion Internet'),
          content: Text('Veuillez vous connecter à Internet pour utiliser cette application.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pushReplacement(MaterialPageRoute(
                    builder: (BuildContext context) => SplashScreen()));
                // Vous pouvez choisir de quitter l'application ici ou de gérer d'autres actions.
              },
              child: Text('OK'),
            ),
          ],
        ),
      );
    }
  }
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    startTime();
    authController.checkAuthentication();
    checkLogin();
  }
  startTime() async {
    var duration = const Duration(seconds: 5);

    return Timer(duration,navigation);
  }
  getTokens() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    log("message Token ${prefs.getString('token')}");
    return prefs.getString('token');

  }
  @override
  Widget build(BuildContext context) {

    var bg = Stack(
      children: [
        Container(
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.height,
          decoration: const BoxDecoration(
              image: DecorationImage(
                  image: AssetImage('assets/images/splash.png'),
                  fit: BoxFit.fill
              )
          ),
        ),

      ],
    );
    return Scaffold(
      body: Stack(fit: StackFit.expand, children: <Widget>[
        bg,
        Center(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(height: Platform.isIOS?200:300,),

              ],
            )
        ),
      ],
      ),
    );
  }
  Future<void> navigation()async{
    log('shared ${authController.isAuthenticated.value}');
    authToken =await getTokens();
    log("token : ${authToken}");
    if(authToken !=null){
      setState(() {
        isAuthenticated =true;
      });
      log("isAuthenticated : ${isAuthenticated}");
      competitionController.fetchCompetitions();
      languageController.fetchCompetitions();
      languageController.selectedCompetitionName.value = languageController.selectedCompetitionName.toString() ?? '';
      competitionController.selectedId.value= languageController.selectedIdConcour.toString()??'';
      isAuthenticated ? Get.offAll(() => HomePage()):Get.offAll(() => LoginPage());
    }else{
      Get.offAll(() => LoginPage());
    }


  }
}
