import 'dart:async';
import 'dart:developer';

import 'package:competition_prix/pages/export_pages.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../controller/competition_controller.dart';
import '../controller/language_controller.dart';

class Onboard extends StatefulWidget {
  const Onboard({Key? key}) : super(key: key);

  @override
  State<Onboard> createState() => _OnboardState();
}

class _OnboardState extends State<Onboard> {
  final CompetitionController competitionController = Get.find();
  final LanguageController languageController = Get.find();
  String? authToken;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getTokens();
    competitionController.fetchCompetitions();
    languageController.fetchCompetitions();
    startTime();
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
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
  Future<void> navigation()async{
      languageController.selectedCompetitionName.value = competitionController.competitionList[0].name ?? '';
      competitionController.selectedId.value= competitionController.competitionList[0].id.toString()??'';
      competitionController.fetchCompetitions();
      languageController.fetchCompetitions();
       Get.offAll(() => HomePage());


  }
}
