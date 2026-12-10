import 'dart:async';
import 'dart:developer';

import 'package:competition_prix/pages/export_pages.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../utilis/responsive.dart';
import 'package:flutter/services.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import '../controller/competition_controller.dart';
import '../controller/language_controller.dart';
import '../controller/note_controller.dart';
import '../model/language_model.dart';
import '../utilis/colors.dart';
import '../utilis/constants.dart';
import '../services/export_services.dart';

class LiveConcourPage extends StatefulWidget {
  const LiveConcourPage({Key? key}) : super(key: key);

  @override
  State<LiveConcourPage> createState() => _LiveConcourPageState();
}

class _LiveConcourPageState extends State<LiveConcourPage> {
  LanguageController languageController = Get.put(LanguageController());
  final CompetitionController competitionController = Get.find();
  final NoteController noteController = Get.put(NoteController());
  late PDFViewController _pdfController ;
  ApiService apiService =ApiService();


  File? Pfile;
  bool isLoading = false;
  bool memorisationPopup = false;
  bool enttentPopup = false;
  bool voterCaandidatllerVisible = false;
  bool isCheckVisible = false;
  Color? color;
  String titre='';
  int? pages = 0;
  int currentPage = 0;
  int? indexPage = 0;
  var idJury;
  int idJuryAsInt =0;
  double notes=0;
  int nouvelIndex = 0;
  bool tampon = false;
  bool isNot = false;
  String getNumerp='';
  String getNumeroPage='';
  String umeroPagePDF='';
  int? currentQuestionNumber;
  bool statusLotEnAttente=false;
  String basename(url) {
    log("-------- $url");
    return url.split('/').last;
  }
  Future<void> loadPdf() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();


    var url ;
    if(languageController.candidatListEncours[0].mushaf=='coran'){
      url ='${languageController.concoursList[0].coran}';
      log("============= le coran1 actuel ${url}============");
    }else if(languageController.candidatListEncours[0].mushaf=='coran2'){
      url ='${languageController.concoursList[0].coran2}';
      log("============= le coran2 actuel ${url}============");
    }else if(languageController.candidatListEncours[0].mushaf=='coran3'){
      url ='${languageController.concoursList[0].coran3}';
      log("============= le coran3 actuel ${url}============");
    }else{
      url ='${languageController.concoursList[0].coran4}';
      log("============= le coran4 actuel ${url}============");
    }



    File? file = await DefaultCacheManager().getSingleFile(url);

    if (file == null || !await file.exists()) {
      // Le fichier n'est pas en cache, téléchargez-le
      final response = await http.get(Uri.parse(url));
      final bytes = response.bodyBytes;
      final filename = basename(url);
      final dir = await getApplicationDocumentsDirectory();
      file = File('${dir.path}/$filename');
      await file.writeAsBytes(bytes, flush: true);
    }

    // Stocker le chemin du PDF dans SharedPreferences
    prefs.setString('pdfPath', file.path);

