import 'dart:developer';

import 'package:competition_prix/pages/export_pages.dart';
import 'package:competition_prix/utilis/colors.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';
import '../controller/competition_controller.dart';
import '../controller/language_controller.dart';
import '../services/export_services.dart';
import '../model/export_models.dart';
import '../utilis/constants.dart';
class DrawerPage extends StatefulWidget {
  const DrawerPage({Key? key}) : super(key: key);

  @override
  State<DrawerPage> createState() => _DrawerPageState();
}

class _DrawerPageState extends State<DrawerPage> {
  final CompetitionController competitionController = Get.find();
  final LanguageController languageController = Get.find();
  ApiService apiService =ApiService();
  String firsname='';
  String lastname='';
  String username='';
  String image='';

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getInfo();
  }
  getInfo() async {
    final firstName = await apiService.getFirstName();
    final lastName = await apiService.getLastName();
    final userName = await apiService.getUserName();
    final imag = await apiService.getImage();
    setState(() {
      firsname =firstName!;
      lastname= lastName!;
      username = userName!;
      image = imag!;

    });
  }
  @override
  Widget build(BuildContext context) {
    log("================= Username: $username Prenom: $firsname Nom: $lastname image: $image =================");
    return  Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
           DrawerHeader(
            decoration: const BoxDecoration(
              color: kBackgoundColor,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 60,
                    width: 60,
                    child: CircleAvatar(
                      child: ClipOval(
                        child: UtilitiesClass.buildCachedNetworkImage(image ?? '', 70, 70),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 5,
                  ),
                  Row(
                    children: [
                      Text("${firsname??''}",style: TextStyle(color: Colors.white,fontSize: 18),),
                      SizedBox(width: 8,),
                      Text("${lastname??''}",style: TextStyle(color: Colors.white,fontSize: 18)),
                    ],
                  ),
                  SizedBox(height: 8,),
                  Text("${username??''}",style: TextStyle(fontSize: 14,color: Colors.white,fontWeight: FontWeight.w400),)

                ],
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home,color: kBackgoundColor,),
            title: Text('lesAcueil'.tr,style: TextStyle(color: kBackgoundColor,fontSize: 18,fontFamily: 'openSans'),),
            onTap: () {
             Navigator.push(context, MaterialPageRoute(builder: (context){
               return HomePage();
             }));
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings, color: kBackgoundColor),
            title: Text('lesParametre'.tr, style: TextStyle(color: kBackgoundColor,fontSize: 18,fontFamily: 'openSans')),
            onTap: () {
              showModalBottomSheet(
                context: context,
                builder: (context) {
                  return StatefulBuilder(
                    builder: (context, setState) {
                      return Container(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [

                            GetBuilder<LanguageController>(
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
                                return DropdownButtonHideUnderline(
                                  child:  Row(
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                                        child: Text(
                                          'lesLaangues'.tr , // Affiche le nom de la langue sélectionnée
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.black,
                                          ),
                                        ),
                                      ),
                                      Flexible(child: DropdownButton<CodeLanguageModel>(
                                        isExpanded: true,
                                        value: controller.languageModel.contains(selectedLanguageModel) ? selectedLanguageModel : null,
                                        onChanged: (CodeLanguageModel? value) {
                                          // Mettez à jour la langue sélectionnée
                                          if (value != null) {
                                            controller.changeLanguage(value.code!);
                                          }
                                          competitionController.fetchCompetitions();
                                          languageController.fetchConcours(competitionController.competitionList[0].id.toString()??'');
                                        },
                                        dropdownColor: Colors.white,
                                        underline: SizedBox.shrink(),
                                        icon: RotatedBox(
                                          quarterTurns: 3,
                                          child: Icon(Icons.arrow_back_ios, size: 15, color: kBackgoundColor),
                                        ),
                                        style: TextStyle(color: kBackgoundColor),
                                        items: controller.languageModel
                                            .map((language) => DropdownMenuItem<CodeLanguageModel>(
                                          value: language,
                                          child: Text(language.name!.toUpperCase(), overflow: TextOverflow.ellipsis), // Affiche le nom de la langue
                                        ))
                                            .toList(),
                                      )),
                                    ],
                                  ),
                                );
                              },
                            )
                          ],
                        ),
                      );
                    },
                  );
                },
              );
            },
          ),

          // Ajoutez d'autres éléments du menu ici.
          // Ligne de séparation
          SizedBox(height: 150,),
          ListTile(

            leading: Icon(Icons.logout,color: kBackgoundColor),
            title: Text('lesLogout'.tr,style: TextStyle(color: kBackgoundColor,fontSize: 18,fontFamily: 'openSans')),
            onTap: () {
              showDialog(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    scrollable: true,
                    title: Text('lesConfirmation'.tr),
                    content: Text('lesMessages'.tr),
                    actions: <Widget>[
                      TextButton(
                        child: Text('lesAnnulation'.tr,style: TextStyle(color: kEncoursColor)),
                        onPressed: () {
                          Navigator.of(context).pop(); // Ferme la boîte de dialogue
                        },
                      ),
                      TextButton(
                        child: Text('lesLogout'.tr,style: TextStyle(color: kEncoursColor)),
                        onPressed: () {
                          final ApiService authService = ApiService();
                          authService.logout();
                          Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context) {
                            return LoginPage();
                          }));
                          //Navigator.of(context).pop(); // Ferme la boîte de dialogue
                        },
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
