import 'dart:async';
import 'dart:developer';

import 'package:competition_prix/pages/export_pages.dart';
import 'package:competition_prix/services/export_services.dart';
import 'package:competition_prix/widgets/export_widgets.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utilis/export_utilis.dart';
import '../controller/export_controller.dart';
import '../model/export_models.dart';
import 'commencer_commpetion_candidat.dart';
import 'live_concour_page.dart';
class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool status = false;
  ApiService apiService = ApiService();
  var scaffold = GlobalKey<ScaffoldState>();
  final CompetitionController competitionController = Get.find();
  final LanguageController languageController = Get.find();
  var type;
  List<String> titre = [
    "90/100",
    "80/100",
    "A VENIR",
  ];
  String? selectedValue;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    languageController.fetchConcours(competitionController.selectedID.toString()??'');
    languageController.fetchEventData();
    competitionController.fetchCompetitions();
    languageController.changeLanguage("ar");
    languageController.fetchListCandidatsEnCours(1);
   // languageController.fetchClassementData();
    getType();

    //languageController.fetchConcours(competitionController.selectedID.toString()??'');
    //languageController.fetchListCandidatsEnCours(1);
    /*Responsive.setOrientations([
      DeviceOrientation.landscapeRight,
      DeviceOrientation.landscapeLeft,
    ]);*/


  }
 getType() async {
    final tp =await apiService.getType();
    setState(() {
      type=tp;
    });
    log("--------------------- ()())()()()())()${languageController.numeroCandidatEncours.string} ----------------------");
 }
  setNumero() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    prefs.setString('numero',languageController.numeroCandidatEncours.string);
    log(" ------message numero  -------${prefs.getString('numero')}");

  }

  getFucn(){
    log("message 33333");



  }
  @override
  void dispose() {
    super.dispose();

    Responsive.setOrientations(
        [
          DeviceOrientation.landscapeRight,
          DeviceOrientation.landscapeLeft,
        ]
    );
  }

  @override
  Widget build(BuildContext context) {
    languageController.fetchConcours(competitionController.selectedID.toString()??'');
    languageController.fetchCompetitions();


    log('------>competition ${languageController.numeroCandidatEncours.string}');
    WakelockPlus.enable();
    final bool isPhone = Responsive.isPhone(context);

    return Scaffold(
      key: scaffold,
      appBar: AppBar(
        backgroundColor: kAppBarColor,

        leading: GestureDetector(
          onTap: (){
           scaffold.currentState?.openDrawer();
          },
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Container(
              width: 30,
              height: 40,
              decoration: BoxDecoration(
                  image: DecorationImage(
                      image: AssetImage('assets/images/menu.png'))),
            ),
          ),
        ),
        title: Obx((){
          return Text(competitionController.selectedCompetitionName.toString()??'',maxLines: isPhone ? 2 : null,overflow: isPhone ? TextOverflow.ellipsis : null,style: TextStyle(fontWeight: FontWeight.w400,fontFamily: 'openSans',fontSize: isPhone ? 16 : 20,letterSpacing: isPhone ? 0 : 1,color: Colors.white),);
        }),
        actions: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: isPhone ? 4.0 : 15.0),
            child: Row(
              children: [
                /*Text(
                  'lesLaangues'.tr,
                  style: TextStyle(fontSize: 17),
                ),*/
                SizedBox(
                  width: isPhone ? 0 : 20,
                ),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 6.0,horizontal: isPhone ? 4 : 10),
                  child: Container(
                    width: isPhone ? null : 180,
                      padding: EdgeInsets.symmetric(horizontal: isPhone ? 8 : 20),
                      decoration: BoxDecoration(
                          color: kEncoursColor,
                          borderRadius: BorderRadius.circular(10)
                      ),
                    child: Center(
                      child: GetBuilder<LanguageController>(
                        builder: (controller) {
                          if (controller.selectedLanguage == null) {
                            // Les préférences partagées ne sont pas configurées, chargez la langue par défaut
                            controller.loadSelectedLanguage();
                          }

                          // Convert the selected language to a CodeLanguageModel object
                          CodeLanguageModel? selectedLanguageModel;
                          if (controller.selectedLanguage != null) {
                            selectedLanguageModel = controller.languageModel.firstWhere(
                                  (language) => language.code == controller.selectedLanguage,
                              orElse: () => CodeLanguageModel(code: 'default', name: 'Langue par défaut'), // Valeur par défaut
                            );
                          }

                          return Row(
                            mainAxisSize: isPhone ? MainAxisSize.min : MainAxisSize.max,
                            children: [
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: isPhone ? 0 : 4.0),
                                /*child: Text(
                                  'lesLaangues'.tr , // Affiche le nom de la langue sélectionnée
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.white,
                                  ),
                                ),*/
                              ),
                              DropdownButton<CodeLanguageModel>(
                                value: controller.languageModel.contains(selectedLanguageModel) ? selectedLanguageModel : null,
                                onChanged: (CodeLanguageModel? value) {
                                  // Mettez à jour la langue sélectionnée
                                  if (value != null) {
                                    controller.changeLanguage(value.code!);
                                  }
                                  //competitionController.fetchCompetitions();
                                  //languageController.fetchConcours(competitionController.selectedID.toString()??'');
                                },
                                dropdownColor: kEncoursColor,
                                underline: SizedBox.shrink(),
                                icon: RotatedBox(
                                  quarterTurns: 3,
                                  child: Icon(Icons.arrow_back_ios, size: 15, color: Colors.white),
                                ),
                                style: TextStyle(color: Colors.white),
                                items: controller.languageModel
                                    .map((language) => DropdownMenuItem<CodeLanguageModel>(
                                  value: language,
                                  child: Text(language.name!.toUpperCase()), // Affiche le nom de la langue
                                ))
                                    .toList(),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                )
                /*GetBuilder<LanguageController>(
                  builder: (controller) {
                    return DropdownButton<String>(
                      value: controller.selectedLanguage,
                      onChanged: (String? value) {
                        controller.changeLanguage(value!);
                      },
                      dropdownColor: kBackgoundColor,
                      underline: SizedBox.shrink(),
                      icon: RotatedBox(
                          quarterTurns: 3,
                          child: Icon(Icons.arrow_back_ios,size: 15,color: Colors.white,)),
                      style: TextStyle(color: Colors.white),
                      items: controller.languages
                          .map((language) => DropdownMenuItem(
                        value: language,
                        child: Text(language.toUpperCase()),
                      ))
                          .toList(),
                    );
                  },
                ),*/
              ],
            ),
          )

        ],
      ),
      drawer: DrawerPage(),
      body: RefreshIndicator(
        onRefresh: () async {
          await languageController.fetchData();
        },
        child: SizedBox(
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.height,
          //color: Color(0xFF1D3355),
          child: CustomScrollView(
            slivers: [
              /*SliverList(
                delegate: SliverChildBuilderDelegate(
                      (BuildContext context, int index) {



                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0,vertical: 10),
                      child: ListViewHorizontal(
                        imageUrl: '',
                        colors: kCardColor,
                        status: true,
                        title: 'Cheikh Hamidou Dieng - SENEGAL',
                        desc: 'Lorem ipsum dolor sit amet, consectetuer adipiscing elit, sed diam nonummy nibh euismod ',
                        onTap: (){
                          Navigator.of(context).push(MaterialPageRoute(builder: (context){
                            return LecteurPlayerReplayPage();
                          }));
                        },

                      ),
                    );
                  },
                  childCount: 10??0,
                ),
              )*/
              /*SliverToBoxAdapter(
                child: GridView.builder(
                  shrinkWrap: true,
                  gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                      mainAxisExtent: 200,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 14,
                      childAspectRatio: 14 / 16,
                      crossAxisCount: 2),
                  itemBuilder: (context, i) {
                    return GridListCompetitionPage();
                  },
                  itemCount: 20,
                ),
              ),*/

             /* SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    mainAxisExtent: 200,
                    mainAxisSpacing: 4,
                    crossAxisSpacing: 14,
                    childAspectRatio: 14 / 10,
                    crossAxisCount: 2),
                delegate: SliverChildBuilderDelegate(
                  (BuildContext context, int index) {
                    final competition = competitionController.competitionList[index];
                    // Remplacez ce widget par le contenu que vous souhaitez afficher dans chaque cellule de la grille
                    return Obx(() {
                      if(competitionController.competitionList.isEmpty){
                        return Center(child: CircularProgressIndicator(),);
                      }else{
                        return GridListCompetitionPage(
                          name: competition.name??'',
                          onTap: (){

                          },

                        );
                      }
                    });
                  },
                  childCount: competitionController.competitionList.length ?? 0, // Nombre total d'éléments dans la grille
                ),
              )*/
             SliverToBoxAdapter(
                child: concour(),
              )
            ],
          ),
        ),
      ),
    );
  }
  Widget competion(){
    return Obx(() {
      if (languageController.competitionList.isEmpty) {
        return Center(
          child: CircularProgressIndicator(), // Afficher un indicateur de chargement tant que la liste est vide.
        );
      } else {
        return GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              mainAxisExtent: 200,
              mainAxisSpacing: 4,
              crossAxisSpacing: 14,
              childAspectRatio: 14 / 10,
              crossAxisCount: 2
          ),
          itemCount: languageController.competitionList.length,
          itemBuilder: (context, index) {
            final competition = languageController.competitionList[index];
            return GestureDetector(
              onTap: (){

                languageController.selectedCompetitionName.value = competition.name ?? '';
                languageController.selectedCompetitionDescription.value = competition.desc ?? '';
                languageController.selectedIdConcour.value = competition.id.toString() ?? '';


                Navigator.push(context, MaterialPageRoute(builder: (context){
                  return DetailsCompetitionPage();
                }));
                log(" -------- ${languageController.concoursList[0].etat} --------");
                languageController.fetchConcours(competition.id.toString()??'');

              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25.0, vertical: 20),
                child: Container(
                  width: MediaQuery.of(context).size.width/2,
                  height: 211,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x194991FD),
                        blurRadius: 40,
                        offset: Offset(0, 12),
                        spreadRadius: 20,
                      )
                    ],
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Row(
                          children: [
                            Expanded(
                              child: Container(
                                width: 366,
                                height: 100,
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  // Aligner le texte à gauche
                                  child: Text(
                                    competition.name??'',
                                    style: TextStyle(
                                        fontSize: 20,
                                        fontFamily: 'openSans',
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF0A2751),
                                        height: 0
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.only(bottom: 50, right: 12),
                              child: SizedBox(
                                width: 40,
                                height: 20,
                                child: Image.asset('assets/images/flech.png'),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 170.0),
                            child: Row(
                              children: [
                                Container(
                                  width: 30,
                                  height: 40,
                                  child: Icon(Icons.calendar_month, color: Color(0xff0A2752)),
                                  alignment: Alignment.center,
                                ),
                                Container(
                                  width: 80,
                                  height: 40,
                                  child: Text(competition.date??'', style: TextStyle(color: Color(0xff0A2752))),
                                  alignment: Alignment.center,
                                ),
                                Container(
                                  width: 30,
                                  height: 40,
                                  /*child: Icon(Icons.access_time_rounded, color: Color(0xff0A2752))*/
                                  alignment: Alignment.center,
                                ),
                                Container(
                                    width: 80,
                                    height: 40,
                                    alignment: Alignment.center,
                                    /*child: Text('16:45min', style: TextStyle(color: Color(0xff0A2752)),)*/
                                ),
                              ],
                            ),
                          ),
                           SizedBox(
                            width: 100,
                          ),
                          /*Row(

                            children: [
                              Container(
                                width: 77,
                                height: 30,
                                color: Color(0xff138017),
                                child: Center(
                                  child: Text(
                                    "Ouvert",
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                              ),
                            ],
                          ),*/
                        ],
                      )

                    ],
                  ),
                ),
              ),
            );
          },
        );
      }
    });
  }
  Widget concour(){
    return Obx(() {
      if (languageController.concoursList.isEmpty) {
        //languageController.fetchConcours(competitionController.selectedID.toString()??'');
        //competitionController.fetchCompetitions();
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 80),
          child: Center(
            child: CircularProgressIndicator(), // Afficher un indicateur de chargement tant que la liste est vide.
          ),
        );
      } else {
        return GridView.builder(
          // La grille prend la hauteur de son contenu : tous les concours
          // sont visibles et défilent avec la page.
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              mainAxisExtent: 200,
              mainAxisSpacing: 4,
              crossAxisSpacing: 14,
              childAspectRatio: 14 / 10,
              crossAxisCount: Responsive.isPhone(context) ? 1 : 2
          ),
          itemCount: languageController.concoursList.length,
          itemBuilder: (context, index) {
            Orientation deviceOrientation = MediaQuery.of(context).orientation;
            final concours = languageController.concoursList[index];
            return GestureDetector(
              onTap: (){
                log("------etat cours${concours.etat} ");

                if(type =='jury'){
                  if(concours.etat =='ouvert'){
                    log("--------------------- ${languageController.idCandidatEncours.value=languageController.candidatListEncours[0].id?? 0}------------------");
                    languageController.idCandidatEncours.value=languageController.candidatListEncours[0].id??0;
                    languageController.nomCandidatEncours.value=languageController.candidatListEncours[0].firstname.toString()??'';
                    languageController.prenomCandidatEncours.value=languageController.candidatListEncours[0].lastname.toString()??'';
                    languageController.desCandidatEncours.value=languageController.candidatListEncours[0].desc.toString()??'';
                    languageController.ageCandidatEncours.value=languageController.candidatListEncours[0].dateNaiss.toString()??'';
                    languageController.numeroCandidatEncours.value=languageController.candidatListEncours[0].numeroParticipation.toString()??'';
                    languageController.imageCandidatEncours.value=languageController.candidatListEncours[0].image.toString()??'';
                    languageController.paysCandidatEncours.value=languageController.candidatListEncours[0].pays.toString()??'';
                    languageController.riwayaCandidatEncours.value=languageController.candidatListEncours[0].riwaya.toString()??'';
                    languageController.statusPartiEncours.value=languageController.candidatListEncours[0].statusParticipation.toString()??'';
                    languageController.questionsListEncours.value = languageController.candidatListEncours[0].listQuestion ?? [];
                    Navigator.push(context, MaterialPageRoute(builder: (context){
                      return LiveConcourPage();
                    }));
                  }else{
                    Navigator.push(context, MaterialPageRoute(builder: (context){
                      return DetailsCompetitionPage();
                    }));
                  }
                  languageController.selectedCompetitionName.value = competitionController.competitionList[0].name?? '';
                  languageController.selectedCompetitionDescription.value =competitionController.competitionList[0].desc ?? '';
                  languageController.selectedStatus.value=concours.etat??'';
                  log("------etat cours${concours.etat} ");
                  languageController.fetchConcours(concours.id.toString()??'');
                  languageController.fetchListCandidats(concours.id.toString()??'');
                  //languageController.fetchListQuestions(concours.id.toString()??'');
                }else{

                  log("--------------------- ${languageController.candidatListEncours}------------------");
                  languageController.idCandidatEncours.value=languageController.candidatListEncours[0].id??0;
                  languageController.nomCandidatEncours.value=languageController.candidatListEncours[0].firstname.toString()??'';
                  languageController.prenomCandidatEncours.value=languageController.candidatListEncours[0].lastname.toString()??'';
                  languageController.desCandidatEncours.value=languageController.candidatListEncours[0].desc.toString()??'';
                  languageController.ageCandidatEncours.value=languageController.candidatListEncours[0].dateNaiss.toString()??'';
                  languageController.numeroCandidatEncours.value=languageController.candidatListEncours[0].numeroParticipation.toString()??'';
                  languageController.imageCandidatEncours.value=languageController.candidatListEncours[0].image.toString()??'';
                  languageController.paysCandidatEncours.value=languageController.candidatListEncours[0].pays.toString()??'';
                  languageController.riwayaCandidatEncours.value=languageController.candidatListEncours[0].riwaya.toString()??'';
                  languageController.statusPartiEncours.value=languageController.candidatListEncours[0].statusParticipation.toString()??'';
                  languageController.questionsListEncours.value = languageController.candidatListEncours[0].listQuestion ?? [];
                  Navigator.push(context, MaterialPageRoute(builder: (context){
                    return CommencerCompetitionCandidat();
                  }));
                }
              },
              child: Padding(
                padding:  EdgeInsets.symmetric(horizontal: deviceOrientation==Orientation.landscape? 25.0: (Responsive.isPhone(context) ? 12 : 0), vertical: 20),
                child: Container(
                  width: 489,
                  height: 211,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x194991FD),
                        blurRadius: 40,
                        offset: Offset(0, 12),
                        spreadRadius: 20,
                      )
                    ],
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                width: 366,
                                height: 100,
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  // Aligner le texte à gauche
                                  child: Text(
                                    concours.name??'',
                                    style: TextStyle(
                                        fontSize: 20,
                                        fontFamily: 'openSans',
                                        fontWeight: FontWeight.w600,
                                        color: kAppBarColor,
                                        height: 0
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.only(bottom: 50, right: 12),
                              child: SizedBox(
                                width: 40,
                                height: 20,
                                child: Image.asset('assets/images/flech.png'),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Flexible(
                              child: Padding(
                              padding:  EdgeInsets.only(right: deviceOrientation==Orientation.landscape? 20.0 :0),
                              child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                children: [
                                  Container(
                                    width: 30,
                                    height: 40,
                                    child: Icon(Icons.calendar_month, color: kAppBarColor),
                                    alignment: Alignment.center,
                                  ),
                                  Container(
                                    width: (deviceOrientation==Orientation.landscape || Responsive.isPhone(context))?90:80,
                                    height: 40,
                                    child: Text(concours.startAt??'', style: TextStyle(color: kAppBarColor)),
                                    alignment: Alignment.center,
                                  ),
                                  SizedBox(
                                    width: 5,
                                  ),
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                        color: kEncoursColor,
                                        borderRadius: BorderRadius.circular(10)),
                                  ),
                                  SizedBox(
                                    width: 5,
                                  ),
                                  Container(
                                      width: 90,
                                      height: 40,
                                      alignment: Alignment.center,
                                      child: Text(concours.endAt??'', style: TextStyle(color: kAppBarColor),)
                                  ),
                                ],
                              ),
                              ),
                            ),
                            ),
                            SizedBox(
                              width: 10,
                            ),
                            Row(

                              children: [
                                /*Container(
                                  width: 77,
                                  height: 30,
                                  color: Color(0xff138017),
                                  child: Center(
                                    child: Text(
                                      "Ouvert",
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ),
                                ),*/
                                Container(
                                  width: 77,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(5),
                                    color: (() {
                                      if (concours.etat == 'fermé') {
                                        return Color(0xffC52400); // Couleur pour "fermé"
                                      } else if (concours.etat == 'ouvert') {
                                        return Color(0xff138017); // Couleur pour "ouvert"
                                      } else if (concours.etat == 'avenir') {
                                        return Color(0xffF68721); // Remplacez par la couleur pour "avenir"
                                      } else {
                                        return Colors.transparent; // Couleur par défaut si aucune condition n'est satisfaite
                                      }
                                    })(),
                                  ),
                                  child: Center(
                                    child: Text(
                                      concours.etat ?? '',
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ),
                                )
                              ],
                            ),
                          ],
                        ),
                      )

                    ],
                  ),
                ),
              ),
            );
          },
        );
      }
    });
  }
}
/*appBar: AppBar(
        backgroundColor: kAppBarColor,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            width: 30,
            height: 40,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/menu.png')
              )
            ),
          ),

        ),
        title: Text('listCandidat'.tr),
        actions: [

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0,vertical: 8),
            child: Container(
              width: 160,
              height: 50,
              decoration: BoxDecoration(
                color: kCloseColor,
                borderRadius: BorderRadius.circular(5)
              ),
              child: Center(child: Text('clotureConcour'.tr,style: TextStyle(fontSize: 14),)),
            ),
          )
        ],
      ),*/