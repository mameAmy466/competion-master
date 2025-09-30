import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import '../controller/export_controller.dart';
import '../utilis/colors.dart';
class ListeDesConcoursPage extends StatefulWidget {
  const ListeDesConcoursPage({Key? key}) : super(key: key);

  @override
  State<ListeDesConcoursPage> createState() => _ListeDesConcoursState();
}

class _ListeDesConcoursState extends State<ListeDesConcoursPage> {
  bool status = false;

  var scaffold = GlobalKey<ScaffoldState>();
  final CompetitionController competitionController = Get.find();
  final LanguageController languageController = Get.find();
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

  }

  @override
  Widget build(BuildContext context) {
   // languageController.fetchCompetitions();
    log('concours name ${ languageController.selectedCompetitionName.toString()}');
    Orientation deviceOrientation = MediaQuery.of(context).orientation;
    return Scaffold(
      key: scaffold,
      appBar: AppBar(
        backgroundColor: kAppBarColor,

        title: Text(languageController.selectedCompetitionName.toString()),

      ),

      body: Container(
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
              child: Container(
                height: 200,
                child: competion(),
              ),
            )
          ],
        ),
      ),
    );
  }
  Widget competion(){
    return Obx(() {
      if (languageController.concoursList.isEmpty) {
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
          itemCount: languageController.concoursList.length,
          itemBuilder: (context, index) {
            final concours = languageController.concoursList[index];
            return GestureDetector(
              onTap: (){
                /*Navigator.push(context, MaterialPageRoute(builder: (context){
                  return DetailsCompetitionPage();
                }));*/
                languageController.fetchConcours(concours.id.toString()??'');
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25.0, vertical: 20),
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
                              child: Container(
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
                            padding: const EdgeInsets.only(right: 40.0),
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
                                  child: Text(concours.startAt??'', style: TextStyle(color: Color(0xff0A2752))),
                                  alignment: Alignment.center,
                                ),
                                SizedBox(
                                  width: 6,
                                ),
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                      color: Colors.blue,
                                      borderRadius: BorderRadius.circular(10)),
                                ),
                                SizedBox(
                                  width: 6,
                                ),
                                Container(
                                  width: 80,
                                  height: 40,
                                  alignment: Alignment.center,
                                  child: Text(concours.endAt??'', style: TextStyle(color: Color(0xff0A2752)),)
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            width: 100,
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
                                    if (languageController.concoursList[0].etat == 'fermé') {
                                      return Color(0xffC52400); // Couleur pour "fermé"
                                    } else if (languageController.concoursList[0].etat == 'ouvert') {
                                      return Color(0xff138017); // Couleur pour "ouvert"
                                    } else if (languageController.concoursList[0].etat == 'avenir') {
                                      return Color(0xffF68721); // Remplacez par la couleur pour "avenir"
                                    } else {
                                      return Colors.transparent; // Couleur par défaut si aucune condition n'est satisfaite
                                    }
                                  })(),
                                ),
                                child: Center(
                                  child: Text(
                                    languageController.concoursList[0].etat ?? '',
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                              )
                            ],
                          ),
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
}