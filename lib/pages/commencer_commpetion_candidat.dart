import 'dart:async';
import 'dart:developer';

import 'package:competition_prix/pages/choix_question_candidat_page.dart';
import 'package:competition_prix/pages/live_concour_page.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../utilis/responsive.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../controller/competition_controller.dart';
import '../controller/language_controller.dart';
import '../services/auth_service.dart';
import '../utilis/colors.dart';
import '../utilis/constants.dart';

class CommencerCompetitionCandidat extends StatefulWidget {
  CommencerCompetitionCandidat({Key? key,this.titre,this.color}) : super(key: key);
  Color? color;
  String? titre='';
  @override
  State<CommencerCompetitionCandidat> createState() => _CommencerCompetitionCandidatState();
}

class _CommencerCompetitionCandidatState extends State<CommencerCompetitionCandidat> {
  final languageController = Get.put(LanguageController());
  final CompetitionController competitionController = Get.find();
  ApiService apiService = ApiService();
  Timer? timer;

  String calculerAgeFromString(String dateDeNaissanceString) {
    // Convertir la chaîne en objet DateTime
    DateTime dateDeNaissance = DateTime.parse(dateDeNaissanceString);

    // Obtenir la date actuelle
    DateTime maintenant = DateTime.now();

    // Calculer la différence en années
    int differenceEnAnnees = maintenant.year - dateDeNaissance.year;

    // Vérifier si l'anniversaire n'est pas encore arrivé cette année
    if (maintenant.month < dateDeNaissance.month ||
        (maintenant.month == dateDeNaissance.month && maintenant.day < dateDeNaissance.day)) {
      differenceEnAnnees--;
    }

    // Retourner l'âge sous forme de chaîne
    return differenceEnAnnees.toString();
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    languageController.loadSelectedLanguage();
    languageController.fetchListCandidatsEnCours(1);
    timer = Timer.periodic(Duration(seconds: 5), (timer) {
      languageController.fetchListCandidatsEnCours(1);

    });
    setNumero();
    Responsive.setOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  setNumero() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

   prefs.setString('numero',languageController.numeroCandidatEncours.string);
    log(" ------message numero  -------${prefs.getString('numero')}");

  }