    // Utiliser le fichier PDF nouvellement téléchargé pour l'affichage
    setState(() {
      Pfile = file;
      isLoading = false;
    });
  }



  void _goToPage(int page) async {
    if (_pdfController != null) {
      // Utilisez la méthode setPage du contrôleur PDFViewController
      bool? success = await _pdfController.setPage(page);

      if (success!) {
        print('Page définie avec succès sur $page');
        setState(() {
          currentPage = page;
        });
      } else {
        print('Échec de la définition de la page sur $page');
      }
    }
  }
  final List<Map<String, dynamic>> dataList = [
    {'image': 'assets/images/2.png', 'text': 'point1'.tr,'criter' : 'tajweed','note': '','message':'message1'.tr,'action':'tajweedhesit','taj':"taj".tr},
    {'image': 'assets/images/1.png', 'text': 'point2'.tr,'criter' : 'tajweed','note': '','message':'message2'.tr,'action':'tajweed','taj':"taj".tr},
    {'image': 'assets/images/3.png', 'text': 'point2'.tr,'criter' : 'memorisation','note': '','message':'message3'.tr,'action':'hesite','taj':"memo".tr},
    {'image': 'assets/images/4.png', 'text': 'point5'.tr,'criter' : 'memorisation','note': '','message':'message4'.tr,'action':'averti','taj':"memo".tr},
    {'image': 'assets/images/5.png', 'text': 'point5'.tr,'criter' : 'memorisation','note': '','message':'message5'.tr,'action':' voyelle','taj':"memo".tr},
    {'image': 'assets/images/6.png', 'text': 'point6'.tr,'criter' : 'memorisation','note': '','message':'message6'.tr,'action':'rectifie','taj':"memo".tr},
    // ... ajoutez d'autres entrées
  ];
  Timer? timer;
  Timer? timer2;
  Timer? timer3;
  bool _isLoading = false;
  bool conditionExecuted = false;
  bool executedQuestionSuivant = false;



  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    loadPdf();
    getIdJury();
    getNumero();
    //getPage();
    languageController.fetchClassementData();

    Responsive.setOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);


  }
  String _formatTwoDigits(int value) {
    return value.toString().padLeft(2, '0');
  }
  getIdJury() async {

      final id = await apiService.getIdJury();
      setState(() {
        idJury=id;
      });

      log(" --======== --- ---as int $idJuryAsInt");
      setState(() {
        idJuryAsInt = int.tryParse(id!)!;
      });
  }
  getNumero() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    print(" ------ --------numero -----------  -------${prefs.getString('numero')} ");

    final numero =await prefs.getString('numero');

    setState(() {
      getNumerp = numero!;
    });
    /*if (getNumerp != languageController.numeroCandidatEncours.toString()) {
      setState(() {
        tampon = false;
      });
    }*/
    //getPage();

    timer = Timer.periodic(Duration(seconds: 5), (timer) {

      languageController.fetchListCandidatsEnCours(1);
      languageController.fetchClassementData();
      getPage();
      _pdfController.setPage(currentQuestionNumber!);

      if(languageController.lotStatus.value ==true && isNot ==false){
        setState(() {
          voterCaandidatllerVisible = true;
        });
      }


      if(languageController.lotfinishcandidat.value == true &&  languageController.last.value==true && !conditionExecuted){

        setState(() {
          voterCaandidatllerVisible = true;
          // memorisationPopup=false;
          conditionExecuted = true;
        });


      if (getNumerp != languageController.numeroCandidatEncours.toString()) {
        setState(() {
          tampon = false;
          currentQuestionNumber=languageController.numeroQuestionEncours.value;
        });
        loadPdf();
      }


      }


    });



  }

  Future<void> getPage() async {
    log("je suis ici getPage");
    SharedPreferences prefs = await SharedPreferences.getInstance();

    final numeroPage = prefs.getInt('numeroPage');

    log(" -----------testgggggdghggg ${numeroPage} ------");

    if (numeroPage != currentQuestionNumber) {
      prefs.setInt('numeroPage', currentQuestionNumber!);
      log("--------------tammba ");

      setState(() {
        executedQuestionSuivant = true;
        languageController.statusAda.value = false;
      });

      log("before $executedQuestionSuivant");

      // Attendez 2 secondes avant de définir executedQuestionSuivant à false
      await Future.delayed(const Duration(seconds: 2));

      setState(() {
        executedQuestionSuivant = false;
      });

      log("after $executedQuestionSuivant");
    } else {
      log("--------------tammba2 ");
      log("exit $executedQuestionSuivant");
    }
  }


  void afficherPopup() {
    showDialog(

      context: context,
      // Assurez-vous d'avoir une référence à votre contexte
      builder: (BuildContext context) {
        return AlertDialog(
          scrollable: true,
          content: Text("attente".tr),
        );
      },
    );


  }

  /*void _startLoading() {
    setState(() {
      _isLoading = true;
    });

    Timer.periodic(Duration(seconds: 5), (timer) {
      if (timer.tick == 5) {
        setState(() {
          _isLoading = false;
        });
        Navigator.of(context).pop();
        Get.offAll(() => CongratulationPage());
      }
    });
  }*/


  @override
  void dispose() {
    super.dispose();
    timer?.cancel();
    timer2?.cancel();
    timer3?.cancel();
    Responsive.setOrientations([DeviceOrientation.landscapeRight]);
  }

  @override
  Widget build(BuildContext context) {
    WakelockPlus.enable();
    //log("---------- ${languageController.questionsListEncours[currentPage].numeroPage}");
    if(languageController.questionStatus.value==false){
      setState(() {
        statusLotEnAttente=true;
      });
      log("status ========= false");
    }else if(languageController.questionStatus.value==true){
      setState(() {
        statusLotEnAttente=false;
      });
      log("status ========= true");
    }

    log("Lot Status -------: ${languageController.lotStatus.value}");
    log("last candidat ------: ${languageController.lastCandidat.value}");
    log("last question ------: ${languageController.last.value}");
    log("lost status -------: ${languageController.lotStatus.value}");
    log("tampon-------: ${tampon}");
    if (languageController.lastCandidat.value == true && languageController.lotStatus.value == true && languageController.classementData.value?.status == true) {
      // Le candidat est le dernier à répondre à la question.
      // Le lot est ouvert.
      // Le classement est valide.
      // La question actuelle est la dernière.
      // Le tampon est actif.

      // Chargement en cours...
      setState(() {
        _isLoading = true;
      });
      log("Loading ${_isLoading}");

      // Démarrage d'un timer de 5 secondes
      timer2 = Timer.periodic(Duration(seconds: 5), (timer) {
        // Si le chargement est toujours en cours après 5 secondes...
        Get.offAll(() => CongratulationPage());
        timer.cancel();
        timer2?.cancel();
        timer3?.cancel();
      });
    }

    /* if(getNumeroPage == currentQuestionNumber){
      setState(() {
        executedQuestionSuivant = true;
      });
      log("---------------Numero page en cours1 ---------------- $getNumeroPage");
      // Démarrer le timer
    }else{
      setState(() {
        executedQuestionSuivant=false;
      });
      log("---------------Numero page en cours2 ---------------- $getNumeroPage");
    }*/
    log("-------- yaya ${currentQuestionNumber} --------");
    log("-------- mado  ${getNumeroPage} --------");



    DateTime now = DateTime.now();
    String dateStr = "${now.year}-${_formatTwoDigits(now.month)}-${_formatTwoDigits(now.day)} ${_formatTwoDigits(now.hour)}:${_formatTwoDigits(now.minute)}";

    DateTime date = DateTime.parse(dateStr);
    int timestamp = date.millisecondsSinceEpoch ~/ 1000;

    print(timestamp);
    if(languageController.statusPartiEncours =='upcoming'){
      color =Colors.red;
      titre='upcoming';
    }else if(languageController.statusPartiEncours =='next'){
      color =Colors.amber;
      titre='next';
    }else if(languageController.statusPartiEncours =='progress'){

      color=Color(0xFF138017);
      titre='progress';
    }
    //log(' id du jury $idJury+$timestamp ${languageController.idCouncour}');
    //languageController.envoyerDonneesDuction("$idJury+$timestamp", languageController.selectedIdConcour as int, languageController.idCandidatEncours as int, idJury, languageController.idQuestionEncours as int, 'memorisation', 0.5);
    //log("numero actuel ${languageController.questionsList[currentPage].numeroPage??0}");
    final bool isPhone = Responsive.isPhone(context);
    return Scaffold(

      body:  Column(
        children: [
          isPhone
              ? _buildPhoneHeader(context)
              : Container(
            height: 95,
            padding: EdgeInsets.symmetric(horizontal: 16),
            color: kAppBarColor,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back_ios,color: Colors.white,),
                      onPressed: (){
                        languageController.loadSelectedLanguage();
                        //competitionController.fetchCompetitions();
                        Navigator.of(context).pop();
                      },
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 39,
                          child: CircleAvatar(
                            child: ClipOval(
                              child: UtilitiesClass.buildCachedNetworkImage(languageController.imageCandidatEncours.toString() ?? '', 39, 39),
                            ),
                          ),
                        ),
                        Text('${languageController.numeroCandidatEncours.toString()??''} ',style: TextStyle(color: Colors.white,fontSize: 14,fontFamily: 'openSans',fontWeight: FontWeight.w700)),

                      ],
                    ),
                  ],
                ),
                SizedBox(width: 8,),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${languageController.nomCandidatEncours}  ${languageController.prenomCandidatEncours}',style: TextStyle(fontSize: 15,color: Colors.white,fontWeight: FontWeight.w700,fontFamily: 'openSans'),),
                    Text('${UtilitiesClass.calculerAgeFromString(languageController.ageCandidatEncours.toString()??'')} ans',style: TextStyle(color: Colors.white,fontSize: 14,fontFamily: 'openSans',fontWeight: FontWeight.w700)),
                  ],
                ),
                  Padding(
                  padding: const EdgeInsets.symmetric(vertical: 34.0,horizontal: 4),
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(8)
                    ),
                   ),
                ),


                    Row(

                      children: [
                        Container(
                          width: 40,
                          height: 30,
                          decoration: BoxDecoration(

                            image: DecorationImage(
                              image: NetworkImage('${languageController.flag.value}')
                            )
                          ),
                        ),
                        SizedBox(width: 7,),
                        Text(languageController.paysCandidatEncours.toString().replaceAll("République du ", "").replaceAll("République fédérale du", "").replaceAll("République de ", ""),
                            style: TextStyle(color: Colors.white,fontSize: 11,fontFamily: 'openSans',fontWeight: FontWeight.w700),
                          maxLines: 1, // Set the maximum number of lines
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),




                    Text('${languageController.riwayaCandidatEncours}',style: TextStyle(color: Colors.white,fontSize: 14,fontFamily: 'openSans',fontWeight: FontWeight.w700)),


                /*Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0),
                  child: IconButton(onPressed: () async {
                      await languageController.fetchListCandidatsEnCours(1);

                    }, icon: Icon(Icons.refresh,color: Colors.white,size: 30,))

                )*/

                /*Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20.0),
                  child: Container(
                    width: 15,
                    decoration: BoxDecoration(
                        color: kEncoursColor,
                        borderRadius: BorderRadius.circular(10)
                    ),
                    child: Center(
                      child: GetBuilder<LanguageController>(
                        builder: (controller) {
                          if (controller.selectedLanguage == null) {

                            controller.loadSelectedLanguage();
                          }

                          CodeLanguageModel? selectedLanguageModel;
                          if (controller.selectedLanguage != null) {
                            selectedLanguageModel = controller.languageModel.firstWhere(
                                  (language) => language.code == controller.selectedLanguage,
                              orElse: () => CodeLanguageModel(code: 'default', name: 'Langue par défaut'),
                            );
                          }

                          return Row(
                            children: [

                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 10.0),
                                child: DropdownButton<CodeLanguageModel>(
                                  alignment: Alignment.center,
                                  value: controller.languageModel.contains(selectedLanguageModel) ? selectedLanguageModel : null,

                                  onChanged: (CodeLanguageModel? value) {

                                    if (value != null) {
                                      controller.changeLanguage(value.code!);
                                    }
                                    competitionController.fetchCompetitions();
                                  },
                                  dropdownColor: kBackgoundColor,
                                  underline: SizedBox.shrink(),
                                  icon: RotatedBox(
                                    quarterTurns: 3,
                                    child: Icon(Icons.arrow_back_ios, size: 15, color: Colors.white),
                                  ),

                                  style: TextStyle(color: Colors.white),
                                  items: controller.languageModel
                                      .map((language) => DropdownMenuItem<CodeLanguageModel>(
                                    value: language,
                                    child: Text(language.name!.toUpperCase(),style: TextStyle(fontSize: 15),), // Affiche le nom de la langue
                                  ))
                                      .toList(),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                )*/
              ],
            ),
          ),
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [

                SizedBox(
                  width: MediaQuery.of(context).size.width,
                  height: MediaQuery.of(context).size.height,
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: SizedBox(
                          width: MediaQuery.of(context).size.width,
                          height: isPhone
                              ? _phonePdfHeight(context)
                              : MediaQuery.of(context).size.height-240,
                          child: isLoading
                              ? Center(child: CircularProgressIndicator())
                              : Center(
                            child: Stack(
                              children: [
                              Pfile != null && Pfile!.path != null?
                                Obx(() {
                                  if (currentQuestionNumber != languageController.numeroQuestionEncours.value) {
                                    // Mettez à jour la variable locale et le widget PDFView
                                    currentQuestionNumber = languageController.numeroQuestionEncours.value;
                                    return PDFView(
                                      filePath: Pfile?.path,
                                      defaultPage: currentQuestionNumber!,
                                      onRender: (pages) => setState(() => this.pages = pages),
                                      onViewCreated: (_pdfController) =>
                                          setState(() => this._pdfController = _pdfController),
                                      onPageChanged: (indexPage, _) {

                                        setState(() => this.indexPage = currentQuestionNumber);

                                      },
                                      swipeHorizontal: false,
                                    );
                                  } else {
                                    // Si le numéro de question n'a pas changé, retournez simplement le widget PDFView existant
                                    return PDFView(
                                      filePath: Pfile?.path,
                                      defaultPage: currentQuestionNumber!,
                                      onRender: (pages) => setState(() => this.pages = pages),
                                      onViewCreated: (_pdfController) =>
                                          setState(() => this._pdfController = _pdfController),
                                      onPageChanged: (indexPage, _) {
                                        print("---------() before ${this.indexPage}");

                                        if (indexPage != currentQuestionNumber) {
                                          Future.delayed(const Duration(seconds: 2), () {
                                            _pdfController.setPage(currentQuestionNumber!);

                                          });
                                        }
                                        /*if (umeroPagePDF  != languageController.numeroQuestionEncours.value) {
                                          log("--------------tammba ");
                                          setState(() {
                                            executedQuestionSuivant = true;
                                          });

                                          // Affichez le message pendant 5 secondes
                                          Timer(Duration(seconds: 5), () {
                                            setState(() {
                                              executedQuestionSuivant = false;
                                            });
                                          });
                                        }*/

                                        setState(() => this.indexPage = currentQuestionNumber);
                                        print("---------() ${this.indexPage}");
                                      },
                                      swipeHorizontal: false,
                                      // gestureRecognizers: false,
                                    );
                                  }
                                })
                                  :Center(child: CircularProgressIndicator(),),
                                Padding(
                                  padding: EdgeInsets.only(bottom: isPhone ? 8.0 : 30.0,right: isPhone ? 16 : 44),
                                  child: Align(
                                    alignment: Alignment.bottomRight,
                                      child: Text('${languageController.numeroQuestionEncours.value}/$pages',style: TextStyle(fontSize: 23),)
                                  ),
                                )
                              ],
                            ),
                          ),
                        ),
                      ),
                      isPhone
                          ? _buildPhoneActionBar(context, timestamp)
                          : Container(
                        width: MediaQuery.of(context).size.width,
                        padding: EdgeInsets.symmetric(horizontal: 4),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            //const SizedBox(width: 15,),
                             Container(
                              width: MediaQuery.of(context).size.width-130,

                              height: 110,

                              padding: EdgeInsets.only(top: 8, bottom: 4),
                              decoration: ShapeDecoration(
                                color: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                shadows: const [
                                  BoxShadow(
                                    color: Color(0x3F000000),
                                    blurRadius: 30,
                                    offset: Offset(0, 4),
                                    spreadRadius: 0,
                                  )
                                ],
                              ),
                             /* child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                children: [
                                  GestureDetector(
                                    onTap: (){
                                      languageController.envoyerDonneesDuction(
                                        "$idJury+$timestamp",
                                        languageController.idConcour.value,
                                        languageController.candidatIdEncour.value,  // Utilisez .value pour obtenir la valeur sous-jacente
                                        idJuryAsInt,
                                        languageController.idQuestionEncours.value,  // Utilisez .value pour obtenir la valeur sous-jacente
                                        'memorisation',
                                        0.5,
                                      );

                                    },
                                    child: SizedBox(
                                      width: 90.84,
                                      height: 100,
                                      child: Column(
                                        children: [
                                          Container(
                                            width: 90.84,
                                            height: 70,
                                            decoration: BoxDecoration(
                                                image: DecorationImage(
                                                    image: AssetImage('assets/images/1.png'),
                                                    fit: BoxFit.cover
                                                )
                                            ),
                                          ),
                                          SizedBox(
                                            height: 20,
                                            child: Text('-0,25 point'),
                                          )
                                        ],
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: (){
                                      setState(() {
                                        memorisationPopup =! memorisationPopup;
                                        voterCaandidatllerVisible=false;
                                      });
                                    },
                                    child: SizedBox(
                                      width: 90.84,
                                      height: 100,
                                      child: Column(
                                        children: [
                                          Container(
                                            width: 90.84,
                                            height: 70,
                                            decoration: BoxDecoration(
                                                image: DecorationImage(
                                                    image: AssetImage('assets/images/2.png'),
                                                    fit: BoxFit.cover
                                                )
                                            ),
                                          ),
                                          SizedBox(
                                            height: 20,
                                            child: Text('-0,5 point'),
                                          )
                                        ],
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 90.84,
                                    height: 100,
                                    child: Column(
                                      children: [
                                        Container(
                                          width: 90.84,
                                          height: 70,
                                          decoration: BoxDecoration(
                                              image: DecorationImage(
                                                  image: AssetImage('assets/images/3.png'),
                                                  fit: BoxFit.cover
                                              )
                                          ),
                                        ),
                                        SizedBox(
                                          height: 20,
                                          child: Text('-1 point'),
                                        )
                                      ],
                                    ),
                                  ),
                                  SizedBox(
                                    width: 90.84,
                                    height: 100,
                                    child: Column(
                                      children: [
                                        Container(
                                          width: 90.84,
                                          height: 70,
                                          decoration: BoxDecoration(
                                              image: DecorationImage(
                                                  image: AssetImage('assets/images/4.png'),
                                                  fit: BoxFit.cover
                                              )
                                          ),
                                        ),
                                        SizedBox(
                                          height: 20,
                                          child: Text('-1 point'),
                                        )
                                      ],
                                    ),
                                  ),
                                  SizedBox(
                                    width: 90.84,
                                    height: 100,
                                    child: Column(
                                      children: [
                                        Container(
                                          width: 90.84,
                                          height: 70,
                                          decoration: BoxDecoration(
                                              image: DecorationImage(
                                                  image: AssetImage('assets/images/5.png'),
                                                  fit: BoxFit.cover
                                              )
                                          ),
                                        ),
                                        SizedBox(
                                          height: 20,
                                          child: Text('-2 points'),
                                        )
                                      ],
                                    ),
                                  ),
                                ],
                              ),*/
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                children: [
                                  for (var item in dataList)

                                    GestureDetector(
                                      onTap: () => _onPenaltyTap(item, timestamp),
                                      child: SizedBox(
                                        width: 80,
                                        height: 100,
                                        child: Column(
                                          children: [
                                            Container(
                                              width: 50,
                                              height: 60,
                                              decoration: BoxDecoration(
                                                image: DecorationImage(
                                                  image: AssetImage(item['image'] as String),
                                                  fit: BoxFit.cover,
                                                ),
                                              ),
                                            ),
                                            SizedBox(
                                              height: 18,
                                              child: Text(item['text'] as String),
                                            )
                                          ],
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),


                            /*InkWell(
                              onTap: () async {
                                if(!languageController.last.value){
                                  await languageController.fetchListCandidatsEnCours(languageController.idConcour.toInt());

                                }else{
                                  setState(() {
                                    voterCaandidatllerVisible =! voterCaandidatllerVisible;
                                    memorisationPopup=false;


                                  });
                                }

                              },
                              child: Container(
                                margin: EdgeInsets.only(left: 8),
                                width: 110,
                                height: 110,

                                decoration: BoxDecoration(
                                    color: languageController.last==false?Color(0xff2A54C1):kEncoursColor,
                                    borderRadius: BorderRadius.circular(16)
                                ),
                                child: Center(
                                  child: languageController.last==false? Icon(Icons.arrow_forward_ios_outlined,size: 60,color: Colors.white,):Icon(Icons.check,size: 60,color: Colors.white,),
                                ),
                              ),
                            ),*/

                            InkWell(
                              onTap: _onNextTap,
                              child: Container(
                                margin: const EdgeInsets.only(left: 8),
                                width: 110,
                                height: 110,
                                decoration: BoxDecoration(
                                  color: !languageController.last.value && !tampon
                                      ? Colors.grey // Couleur grise pour désactiver le bouton
                                      : kEncoursColor, // Couleur active si la condition n'est pas remplie
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Center(
                                  child: languageController.last.value
                                      ? Icon(Icons.check, size: 60, color: Colors.white,)
                                      : Icon(Icons.arrow_forward_ios_outlined, size: 60, color: Colors.white,),
                                ),
                              ),
                            )


                          ],
                        ),
                      )
                    ],
                  ),
                ),
                /*memorisationPopup
                    ? Opacity(
                  opacity: 0.90,
                  child: Container(
                    width: _overlayWidth(context, 497),
                    height: 280,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x33000000),
                          blurRadius: 40,
                          offset: Offset(0, 4),
                          spreadRadius: 0,
                        )
                      ],
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 497,
                          height: 44,
                          decoration: const BoxDecoration(
                            borderRadius: BorderRadius.only(topLeft: Radius.circular(15),topRight: Radius.circular(15) ),
                            color: kEncoursColor,

                          ),
                          child:  Padding(
                            padding: EdgeInsets.symmetric(horizontal: 15.0,vertical: 8),
                            child: Text('alda'.tr.toUpperCase(),style: TextStyle(fontSize: 20,color: Colors.white,fontFamily: 'openSans',fontWeight: FontWeight.w600),),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20.0,vertical: 10),
                          child: Container(
                            margin: EdgeInsets.all(15),
                            child: Text('lesHesitation'.tr,
                              style: TextStyle(fontSize: 20,fontWeight: FontWeight.w400,),
                            ),
                          ),
                        ),

                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 40.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              GestureDetector(
                                onTap: (){
                                  setState(() {
                                    memorisationPopup =! memorisationPopup;
                                  });
                                },
                                child: Container(
                                  width: 144,
                                  height: 40,
                                  decoration: BoxDecoration(
                                      color: Colors.grey,
                                      borderRadius: BorderRadius.circular(5)
                                  ),
                                  child: Center(child: Text('lesAnnulation'.tr,style: TextStyle(color: Colors.white,fontWeight: FontWeight.w400,fontSize: 16),)),
                                ),
                              ),
                              Container(
                                width: 144,
                                height: 40,
                                clipBehavior: Clip.antiAlias,
                                decoration: ShapeDecoration(
                                  color: kEncoursColor,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                                ),
                                child: Center(child: Text('lesConf'.tr,style: TextStyle(color: Colors.white,fontWeight: FontWeight.w400,fontSize: 16),)),
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                )
                    : SizedBox.shrink(),*/
                /*voterCaandidatllerVisible
                    ? Positioned(
                  top: 35,
                  right: 129,
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        voterCaandidatllerVisible = false;
                      });
                    },
                    child: Align(
                      alignment: Alignment.topRight,
                      child: Opacity(
                        opacity: 0.90,
                        child: Container(
                          height: 30,
                          width: 30,
                          decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(30),
                              boxShadow: [
                                BoxShadow(
                                  color: Color(0x33000000),
                                  blurRadius: 40,
                                  offset: Offset(0, 4),
                                  spreadRadius: 0,
                                )
                              ]),
                          child: Icon(
                            Icons.close,
                            size: 30,
                          ),
                        ),
                      ),
                    ),
                  ),
                )
                    : const SizedBox.shrink(),*/
                /// Al ada
                languageController.lotStatus.value == true && languageController.statusAda.value == false
                    ? Positioned(
                  top: isPhone ? 12 : 70,
                  left: isPhone ? 12 : null,
                  right: isPhone ? 12 : null,
                  child: Column(
                    children: [
                      Center(
                        child: Container(
                          width: isPhone ? null : 564,
                          height: isPhone ? null : 500,
                          decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.9),
                              borderRadius: BorderRadius.circular(15),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x33000000),
                                  blurRadius: 40,
                                  offset: Offset(0, 4),
                                  spreadRadius: 0,
                                )
                              ]),
                          child: Column(
                            mainAxisSize: isPhone ? MainAxisSize.min : MainAxisSize.max,
                            children: [
                              Container(
                                width: 780,
                                height: 59,
                                decoration: const BoxDecoration(
                                    color: kEncoursColor,
                                    borderRadius: BorderRadius.only(
                                        topRight: Radius.circular(15),
                                        topLeft: Radius.circular(15))),
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: isPhone ? 16.0 : 25.0),
                                  child: Row(
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                    children:  [
                                      Text(
                                        "alda".tr,
                                        style: TextStyle(
                                            fontSize: 20,
                                            fontFamily: 'openSans',
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white),
                                      ),
                                      GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            voterCaandidatllerVisible = false;
                                          });
                                        },
                                        child: Align(
                                          alignment: Alignment.topRight,
                                          child: Opacity(
                                            opacity: 0.90,
                                            child: Container(
                                              height: 30,
                                              width: 30,
                                              decoration: BoxDecoration(
                                                  color: Colors.white,
                                                  borderRadius: BorderRadius.circular(30),
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: Color(0x33000000),
                                                      blurRadius: 40,
                                                      offset: Offset(0, 4),
                                                      spreadRadius: 0,
                                                    )
                                                  ]),
                                              child: Icon(
                                                Icons.close,
                                                size: 30,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: isPhone ? 16.0 : 30.0, vertical: isPhone ? 10 : 15),
                                child: Align(
                                    alignment: Alignment.topLeft,
                                    child: Text(
                                      "lesIndication".tr,
                                      style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w400,
                                          fontFamily: 'openSans',
                                          color: kEncoursColor),
                                    )),
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: isPhone ? 16.0 : 35.0, vertical: isPhone ? 6 : 10),
                                child: Align(
                                    alignment: Alignment.topLeft,
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 8,
                                          height: 8,
                                          decoration: BoxDecoration(
                                              color: const Color(0xff151414),
                                              borderRadius:
                                              BorderRadius.circular(
                                                  16)),
                                        ),
                                        const SizedBox(
                                          width: 10,
                                        ),
                                         Flexible(child: Text(
                                          "lesEnchainement".tr,
                                          style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w400,
                                              fontFamily: 'openSans',
                                              color: Color(0xff151414)),
                                        ))
                                      ],
                                    )),
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: isPhone ? 16.0 : 35.0, vertical: isPhone ? 6 : 10),
                                child: Align(
                                    alignment: Alignment.topLeft,
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 8,
                                          height: 8,
                                          decoration: BoxDecoration(
                                              color: const Color(0xff151414),
                                              borderRadius:
                                              BorderRadius.circular(
                                                  16)),
                                        ),
                                        const SizedBox(
                                          width: 10,
                                        ),
                                         Flexible(child: Text(
                                          "lesPrononciation".tr,
                                          style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w400,
                                              fontFamily: 'openSans',
                                              color: Color(0xff151414)),
                                        ))
                                      ],
                                    )),
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: isPhone ? 16.0 : 35.0, vertical: isPhone ? 6 : 10),
                                child: Align(
                                    alignment: Alignment.topLeft,
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 8,
                                          height: 8,
                                          decoration: BoxDecoration(
                                              color: const Color(0xff151414),
                                              borderRadius:
                                              BorderRadius.circular(
                                                  16)),
                                        ),
                                        const SizedBox(
                                          width: 10,
                                        ),
                                         Flexible(child: Text(
                                          "lesRespect".tr,
                                          style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w400,
                                              fontFamily: 'openSans',
                                              color: Color(0xff151414)),
                                        ))
                                      ],
                                    )),
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: isPhone ? 16.0 : 30.0, vertical: isPhone ? 10 : 15),
                                child: Align(
                                    alignment: Alignment.topLeft,
                                    child: Row(
                                      children: [
                                         Text(
                                          "lesVotes".tr,
                                          style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w600,
                                              fontFamily: 'openSans',
                                              color: Color(0xff151414)),
                                        ),
                                        const SizedBox(
                                          width: 20,
                                        ),
                                        Flexible(child: Text(
                                          "${languageController.nomCandidatEncours}  ${languageController.prenomCandidatEncours}",
                                          style:  TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w800,
                                              fontFamily: 'openSans',
                                              color: Color(0xff151414)
                                          ),
                                          maxLines: 1, // Set the maximum number of lines
                                          overflow: TextOverflow.ellipsis,
                                        )),
                                      ],
                                    )),
                              ),
                              SizedBox(height: isPhone ? 8 : 50,),
                              isPhone
                                  ? _buildPhoneAdaNote(timestamp)
                                  : Row(
                                children: [
                                  Padding(padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 10),
                                    child: Container(
                                      width: MediaQuery.of(context).size.width / 2, // Réduisez la largeur
                                      height: 81,
                                      decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius:
                                          BorderRadius.circular(8),
                                          boxShadow: const [
                                            BoxShadow(
                                              color: Color(0x19000000),
                                              blurRadius: 30,
                                              offset: Offset(0, 10),
                                              spreadRadius: 0,
                                            )
                                          ]
                                      ),
                                      child: Padding(
                                        padding:
                                        const EdgeInsets.symmetric(horizontal: 38.0),
                                        child: Row(

                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            GestureDetector(
                                              onTap: () {
                                                noteController.decrementNote();
                                              },
                                              child: Container(
                                                width: 40,
                                                height: 65,
                                                decoration: BoxDecoration(
                                                  color: Colors.white,
                                                  borderRadius:
                                                  BorderRadius
                                                      .circular(11),
                                                  border: Border.all(
                                                      color:
                                                      kEncoursColor),
                                                ),
                                                child: const Center(
                                                  child: Text(
                                                    '-',
                                                    style: TextStyle(
                                                        fontSize: 30,
                                                        color:
                                                        kEncoursColor,
                                                        fontWeight:
                                                        FontWeight
                                                            .bold),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            SizedBox(width: 20,),
                                            SizedBox(
                                              width: 60,
                                              height: 60,
                                              child: Obx(() => Text(
                                                '${noteController.note}',
                                                style: const TextStyle(
                                                    color:
                                                    kEncoursColor,
                                                    fontWeight:
                                                    FontWeight
                                                        .bold,
                                                    fontSize: 50),
                                              )),
                                            ),
                                            GestureDetector(
                                              onTap: () {
                                                noteController.incrementNote();
                                              },
                                              child: Container(
                                                width: 40,
                                                height: 65,
                                                decoration: BoxDecoration(
                                                  color: Colors.white,
                                                  borderRadius:
                                                  BorderRadius
                                                      .circular(11),
                                                  border: Border.all(
                                                      color:
                                                      kEncoursColor),
                                                ),
                                                child: const Center(
                                                  child: Text(
                                                    '+',
                                                    style: TextStyle(
                                                        fontSize: 30,
                                                        color:
                                                        kEncoursColor,
                                                        fontWeight:
                                                        FontWeight
                                                            .bold),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            //SizedBox(width: 20,),
                                            SizedBox(
                                              child: Text('/',style: const TextStyle(
                                                  color:
                                                  kEncoursColor,
                                                  fontWeight:
                                                  FontWeight.w400,
                                                  fontSize: 50)),
                                            ),
                                            SizedBox(width: 5,),
                                            SizedBox(
                                              child: Text('10',style: const TextStyle(
                                                  color:
                                                  kEncoursColor,
                                                  fontWeight:
                                                  FontWeight.bold,
                                                  fontSize: 50)),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => _submitAdaNote(timestamp),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                                      child: Container(
                                        width: 90,
                                        height: 81,
                                        decoration: BoxDecoration(
                                          color: kEncoursColor,
                                          borderRadius:
                                          BorderRadius.circular(10),

                                        ),
                                        child: Icon(
                                          Icons.check,
                                          color: Colors.white,
                                          size: 50,
                                        ),
                                      ),
                                    ),
                                  )
                                ],
                              ),
                              /*Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 15.0,vertical: 10),
                                child: Row(
                                  children: [
                                    SizedBox(
                                        child: Text('vos notes'.toUpperCase(),style: TextStyle(fontSize: 16,fontWeight: FontWeight.w400,fontFamily: "openSans"),)
                                    ),
                                  ],
                                ),
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 15.0),
                                    child: Row(
                                      children: [
                                        Text("MEMORISATION :",style: TextStyle(fontSize: 20,fontWeight: FontWeight.w600,fontFamily: 'openSans'),),
                                        SizedBox(width: 10,),
                                        Text('55 / 60',style: TextStyle(fontSize: 20,fontWeight: FontWeight.w800,fontFamily: 'openSans'))

                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 15.0),
                                    child: Row(
                                      children: [
                                        Text("TAJWEED :",style: TextStyle(fontSize: 20,fontWeight: FontWeight.w600,fontFamily: 'openSans'),),
                                        SizedBox(width: 10,),
                                        Text('25 / 30',style: TextStyle(fontSize: 20,fontWeight: FontWeight.w800,fontFamily: 'openSans'))

                                      ],
                                    ),
                                  ),
                                ],
                              )*/
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                )
                    : const SizedBox.shrink(),

                /// check vote
                isCheckVisible
                    ? Container(
                      width: _overlayWidth(context, 523),
                      height: 301,
                      decoration: BoxDecoration(
                        color: Colors.green,
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x33000000),
                            blurRadius: 40,
                            offset: Offset(0, 4),
                            spreadRadius: 0,
                          )
                        ],
                      ),
                     child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10.0),
                          child: Container(
                            width: 68,
                            height: 68,
                            decoration: const BoxDecoration(
                                image: DecorationImage(
                                    image: AssetImage('assets/images/check.png')
                                )
                            ),
                          ),
                        ),
                         Padding(
                          padding: EdgeInsets.symmetric(vertical: 10),
                          child: Text('succe'.tr,style: TextStyle(color: Colors.white,fontSize: 25,fontFamily: 'openSans',fontWeight: FontWeight.w500,)),
                        ),
                         Text('note'.tr,style: TextStyle(fontSize: 18,fontFamily: 'openSans',fontWeight: FontWeight.w300,color: Colors.white),),
                        GestureDetector(
                          onTap: (){
                            setState(() {
                              isCheckVisible =! isCheckVisible;
                              memorisationPopup=false;
                              voterCaandidatllerVisible=false;
                             // tampon = true;
                              isNot=true;
                              languageController.statusAda.value=true;
                            });

                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 35.0),
                            child: Container(
                              width: 183,
                              height: 46,
                              decoration: BoxDecoration(
                                  color: Colors.grey.withOpacity(0.4)
                              ),
                              child: GestureDetector(
                                onTap: () async {
                                  await languageController.fetchListCandidatsEnCours(1);

                                  setState(() {
                                    //tampon = true;
                                    isCheckVisible =! isCheckVisible;
                                    memorisationPopup=false;
                                    voterCaandidatllerVisible=false;
                                    // tampon = true;
                                    isNot=true;
                                    languageController.statusAda.value=true;
                                  });
                                },
                                  child: Center(child: Text('OK',style: TextStyle(fontSize: 18,fontWeight: FontWeight.w700,fontFamily: 'openSans',color: Colors.white),),)
                              ),
                            ),
                          ),
                        )
                      ],
                    ),
                )
                    : const SizedBox.shrink(),

                /// enttente question
               /* (!languageController.lastCandidat.value  && !languageController.last.value )
                    ?  Container(
                 width: MediaQuery.of(context).size.width,
                 height: MediaQuery.of(context).size.height-360,
                 color: Colors.transparent,
                 child: Stack(
                   alignment: Alignment.center,
                   children: [
                     languageController.statusQuestion.value==true && languageController.statusNote.value==true
                         ? Opacity(
                       opacity: 0.90,
                       child: Container(
                         width: _overlayWidth(context, 523),
                         height: 301,
                         decoration: BoxDecoration(
                           borderRadius: BorderRadius.circular(15),
                           color: Colors.green,
                           boxShadow: [
                             BoxShadow(
                               color: Color(0x33000000),
                               blurRadius: 40,
                               offset: Offset(0, 4),
                               spreadRadius: 0,
                             )
                           ],
                         ),
                         child: Center(child: Text(
                             "attente".tr,
                             style: TextStyle(
                                 fontSize: 19,
                                 fontWeight: FontWeight.w400,
                                 color: Color(0xff151414)
                             )
                         ),),
                       ),
                     )
                         : SizedBox.shrink(),
                   ],
                 )
               )
                    : SizedBox.shrink(),*/

                (!languageController.statusQuestion.value==false && languageController.statusQuestion.value==false && languageController.statusNote.value==true)
                    ?  Container(
                    width: MediaQuery.of(context).size.width,
                    height: MediaQuery.of(context).size.height-360,
                    color: Colors.transparent,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        !languageController.statusQuestion.value==false && languageController.statusNote.value==true
                            ? Opacity(
                          opacity: 0.90,
                          child: Container(
                            width: _overlayWidth(context, 497),
                            height: 280,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(15),
                              color: Colors.green,
                              boxShadow: [
                                BoxShadow(
                                  color: Color(0x33000000),
                                  blurRadius: 40,
                                  offset: Offset(0, 4),
                                  spreadRadius: 0,
                                )
                              ],
                            ),
                            child: Center(child: Text(
                                "attente".tr,
                                style: TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w400,
                                    color: Colors.white
                                )
                            ),),
                          ),
                        )
                            : SizedBox.shrink(),
                      ],
                    )
                )
                    : SizedBox.shrink(),


                /// last candidat
                (!languageController.lastCandidat.value  && languageController.last.value && languageController.statusAda.value == true && languageController.lotStatus.value==true)
                    ?  Stack(
                      alignment: Alignment.center,
                      children: [
                        (languageController.last.value )
                            ? Opacity(
                          opacity: 0.98,
                          child: Container(
                            width: _overlayWidth(context, 497),
                            height: 280,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(15),
                              color: Colors.green,
                              boxShadow: [
                                BoxShadow(
                                  color: Color(0x33000000),
                                  blurRadius: 40,
                                  offset: Offset(0, 4),
                                  spreadRadius: 0,
                                )
                              ],
                            ),
                            child: Center(child: Text(
                                "candidat".tr,
                                style: TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w400,
                                    color: Colors.white
                                )
                            ),),
                          ),
                        )
                            : SizedBox.shrink(),
                      ],
                    )
                    : SizedBox.shrink(),
              ///resultat
                (languageController.lastCandidat.value  && languageController.last.value && languageController.statusAda.value == true && languageController.lotStatus.value==true)
                    ? Opacity(
                  opacity: 0.90,
                  child: Container(
                    width: _overlayWidth(context, 497),
                    height: 280,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      color: Colors.green,
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x33000000),
                          blurRadius: 40,
                          offset: Offset(0, 4),
                          spreadRadius: 0,
                        )
                      ],
                    ),
                    child: Center(child: Text(
                        "result".tr,
                        style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w400,
                            color: Colors.white
                        )
                    ),),
                  ),
                )
                    : SizedBox.shrink(),

                _isLoading
                    ? Opacity(
                  opacity: 0.90,
                  child: Container(
                    width: _overlayWidth(context, 497),
                    height: 280,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      color: Colors.green,
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x33000000),
                          blurRadius: 40,
                          offset: Offset(0, 4),
                          spreadRadius: 0,
                        )
                      ],
                    ),
                    child: Center(child: Text(
                        "result".tr,
                        style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w400,
                            color: Colors.white
                        )
                    ),),
                  ),
                )
                    : SizedBox.shrink(),

                executedQuestionSuivant
                    ? Opacity(
                  opacity: 0.90,
                  child: Container(
                    width: _overlayWidth(context, 497),
                    height: 280,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      color: Colors.green,
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x33000000),
                          blurRadius: 40,
                          offset: Offset(0, 4),
                          spreadRadius: 0,
                        )
                      ],
                    ),
                    child: Center(child: Text(
                        "attente".tr,
                        style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w400,
                            color: Colors.white
                        )
                    ),),
                  ),
                )
                    : SizedBox.shrink(),

                /// entente lot
                statusLotEnAttente
                    ? Container(
                      width: MediaQuery.of(context).size.width,
                      height: MediaQuery.of(context).size.height,
                      color: Colors.transparent,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Opacity(
                          opacity: 0.90,
                          child: Container(
                          width: _overlayWidth(context, 497),
                          height: 280,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(15),
                            color: Colors.green,
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x33000000),
                                blurRadius: 40,
                                offset: Offset(0, 4),
                                spreadRadius: 0,
                              )
                            ],
                          ),
                          child: Center(child: Text(
                              "ententLot".tr,
                              style: const TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.white
                              )
                          ),),
                  ),
                ),
                        ],
                      ),
                    )
                    : SizedBox.shrink()


              ],
            ),
          )
        ],
      ),
    );
  }

  /// Largeur d'un panneau superposé : celle de la tablette, réduite sur
  /// les petits écrans pour ne pas dépasser.
  double _overlayWidth(BuildContext context, double width) {
    final available = MediaQuery.of(context).size.width - 32;
    return width < available ? width : available;
  }

  static const double _phoneHeaderContentHeight = 64;
  static const double _phoneActionBarHeight = 132;

  double _phonePdfHeight(BuildContext context) {
    final media = MediaQuery.of(context);
    final h = media.size.height -
        media.padding.top -
        _phoneHeaderContentHeight -
        _phoneActionBarHeight -
        media.padding.bottom -
        8 - // marge basse de la barre
        16; // marge verticale autour du PDF
    return h < 120 ? 120 : h;
  }

  /// En-tête compact pour téléphone : nom sur une ligne, puis âge, pays
  /// et riwaya sur une seconde ligne.
  Widget _buildPhoneHeader(BuildContext context) {
    final pays = languageController.paysCandidatEncours
        .toString()
        .replaceAll("République du ", "")
        .replaceAll("République fédérale du", "")
        .replaceAll("République de ", "");
    const white = TextStyle(
        color: Colors.white,
        fontFamily: 'openSans',
        fontWeight: FontWeight.w700);
    final age = UtilitiesClass.calculerAgeFromString(
        languageController.ageCandidatEncours.toString());
    final flag = languageController.flag.value;
    return Container(
      color: kAppBarColor,
      padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top, right: 12),
      height: MediaQuery.of(context).padding.top + _phoneHeaderContentHeight,
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () {
              languageController.loadSelectedLanguage();
              Navigator.of(context).pop();
            },
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 34,
                child: CircleAvatar(
                  radius: 17,
                  child: ClipOval(
                    child: UtilitiesClass.buildCachedNetworkImage(
                        languageController.imageCandidatEncours.toString(),
                        34,
                        34),
                  ),
                ),
              ),
              Text(languageController.numeroCandidatEncours.toString(),
                  style: white.copyWith(fontSize: 13)),
            ],
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${languageController.nomCandidatEncours}  ${languageController.prenomCandidatEncours}',
                  style: white.copyWith(fontSize: 15),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    if (flag.isNotEmpty) ...[
                      Container(
                        width: 22,
                        height: 16,
                        decoration: BoxDecoration(
                            image: DecorationImage(image: NetworkImage(flag))),
                      ),
                      const SizedBox(width: 4),
                    ],
                    Expanded(
                      child: Text(
                        '$age ans · $pays · ${languageController.riwayaCandidatEncours}',
                        style: white.copyWith(
                            fontSize: 12, fontWeight: FontWeight.w600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
                color: color, borderRadius: BorderRadius.circular(7)),
          ),
        ],
      ),
    );
  }

  /// Barre des pénalités pour téléphone : 2 rangées de 3 boutons, puis le
  /// bouton « suivant » à droite.
  Widget _buildPhoneActionBar(BuildContext context, int timestamp) {
    Widget item(Map<String, dynamic> item) {
      return Expanded(
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => _onPenaltyTap(item, timestamp),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 34,
                height: 40,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(item['image'] as String),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(item['text'] as String,
                    style: const TextStyle(fontSize: 12, height: 1.2)),
              ),
            ],
          ),
        ),
      );
    }

    final rows = <Widget>[];
    for (var i = 0; i < dataList.length; i += 3) {
      rows.add(Expanded(
        child: Row(
          children: [
            for (var j = i; j < i + 3; j++)
              j < dataList.length ? item(dataList[j]) : const Spacer(),
          ],
        ),
      ));
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(
          4, 0, 4, 8 + MediaQuery.of(context).padding.bottom),
      child: SizedBox(
        height: _phoneActionBarHeight,
        child: Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 4),
                decoration: ShapeDecoration(
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  shadows: const [
                    BoxShadow(
                      color: Color(0x3F000000),
                      blurRadius: 30,
                      offset: Offset(0, 4),
                    )
                  ],
                ),
                child: Column(children: rows),
              ),
            ),
            InkWell(
              onTap: _onNextTap,
              child: Container(
                margin: const EdgeInsets.only(left: 6),
                width: 76,
                decoration: BoxDecoration(
                  color: !languageController.last.value && !tampon
                      ? Colors.grey
                      : kEncoursColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: languageController.last.value
                      ? const Icon(Icons.check, size: 44, color: Colors.white)
                      : const Icon(Icons.arrow_forward_ios_outlined,
                          size: 44, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Saisie de la note « al ada » sur téléphone : compteur centré puis
  /// bouton de validation pleine largeur.
  Widget _buildPhoneAdaNote(int timestamp) {
    Widget stepButton(String label, VoidCallback onTap) {
      return GestureDetector(
        onTap: onTap,
        child: Container(
          width: 48,
          height: 56,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: kEncoursColor),
          ),
          child: Center(
            child: Text(label,
                style: const TextStyle(
                    fontSize: 30,
                    color: kEncoursColor,
                    fontWeight: FontWeight.bold)),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x19000000),
                  blurRadius: 30,
                  offset: Offset(0, 10),
                )
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                stepButton('-', noteController.decrementNote),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Obx(() => Text(
                          '${noteController.note} / 10',
                          style: const TextStyle(
                              color: kEncoursColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 40),
                        )),
                  ),
                ),
                stepButton('+', noteController.incrementNote),
              ],
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => _submitAdaNote(timestamp),
            child: Container(
              height: 56,
              decoration: BoxDecoration(
                color: kEncoursColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Center(
                child: Icon(Icons.check, color: Colors.white, size: 40),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _onPenaltyTap(Map<String, dynamic> item, int timestamp) {
    final bool isPhone = Responsive.isPhone(context);
                                        log("double ${item['note']}");


                                        /*languageController.envoyerDonneesDuction(
                                          "$idJury+$timestamp",
                                          languageController.idConcour.value,
                                          languageController.candidatIdEncour.value,
                                          idJuryAsInt,
                                          languageController.idQuestionEncours.value,
                                          item['criter'],
                                          notes,
                                        );*/
                                        if(languageController.last.value ==true && !tampon && languageController.lotStatus.value==true){
                                         /* showDialog(
                                            context: context,
                                            builder: (BuildContext context) {
                                              return AlertDialog(
                                                backgroundColor: Colors.transparent,
                                                content: Opacity(
                                                  opacity: 0.90,
                                                  child: Container(
                                                    width: 497,
                                                    height: 290,
                                                    decoration: BoxDecoration(
                                                      borderRadius: BorderRadius.circular(15),
                                                      color: Colors.white,
                                                      boxShadow: [
                                                        BoxShadow(
                                                          color: Color(0x33000000),
                                                          blurRadius: 40,
                                                          offset: Offset(0, 4),
                                                          spreadRadius: 0,
                                                        )
                                                      ],

                                                    ),
                                                    child: Column(
                                                      children: [
                                                        Container(
                                                          width: 497,
                                                          height: 44,
                                                          decoration: const BoxDecoration(
                                                            borderRadius: BorderRadius.only(topLeft: Radius.circular(15),topRight: Radius.circular(15) ),
                                                            color: kEncoursColor,

                                                          ),
                                                          child:  Padding(
                                                            padding: EdgeInsets.symmetric(horizontal: 15.0,vertical: 8),
                                                            child: Text('${item['taj']}'.toUpperCase(),style: TextStyle(fontSize: 20,color: Colors.white,fontFamily: 'openSans',fontWeight: FontWeight.w600),),
                                                          ),
                                                        ),
                                                        Padding(
                                                          padding: const EdgeInsets.symmetric(horizontal: 20.0,vertical: 10),
                                                          child: Container(
                                                            margin: EdgeInsets.all(15),
                                                            child: Text('${item['message']}',
                                                              style: TextStyle(fontSize: 20,fontWeight: FontWeight.w400,),
                                                            ),
                                                          ),
                                                        ),

                                                        Padding(
                                                          padding: const EdgeInsets.symmetric(vertical: 40.0),
                                                          child: Row(
                                                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                                                            children: [
                                                              GestureDetector(
                                                                onTap: (){
                                                                  Navigator.pop(context);
                                                                },
                                                                child: Container(
                                                                  width: 144,
                                                                  height: 40,
                                                                  decoration: BoxDecoration(
                                                                      color: Colors.grey,
                                                                      borderRadius: BorderRadius.circular(5)
                                                                  ),
                                                                  child: Center(child: Text('lesAnnulation'.tr,style: TextStyle(color: Colors.white,fontWeight: FontWeight.w400,fontSize: 16),)),
                                                                ),
                                                              ),
                                                              Container(
                                                                width: 144,
                                                                height: 40,
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: ShapeDecoration(
                                                                  color: kEncoursColor,
                                                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                                                                ),
                                                                child: InkWell(
                                                                    onTap: (){

                                                                      *//*String noteString = item['note'].toString().replaceAll(',', '.');
                                                                      double notes = double.parse(noteString);*//*
                                                                      languageController.envoyerDonneesDuction(
                                                                          "$idJury+$timestamp",
                                                                          languageController.idConcour.value,
                                                                          languageController.candidatIdEncour.value,
                                                                          idJuryAsInt,
                                                                          languageController.idQuestionEncours.value,
                                                                          item['criter'],
                                                                          notes,
                                                                          item['action']
                                                                      );
                                                                      Navigator.pop(context);
                                                                    },
                                                                    child: Center(child: Text('lesConf'.tr,style: TextStyle(color: Colors.white,fontWeight: FontWeight.w400,fontSize: 16),))),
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
                                          );*/
                                        }else{
                                          showDialog(
                                            context: context,
                                            builder: (BuildContext context) {
                                              final media = MediaQuery.of(context);
                                              return Dialog(
                                                backgroundColor: Colors.transparent,
                                                elevation: 0,
                                                insetPadding: EdgeInsets.symmetric(
                                                    horizontal: isPhone ? 16 : 40, vertical: 24),
                                                child: ConstrainedBox(
                                                  // Largeur max d'origine (497) ; hauteur limitée à l'écran :
                                                  // un texte long défile au lieu de déborder.
                                                  constraints: BoxConstraints(
                                                    maxWidth: 497,
                                                    maxHeight: media.size.height - media.padding.vertical - 48,
                                                  ),
                                                  child: Opacity(
                                                  opacity: 0.90,
                                                  child: Container(
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: BoxDecoration(
                                                      borderRadius: BorderRadius.circular(15),
                                                      color: Colors.white,
                                                      boxShadow: [
                                                        BoxShadow(
                                                          color: Color(0x33000000),
                                                          blurRadius: 40,
                                                          offset: Offset(0, 4),
                                                          spreadRadius: 0,
                                                        )
                                                      ],

                                                    ),
                                                    child: Column(
                                                      mainAxisSize: MainAxisSize.min,
                                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                                      children: [
                                                        Container(
                                                          constraints: const BoxConstraints(minHeight: 44),
                                                          color: kEncoursColor,
                                                          padding: EdgeInsets.symmetric(horizontal: 15.0,vertical: 8),
                                                          child: Text('${item['taj']}'.toUpperCase(),style: TextStyle(fontSize: isPhone ? 18 : 20,color: Colors.white,fontFamily: 'openSans',fontWeight: FontWeight.w600),),
                                                        ),
                                                        Flexible(
                                                          child: SingleChildScrollView(
                                                            padding: EdgeInsets.symmetric(horizontal: isPhone ? 16.0 : 35.0, vertical: isPhone ? 14 : 25),
                                                            child: Text('${item['message']}',
                                                              style: TextStyle(fontSize: isPhone ? 17 : 20,fontWeight: FontWeight.w400,),
                                                            ),
                                                          ),
                                                        ),

                                                        Padding(
                                                          padding: EdgeInsets.fromLTRB(isPhone ? 12 : 20, isPhone ? 6 : 10, isPhone ? 12 : 20, isPhone ? 16 : 30),
                                                          child: Row(
                                                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                                                            children: [
                                                              Flexible(child: GestureDetector(
                                                                onTap: (){
                                                                  Navigator.pop(context);
                                                                },
                                                                child: Container(
                                                                  width: 144,
                                                                  height: 40,
                                                                  padding: const EdgeInsets.symmetric(horizontal: 6),
                                                                  decoration: BoxDecoration(
                                                                      color: Colors.grey,
                                                                      borderRadius: BorderRadius.circular(5)
                                                                  ),
                                                                  child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: Text('lesAnnulation'.tr,style: TextStyle(color: Colors.white,fontWeight: FontWeight.w400,fontSize: 16),))),
                                                                ),
                                                              )),
                                                              const SizedBox(width: 12),
                                                              Flexible(child: Container(
                                                                width: 144,
                                                                height: 40,
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: ShapeDecoration(
                                                                  color: kEncoursColor,
                                                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                                                                ),
                                                                child: InkWell(
                                                                    onTap: (){

                                                                      /*String noteString = item['note'].toString().replaceAll(',', '.');
                                                                      double notes = double.parse(noteString);*/
                                                                      languageController.envoyerDonneesDuction(
                                                                        "$idJury+$timestamp",
                                                                        languageController.idConcour.value,
                                                                        languageController.candidatIdEncour.value,
                                                                        idJuryAsInt,
                                                                        languageController.idQuestionEncours.value,
                                                                        item['criter'],
                                                                        notes,
                                                                        item['action']
                                                                      );
                                                                      Navigator.pop(context);
                                                                    },
                                                                    child: Padding(
                                                                      padding: const EdgeInsets.symmetric(horizontal: 6),
                                                                      child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: Text('lesConf'.tr,style: TextStyle(color: Colors.white,fontWeight: FontWeight.w400,fontSize: 16),))),
                                                                    )),
                                                              )),
                                                            ],
                                                          ),
                                                        )
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                                ),
                                              );
                                            },
                                          );
                                        }

  }

  Future<void> _onNextTap() async {
                                log("message ttampon $tampon  // ${languageController.last.value} ");
                                if (!languageController.last.value ) {
                                  //await languageController.fetchListCandidatsEnCours(languageController.idConcour.toInt());
                                  /*setState(() {
                                    voterCaandidatllerVisible = !voterCaandidatllerVisible;
                                    memorisationPopup = false;
                                  });*/
                                } /*else if(languageController.last.value ==true && languageController.lotStatus.value==false){
                                  if (getNumerp == languageController.numeroCandidatEncours.toString()) {
                                    // Si le numéro du candidat est égal au numéro du candidat actuel, désactivez le bouton
                                    setState(() {
                                      voterCaandidatllerVisible = !voterCaandidatllerVisible;
                                      memorisationPopup = false;
                                    });
                                  }*/
                                else {
                                    //appel api
                                    languageController.fetchListCandidatsEnCours(1);

                                    if(languageController.lotStatus.value==true && isNot==false){
                                      setState(() {
                                        voterCaandidatllerVisible = true;
                                        memorisationPopup=false;

                                      });
                                    }else{
                                      Fluttertoast.showToast(
                                        msg: "secretaire".tr,
                                        toastLength: Toast.LENGTH_SHORT, // ou Toast.LENGTH_LONG
                                        gravity: ToastGravity.BOTTOM, // Position du toast (TOP, BOTTOM, CENTER)
                                        timeInSecForIosWeb: 2, // Durée d'affichage en secondes pour iOS et Web
                                        backgroundColor: kEncoursColor, // Couleur de fond du toast
                                        textColor: Colors.white, // Couleur du texte du toast
                                        fontSize: 25.0, // Taille de la police du texte du toast
                                      );
                                    }


                                }
  }

  Future<void> _submitAdaNote(int timestamp) async {

                                      double notes = double.parse(noteController.note.toString());
                                    languageController.envoyerDonneesNote(
                                        "$idJury+$timestamp",
                                        languageController.idConcour.value,
                                        languageController.candidatIdEncour.value,
                                        idJuryAsInt,
                                        languageController.idQuestionEncours.value,
                                        'alada',
                                        notes,
                                      );
                                      setState(() {


                                          isCheckVisible =! isCheckVisible;
                                          voterCaandidatllerVisible=false;



                                      });
                                      //Navigator.pop(context);

  }
}
