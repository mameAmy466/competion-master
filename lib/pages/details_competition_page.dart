import 'dart:developer';

import 'package:competition_prix/services/export_services.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../utilis/export_utilis.dart';
import '../widgets/export_widgets.dart';
import '../pages/export_pages.dart';
import '../controller/export_controller.dart';
import 'commencer_commpetion_candidat.dart';
import 'live_concour_page.dart';
class DetailsCompetitionPage extends StatefulWidget {

  DetailsCompetitionPage({Key? key,}) : super(key: key);

  @override
  State<DetailsCompetitionPage> createState() => _DetailsCompetitionPageState();
}

class _DetailsCompetitionPageState extends State<DetailsCompetitionPage> {
  final languageController = Get.put(LanguageController());
  ApiService apiService = ApiService();
  String? isPresidentJury;
  Color? color;
  String titre='';
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    languageController.loadSelectedLanguage();
    languageController.fetchConcours(languageController.selectedIdConcour.toString()??'');
    apiService.getIsPresidenJury();
    getPresident();
    //getStatusConcour();
    /*Responsive.setOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);*/
  }
  getPresident()async{

    String? status;
    status = await apiService.getIsPresidenJury();
    setState(()  {
      isPresidentJury =status;
    });

  }


  @override
  void dispose() {
    super.dispose();

    Responsive.setOrientations([DeviceOrientation.landscapeRight]);
  }


  @override
  Widget build(BuildContext context) {
    log("status : ${languageController.selectedIdConcour}");
    Orientation deviceOrientation = MediaQuery.of(context).orientation;

    log(" President Jury : $isPresidentJury");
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
          return Text(languageController.selectedCompetitionName.toString()??'',style: TextStyle(fontWeight: FontWeight.w400,fontFamily: 'openSans',fontSize: 20,letterSpacing: 1,color: Colors.white),);
        }),
        actions: [

         /* languageController.selectedStatus=='fermé'
              ?SizedBox.shrink()
              : GestureDetector(
            onTap: (){
              Navigator.of(context).push(MaterialPageRoute(builder: (context){
                return CommencerCompetitionCandidat();
              }));
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10.0,vertical: 20),
              child: Container(
                width: 81,
                height: 38,
                decoration: BoxDecoration(
                    color: kCloseColor,
                    borderRadius: BorderRadius.circular(5)
                ),
                child: Center(child: Text('lesLive'.tr,style: TextStyle(fontSize: 12,fontWeight: FontWeight.w700,fontFamily: 'openSans'),)),
              ),
            ),
          ),*/
          /*isPresidentJury=='1'?
        languageController.selectedStatus=='fermé'
            ? GestureDetector(
          onTap: (){
            *//*Navigator.of(context).push(MaterialPageRoute(builder: (context){
              return CommencerCompetitionCandidat();
            }));*//*

          },
              child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10.0,vertical: 20),
              child: Container(
                width: 160,
                height: 50,
                decoration: BoxDecoration(
                    color: kEncoursColor,
                    borderRadius: BorderRadius.circular(5)
                ),
                child: Center(child: Text('lesStatus'.tr,style: TextStyle(fontSize: 12,fontWeight: FontWeight.w700,fontFamily: 'openSans'),)),
              ),
          ),
            )
            : Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0,vertical: 20),
          child: Container(
            width: 160,
            height: 50,
            decoration: BoxDecoration(
                color: kCloseColor,
                borderRadius: BorderRadius.circular(5)
            ),
            child: Center(child: Text('clotureConcour'.tr,style: TextStyle(fontSize: 12,fontWeight: FontWeight.w700,fontFamily: 'openSans'),)),
          ),
        )
            : SizedBox.shrink(),*/
        ],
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
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0,vertical: 15),
                child: SizedBox(
                  child: Obx((){
                    return Text(languageController.selectedCompetitionName.toString()??'',style: TextStyle(color: kAppBarColor,fontWeight: FontWeight.w700,fontFamily: 'openSans',fontSize: 18),);
                  }),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16,vertical: 10), // Espace intérieur

                child: Obx((){
                  return Text(
                    languageController.selectedCompetitionDescription.toString()??'',
                    style: TextStyle(color: kAppBarColor,fontWeight: FontWeight.w400,fontFamily: 'openSans',fontSize: 16),
                  );
                }),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 30,
                          height: 40,
                          child: Icon(Icons.calendar_month, color: kAppBarColor),
                          alignment: Alignment.center,
                        ),
                        SizedBox(
                          width: 6,
                        ),
                        Container(
                          width: 90,
                          height: 40,
                          child: Text(languageController.concoursList[0].startAt??'', style: TextStyle(color: kAppBarColor)),
                          alignment: Alignment.center,
                        ),
                        SizedBox(
                          width: 6,
                        ),
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: kEncoursColor,
                            borderRadius: BorderRadius.circular(10)
                          ),
                        ),
                        SizedBox(
                          width: 6,
                        ),
                       /* Container(
                          width: 30,
                          height: 40,
                          child: Icon(Icons.access_time_rounded, color: Color(0xff0A2752)),
                          alignment: Alignment.center,
                        ),*/
                        Container(
                            width: 100,
                            height: 40,
                            alignment: Alignment.center,
                            child: Text(languageController.concoursList[0].endAt??'', style: TextStyle(color: kAppBarColor),

                            )
                        ),
                        SizedBox(
                          width: 6,
                        ),
                      ],
                    ),
                    deviceOrientation==Orientation.portrait
                        ? SizedBox.shrink()
                        : SizedBox(
                      width: 0,
                    ),

                    Row(

                      children: [
                        /*languageController.concoursList[0].status=='fermé'?
                        Container(
                          width: 77,
                          height: 30,
                          decoration: BoxDecoration(
                              color: Color(0xffC52400),
                              borderRadius: BorderRadius.circular(5)
                          ),
                          child: Center(
                            child: Text(
                              languageController.concoursList[0].status??'',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ):
                        Container(
                          width: 77,
                          height: 30,
                          decoration: BoxDecoration(
                              color: Color(0xff138017),
                              borderRadius: BorderRadius.circular(5)
                          ),
                          child: Center(
                            child: Text(
                              languageController.concoursList[0].status??'',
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
                                return Color(0xFF138017); // Couleur pour "ouvert"
                              } else if (languageController.concoursList[0].etat == 'avenir') {
                                return Color(0xffF68721); // Remplacez par la couleur pour "avenir"
                              } else {
                                return Colors.grey; // Couleur par défaut si aucune condition n'est satisfaite
                              }
                            })(),
                          ),
                          child: Center(
                            child: Text(
                              languageController.concoursList[0].etat ?? '',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),

                      ],
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0,vertical: 10),
                child: Text('listCandidat'.tr,style: TextStyle(color: kAppBarColor,fontWeight: FontWeight.w400,fontFamily: 'openSans',fontSize: 20),),
              ),
            ),
          SliverToBoxAdapter(
            child: candidatList(),
          ),
            /*SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  mainAxisExtent: 200,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 14,
                  childAspectRatio: 14 / 16,
                  crossAxisCount: 2),
              delegate: SliverChildBuilderDelegate(
                    (BuildContext context, int index) {

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0,vertical: 5),
                    child: ListViewHorizontal(
                      imageUrl: '',
                      colors: kCardColor,
                      status: true,
                      title: 'Cheikh Hamidou Dieng - SENEGAL',
                      desc: 'Lorem ipsum dolor sit amet, consectetuer adipiscing elit, sed diam nonummy nibh euismod ',
                      onTap: (){
                        Navigator.of(context).push(MaterialPageRoute(builder: (context){
                          return CommencerCompetitionCandidat();
                        }));
                      },

                    ),
                  );
                },
                childCount: 8 ?? 0, // Nombre total d'éléments dans la grille
              ),
            )*/
          ],
        ),
      ),
    );
  }
  Widget candidatList(){
    return Obx(() {
      if (languageController.candidatList.isEmpty) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 80),
          child: Center(
            child: CircularProgressIndicator(), // Afficher un indicateur de chargement tant que la liste est vide.
          ),
        );
      } else {
        final bool isPhone = Responsive.isPhone(context);
        return GridView.builder(
          // La grille prend la hauteur de son contenu : tous les candidats
          // sont visibles et défilent avec la page.
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              mainAxisExtent: isPhone ? 150 : 200,
              mainAxisSpacing: 4,
              crossAxisSpacing: 14,
              childAspectRatio: 14 / 10,
              crossAxisCount: isPhone ? 1 : 2
          ),
          itemCount: languageController.candidatList.length,
          itemBuilder: (context, index) {
            Orientation deviceOrientation = MediaQuery.of(context).orientation;
            final candidat = languageController.candidatList[index];
            //log('${candidat.lastname}');
            if(candidat.statusParticipation =='upcoming'){
              color=Color(0xFF138017);
              titre='upcoming';
            }else if(candidat.statusParticipation =='next'){
              color =Colors.amber;
              titre='next';
            }else if(candidat.statusParticipation =='progress'){
              color =Colors.red;
              titre='progress';

            }else{

            }
            return GestureDetector(
              onTap: (){
                languageController.idCandidat.value=candidat.id.toString()??'';
                languageController.nomCandidat.value=candidat.firstname.toString()??'';
                languageController.prenomCandidat.value=candidat.lastname.toString()??'';
                languageController.desCandidat.value=candidat.desc.toString()??'';
                languageController.ageCandidat.value=candidat.dateNaiss.toString()??'';
                languageController.numeroCandidat.value=candidat.numeroParticipation.toString()??'';
                languageController.imageCandidat.value=candidat.image.toString()??'';
                languageController.paysCandidat.value=candidat.pays.toString()??'';
                languageController.riwayaCandidat.value=candidat.riwaya.toString()??'';
                languageController.statusParti.value=candidat.statusParticipation.toString()??'';
                languageController.questionsList.value = languageController.candidatList[index].listQuestions ?? [];
                //log("========== numero pages ${languageController.candidatList[index].listQuestions![0].numeroPage}==========");


              },
              child: deviceOrientation==Orientation.landscape
                  ? Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 25),
                child: Container(
                   // Augmentez la largeur selon vos besoins
                  height: 80,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x194991FD),
                        blurRadius: 40,
                        offset: Offset(0, 12),
                        spreadRadius: 20,
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Stack(
                          children: [
                            SizedBox(
                              width: 70,
                              child: CircleAvatar(
                                radius: 50, // Ajustez le rayon en fonction de vos besoins
                                backgroundColor: Colors.transparent, // Fond transparent pour que l'image soit visible
                                child: ClipOval(
                                  child: UtilitiesClass.buildCachedNetworkImage(candidat.image ?? '', 70, 70),
                                ),
                              ),
                            ),

                          ],
                        ),
                      ),

                      SizedBox(
                        width: 294,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                 ' ${candidat.firstname}  ${candidat.lastname} - '  ?? '',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 18,
                                    fontFamily: 'openSans',
                                    color: kAppBarColor,
                                  ),
                                  textAlign: TextAlign.justify,
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                                ),
                                Text(
                                 '${candidat.pays}'  ?? '',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w400,
                                    fontSize: 15,
                                    fontFamily: 'openSans',
                                    color: kAppBarColor,
                                  ),
                                  textAlign: TextAlign.justify,
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 2,
                                ),
                              ],
                            ),
                            const SizedBox(height: 5,),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 5.0),
                              child: Text(
                                candidat.desc ?? '',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w400,
                                  fontSize: 13,
                                  fontFamily: 'openSans',
                                  color: kAppBarColor,
                                ),
                                textAlign: TextAlign.start,
                                overflow: TextOverflow.ellipsis,
                                maxLines: 2,
                              ),
                            ),
                          ],
                        ),
                      ),
                       /*const SizedBox(width: 20),*/

                      /*Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 15.0,),
                        child: Container(
                          width: 60,
                          height: 30,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Center(
                            child: Text(
                              '$titre',
                              style: TextStyle(color: Colors.white, fontSize: 12),
                            ),
                          ),
                        ),
                      ),*/
                    ],
                  ),
                ),
              )
                  : Padding(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: isPhone ? 15 : 25),
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.8, // Augmentez la largeur selon vos besoins
                  height: 80,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x194991FD),
                        blurRadius: 40,
                        offset: Offset(0, 12),
                        spreadRadius: 20,
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: SizedBox(
                          width: isPhone ? 72 : 108,
                          child: CircleAvatar(
                            radius: isPhone ? 36 : 50, // Ajustez le rayon en fonction de vos besoins
                            backgroundColor: Colors.transparent, // Fond transparent pour que l'image soit visible
                            child: ClipOval(
                              child: UtilitiesClass.buildCachedNetworkImage(candidat.image ?? '', isPhone ? 72 : 100, isPhone ? 72 : 100),
                            ),
                          ),
                        ),
                      ),

                      Flexible(
                        child: SizedBox(
                          width: 330,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Flex(
                                // Téléphone : nom puis pays l'un sous l'autre.
                                direction: isPhone ? Axis.vertical : Axis.horizontal,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(
                                    fit: isPhone ? FlexFit.loose : FlexFit.tight,
                                    child: Text(
                                      isPhone ? '${candidat.firstname} ${candidat.lastname}' : ' ${candidat.firstname}  ${candidat.lastname} - ',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 18,
                                        fontFamily: 'openSans',
                                        color: kAppBarColor,
                                      ),
                                      textAlign: TextAlign.justify,
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                    ),
                                  ),
                                  Flexible(
                                    fit: isPhone ? FlexFit.loose : FlexFit.tight,
                                    child: Text(
                                      '${candidat.pays}'  ?? '',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w400,
                                        fontSize: 15,
                                        fontFamily: 'openSans',
                                        color: kAppBarColor,
                                      ),
                                      textAlign: TextAlign.justify,
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: isPhone ? 1 : 2,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 5,),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 5.0),
                                  child: Text(
                                    candidat.desc ?? '',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w400,
                                      fontSize: 13,
                                      fontFamily: 'openSans',
                                      color: kAppBarColor,
                                    ),
                                    textAlign: TextAlign.start,
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 2,
                                  ),
                                ),
                              ),

                            ],
                          ),
                        ),
                      ),
                      /*const SizedBox(width: 20),*/

                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: isPhone ? 8.0 : 15.0,),
                        child: Container(
                          width: isPhone ? 70 : 60,
                          height: 30,
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                '$titre',
                                style: TextStyle(color: Colors.white, fontSize: 12),
                              ),
                            ),
                          ),
                        ),
                      ),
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