  @override
  void dispose() {
    // Arrête l'interrogation du serveur toutes les 5 s quand on quitte l'écran.
    timer?.cancel();
    super.dispose();

    Responsive.setOrientations([DeviceOrientation.landscapeRight]);
  }
  @override
  Widget build(BuildContext context) {
    //languageController.startBackgroundTask(1);
   /* Future.delayed(Duration(seconds: 30), () {
      // Arrêter la tâche après 30 secondes
      languageController.stopBackgroundTask();
    });*/
    double heigth = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;
    final isPhone = Responsive.isPhone(context);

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
          IconButton(onPressed: () async {
            await languageController.fetchListCandidatsEnCours(languageController.idConcour.toInt());
          }, icon: Icon(Icons.refresh,color: Colors.white,))
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // Mettez ici la logique de rafraîchissement, par exemple, réexécutez votre requête pour obtenir les données les plus récentes.
          await languageController.fetchListCandidatsEnCours(languageController.idConcour.toInt());
        },
        child: SingleChildScrollView(
          child: Column(
            children: [
              isPhone
                  ? Column(
                      children: [
                        const SizedBox(height: 16,),
                        SizedBox(
                          height: 290,
                          child: UtilitiesClass.buildCachedNetworkImage(languageController.imageCandidatEncours.toString() ?? '', 200, 200),
                        ),
                        _infoCandidatEncours(width: double.infinity, topPadding: 8),
                      ],
                    )
                  : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(

                    height: 290,
                    child: UtilitiesClass.buildCachedNetworkImage(languageController.imageCandidatEncours.toString() ?? '', 200, 200),
                  ),
                  const SizedBox(width: 20,),
                  _infoCandidatEncours(width: 307, height: 550),

                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40.0),
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image: NetworkImage('${languageController.flag.toString()}')
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10.0),
                child: Container(
                  width: isPhone ? width - 32 : MediaQuery.of(context).size.width/1.8,
                  height: isPhone ? 70 : 90,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x19000000),
                        blurRadius: 30,
                        offset: Offset(0, 4),
                        spreadRadius: 0,
                      )
                    ],
                  ),
                  child: Obx((){
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12.0),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('numero'.tr,style: TextStyle(fontSize: isPhone ? 28 : 38,fontFamily: 'openSans'),),
                            SizedBox(width: 15,),
                            Text('${languageController.numeroCandidatEncours}',style: TextStyle(fontSize: isPhone ? 28 : 38,fontFamily: 'openSans'),),
                          ],
                        ),
                        ),
                      ),);
                  }),

                ),
              ),
              SizedBox(height: 15,),
              GestureDetector(
                onTap: (){
                  Navigator.push(context, MaterialPageRoute(builder: (context){
                    return ChoixquestionCandidatPage();
                  }));
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20.0),
                  child: Container(
                    width: 239,
                    height: 66,
                    padding: const EdgeInsets.all(10),
                    decoration: ShapeDecoration(
                      color: kEncoursColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                    ),
                    child: Center(child: Text('comm'.tr,style: TextStyle(color: Colors.white,fontSize: 20,fontWeight: FontWeight.w700,fontFamily: 'openSans'),)),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
  Widget infoCaandidat(){
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 15.0),
      child: Align(
        alignment: Alignment.topRight,
        child: Container(
          width: 307,
          height: 520,
          color: Colors.white.withOpacity(0.4),
          child: Column(
            children: [

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10.0),
                child: Container(
                  width: 200,
                  height: 200,

                  child: Stack(
                    children: [
                      SizedBox(
                        width: 200,
                        height: 200,
                        child: UtilitiesClass.buildCachedNetworkImage(languageController.selectedImage.toString() ?? '', 200, 200),
                      ),
                      Positioned(
                        left: 139,
                        bottom: 20,
                        child: Container(
                          width: 35,
                          height: 35,
                          decoration: BoxDecoration(
                              image: DecorationImage(
                                  image: AssetImage('assets/images/equalize.png')
                              )
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 30,top: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Text('${languageController.selectedNom}  ${languageController.selectedPrenom}',style: TextStyle(color: Color(0xff393737),fontSize: 15,fontWeight: FontWeight.w700,fontFamily: 'openSans'),),
                    SizedBox(width: 15,),
                    Container(
                      width: 77,
                      height: 30,
                      decoration: BoxDecoration(
                          color: kEncoursColor,
                          borderRadius: BorderRadius.circular(5)
                      ),
                      child: Center(child: Text('En cours',style: TextStyle(color: Colors.white,fontSize: 12),),),
                    )
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0,vertical: 10),
                child: Row(

                  children: [
                    Text('Pays : ',style: TextStyle(color: Color(0xff393737),fontSize: 12,fontFamily: 'openSans'),),
                    Text('${languageController.selectedPays}',style: TextStyle(color: Color(0xff393737),fontSize: 14,fontWeight: FontWeight.w700,fontFamily: 'openSans'),),

                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0,vertical: 10),
                child: Row(

                  children: [
                    Text('Age : ',style: TextStyle(color: Color(0xff393737),fontSize: 12,fontFamily: 'openSans'),),
                    Text('${languageController.selectedAge.toString()} ans',style: TextStyle(color: Color(0xff393737),fontSize: 14,fontWeight: FontWeight.w700,fontFamily: 'openSans'),),

                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0,vertical: 10),
                child: Row(

                  children: [
                    Text('Catégorie : ',style: TextStyle(color: Color(0xff393737),fontSize: 12,fontFamily: 'openSans'),),
                    Text('psalmodie (Tajwid)',style: TextStyle(color: Color(0xff393737),fontSize: 14,fontWeight: FontWeight.w700,fontFamily: 'openSans'),),

                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0,vertical: 10),
                child: Row(

                  children: [
                    Text('Ecole : ',style: TextStyle(color: Color(0xff393737),fontSize: 12,fontFamily: 'openSans'),),
                    Text('Alhimma School',style: TextStyle(color: Color(0xff393737),fontSize: 14,fontWeight: FontWeight.w700,fontFamily: 'openSans'),),

                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0,vertical: 10),
                child: Row(

                  children: [
                    Text('Riwâyat : ',style: TextStyle(color: Color(0xff393737),fontSize: 12,fontFamily: 'openSans'),),
                    Text('${languageController.selectedRiwa}',style: TextStyle(color: Color(0xff393737),fontSize: 14,fontWeight: FontWeight.w700,fontFamily: 'openSans'),),

                  ],
                ),
              ),



            ],
          ),
        ),
      ),
    );
  }
  Widget _infoCandidatEncours({double? width, double? height, double topPadding = 100}){
    return Container(
                    width: width,
                    height: height,
                    color: Colors.white.withOpacity(0.4),

                    child: Column(
                      children: [


                        Padding(
                          padding: EdgeInsets.only(right: 30,top: topPadding),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: const [
                              //Text('${languageController.nomCandidat}  ${languageController.prenomCandidat}',style: TextStyle(color: Color(0xff393737),fontSize: 15,fontWeight: FontWeight.w700,fontFamily: 'openSans'),),
                              SizedBox(width: 15,),

                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20.0,vertical: 10),
                          child: Row(

                            children: [
                              Expanded(child: Text('${languageController.nomCandidatEncours}  ${languageController.prenomCandidatEncours}',style: TextStyle(color: Color(0xff393737),fontSize: 25,fontFamily: 'openSans'),)),


                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20.0,vertical: 10),
                          child: Row(

                            children: const [
                              Text('A propos : ',style: TextStyle(color: Color(0xff393737),fontSize: 18,fontFamily: 'openSans'),),
                              ///Text('${languageController.selectedPays}',style: TextStyle(color: Color(0xff393737),fontSize: 14,fontWeight: FontWeight.w700,fontFamily: 'openSans'),),

                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 19.0),
                          child: Text('${languageController.desCandidatEncours}',style: TextStyle(fontSize: 20),),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20.0,vertical: 10),
                          child: Row(

                            children: [
                              Text('Pays : ',style: TextStyle(color: Color(0xff393737),fontSize: 13,fontFamily: 'openSans'),),
                              Text('${languageController.paysCandidatEncours}',style: TextStyle(color: Color(0xff393737),fontSize: 15,fontWeight: FontWeight.w700,fontFamily: 'openSans'),),

                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20.0,vertical: 10),
                          child: Row(

                            children: [
                              Text('Age : ',style: TextStyle(color: Color(0xff393737),fontSize: 15,fontFamily: 'openSans'),),
                              Text('${calculerAgeFromString(languageController.ageCandidatEncours.toString()??'')} ans',style: TextStyle(color: Color(0xff393737),fontSize: 15,fontWeight: FontWeight.w700,fontFamily: 'openSans'),),

                            ],
                          ),
                        ),
                        /*Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20.0,vertical: 10),
                          child: Row(

                            children: [
                              Text('Catégorie : ',style: TextStyle(color: Color(0xff393737),fontSize: 12,fontFamily: 'openSans'),),
                              Text('psalmodie (Tajwid)',style: TextStyle(color: Color(0xff393737),fontSize: 14,fontWeight: FontWeight.w700,fontFamily: 'openSans'),),

                            ],
                          ),
                        ),*/

                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20.0,vertical: 10),
                          child: Row(

                            children: [
                              Text('Riwâyat : ',style: TextStyle(color: Color(0xff393737),fontSize: 13,fontFamily: 'openSans'),),
                              Text('${languageController.riwayaCandidatEncours}',style: TextStyle(color: Color(0xff393737),fontSize: 17,fontWeight: FontWeight.w700,fontFamily: 'openSans'),),

                            ],
                          ),
                        ),




                      ],
                    ),
                  );
  }
}
