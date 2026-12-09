import 'dart:async';
import 'dart:math';

import 'package:competition_prix/pages/commencer_commpetion_candidat.dart';
import 'package:competition_prix/pages/live_concour_page.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../utilis/responsive.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../controller/competition_controller.dart';
import '../controller/language_controller.dart';
import '../services/auth_service.dart';
import '../utilis/colors.dart';

class ChoixquestionCandidatPage extends StatefulWidget {
  const ChoixquestionCandidatPage({Key? key}) : super(key: key);

  @override
  State<ChoixquestionCandidatPage> createState() => _ChoixquestionCandidatPageState();
}

class _ChoixquestionCandidatPageState extends State<ChoixquestionCandidatPage> {
  final languageController = Get.put(LanguageController());
  final CompetitionController competitionController = Get.find();
  ApiService apiService = ApiService();
  final Random random = Random();
  Timer? timer;
  bool isSelected = false;
  String _lotsCandidatEncours="choix".tr;

  Color? colors =Color(0xFF138017);
  String currentNumeroLot='';

  @override
  void initState() {
    // TODO: implement initState

    super.initState();

    languageController.fetchListLots(languageController.idConcour.toString());
    getNumero();
    print(" ttteyey ${languageController.lotList.length}");
    _lotsCandidatEncours=languageController.lotsCandidatEncours.toString();
    /// languageController.fetchListCandidatsEnCours(1);


  }

  getNumero() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    print(" ------ numero  -------${prefs.getString('numero')}");
    final numero =await prefs.getString('numero');

    timer = Timer.periodic(Duration(seconds: 5), (timer) {
      languageController.fetchListCandidatsEnCours(1);

      if (numero != languageController.numeroCandidatEncours.toString()) {
        print(" ${languageController.numeroCandidatEncours.toString()} $numero  ");
        Get.back();
      }
    });


  }
  @override
  void dispose() {
    timer?.cancel(); // Assurez-vous d'annuler le timer lors de la suppression du widget
    Responsive.setOrientations([DeviceOrientation.portraitUp]);
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    if (languageController.lotsCandidatEncours?.value != null && languageController.lotsCandidatEncours.value.isNotEmpty) {
      print("numero id1 -------- ${languageController.lotsCandidatEncours.toString()} ---------");
    } else {
      print("numero id2 -------- ${languageController.lotsCandidatEncours.toString()} ---------");
    }





    return Scaffold(
      appBar: AppBar(
        backgroundColor: kAppBarColor,
        toolbarHeight: 90,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios,color: Colors.white,),
          onPressed: (){
            Navigator.of(context).pop();
          },
        ),
        title: Obx((){
          return Text(competitionController.selectedCompetitionName.toString()??'',style: TextStyle(fontWeight: FontWeight.w400,fontFamily: 'openSans',fontSize: 20,letterSpacing: 1,color: Colors.white),);
        }),
        actions: [

        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Align(
                alignment: Alignment.center,
                child: Container(
                  child: languageController.lotsCandidatEncours?.value != null && languageController.lotsCandidatEncours.value.isNotEmpty?
                  Text(
                     "choix".tr,
                    style: TextStyle(fontSize: 25, fontFamily: 'openSans', fontWeight: FontWeight.w500),
                  )
                      :Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(

                            "lot".tr.toUpperCase(),

                    style: TextStyle(fontSize: 25, fontFamily: 'openSans', fontWeight: FontWeight.w500),
                  ),
                          Text(

                            " ${languageController.lotsCandidatEncours}".toUpperCase(),

                    style: TextStyle(fontSize: 25, fontFamily: 'openSans', fontWeight: FontWeight.w500),
                  ),
                        ],
                      )
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(height: 15,),
          ),
          gridLotList(Responsive.isPhone(context))
        ],
      ),
    );
  }
  Widget gridLotList([bool isPhone = false]){
    return Obx(() {
      if(languageController.lotList.isEmpty){
        return SliverToBoxAdapter(child: Center(child: CircularProgressIndicator(),),);
      }else{
        return SliverGrid(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              mainAxisExtent: isPhone ? 100 : 120,
              mainAxisSpacing: 0,
              crossAxisSpacing: 0,
              childAspectRatio: 8 /8,
              crossAxisCount: isPhone ? 4 : 8
          ),
          delegate: SliverChildBuilderDelegate(
                (BuildContext context, int index) {
                  final lots = languageController.lotList[index];
                  Color currentColor=((lots.id.toString() == languageController.lotsCandidatEncours.toString())? Colors.red:(lots.status == false? colors! : Colors.white));
                  Color currentTextColor=((lots.id.toString() == languageController.lotsCandidatEncours.toString())? Colors.white:(lots.status == false? Colors.white:Color(0xFFAAAAAA)));
                  isSelected = lots.id.toString() == languageController.lotsCandidatEncours.toString();


                  // print("object $currentColor >---> ${lots.id} == ${languageController.lotsCandidatEncours}");
              return  GestureDetector(
                onTap: (){

                  /*if(lots.status ==true){
                    setState(() {
                      colors= Colors.red;
                    });
                  }else{
                    setState(() {
                      colors;
                    });

                   print("------ $numeroParticipant");
                   print("------ $lotId");


                  }*/
                  int? numeroParticipant= int.tryParse(languageController.numeroCandidatEncours.value);
                  int? lotId= int.tryParse(lots.id.toString());
                  print(lotId);
                  print(numeroParticipant);

                  languageController.envoyerChoixCandidat(numeroParticipant!,lotId!);
                  setState(() {
                    languageController.lotsCandidatEncours.value=lots.id.toString();
                  });

                },
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: isPhone ? 2.0 : 5.0,vertical: isPhone ? 12 : 20),
                  child: Container(
                    margin: EdgeInsets.all(isPhone ? 6 : 10),
                    width: 70,
                    height: 64,
                    decoration: ShapeDecoration(
                      color: currentColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      shadows: const [

                        BoxShadow(
                          color:  Color(0x19000000),
                          blurRadius: 30,
                          offset: Offset(0, 4),
                          spreadRadius: 0,
                        ),

                      ],
                    ),
                    child: Center(child: Text('${lots.id}',style: TextStyle(fontSize: 30,color: currentTextColor ),)),
                  ),
                ),
              );
            },
            childCount: languageController.lotList.length??0, // Nombre total d'éléments dans la grille
          ),
        );
      }
    });
  }

}
