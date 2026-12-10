import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:math';
import 'dart:ui';
import 'package:dio_smart_retry/dio_smart_retry.dart';
import 'package:competition_prix/model/candidat_en_cours.dart';
import 'package:competition_prix/utilis/export_utilis.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/pending_notes_service.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../model/question_actuel_model.dart';
import '../pages/congratualaton_page.dart';
import '../pages/login_page.dart';
import '../pages/translation.dart';
import '../model/export_models.dart';
import '../services/auth_service.dart';
import 'competition_controller.dart';
class LanguageController extends GetxController {
  //final String apiUrl = 'https://daara.acan.group/api/languages';
  List<CodeLanguageModel> languageModel = [];
  late Timer _timer;
  ApiService apiService =ApiService();
  final List<String> languages = ['ar', 'fr', 'en'];
  final String kLanguageKey = 'selectedLanguage'; // Clé pour stocker la langue
  String? authToken;
  String selectedLanguage = 'ar';
  var competitionList = <ResultCompetitionModel>[].obs;
  var concoursList = <ResultConcourModel>[].obs;
  var startConcoursList = <ResultStartConcourModel>[].obs;
  var candidatList = <ResultListCandidatModel>[].obs;
  var candidatListEncours = <ResultListCandidatEnCoursModel>[].obs;
  var questionList = <ResultQuestionModel>[].obs;
  var critereList = <ResultCritereModel>[].obs;
  var lotList = <ResultLotsModel>[].obs;
  var questionActuelList = <ResultQuestionActuelModel>[].obs;
  RxList<ListQuestionsListCandidatModel> questionsList = <ListQuestionsListCandidatModel>[].obs;
  RxList<ListQuestionsListCandidatEnCoursModel> questionsListEncours = <ListQuestionsListCandidatEnCoursModel>[].obs;
  RxBool isLoading = true.obs;
  Rx<ClassementCandidatModel?> classementData = Rx<ClassementCandidatModel?>(null);

  RxList<QuestionModel> selectedQuestions = <QuestionModel>[].obs;
  RxList<CritereModel> selectedCriteres = <CritereModel>[].obs;

  RxList<EvenModel> evenements = <EvenModel>[].obs;
  var id = <ResultConcourModel>[].obs;

  RxString selectedCompetitionName = "".obs;
  RxString selectedCompetitionDescription = "".obs;
  RxString selectedNom = "".obs;
  RxString flag = "".obs;
  RxString selectedId = "".obs;
  RxString selectedPrenom = "".obs;
  RxString selectedUrlDirect = "".obs;
  RxString selectedImage = "".obs;
  RxString selectedPays = "".obs;
  RxString selectedAge = "".obs;
  RxString selectedCatg = "".obs;
  RxString selectedStatus = "".obs;
  RxBool questionActuelTableVide = false.obs;
  RxBool questionStatus = false.obs;
  RxString selectedIdConcour = "".obs;
  RxInt idConcour = 0.obs;
  RxBool lotStatus = false.obs;
  RxString selectedEcole = "".obs;
  RxString selectedRiwa = "".obs;
  RxBool startConcour = false.obs;
  RxBool startQuestion = false.obs;
  RxBool lotfinishcandidat = false.obs;
  RxString idCandidat = "".obs;
  RxString nomCandidat = "".obs;
  RxString prenomCandidat = "".obs;
  RxString imageCandidat = "".obs;
  RxString numeroCandidat = "".obs;
  RxString desCandidat = "".obs;
  RxString ageCandidat = "".obs;
  RxString paysCandidat = "".obs;
  RxString riwayaCandidat = "".obs;
  RxString statusParti = "".obs;
  RxInt idCouncour= 0.obs;
  RxInt candidatIdEncour= 0.obs;


  /////
  RxInt idCandidatEncours = 0.obs;
  RxBool statusNote = false.obs;
  RxBool statusAda = false.obs;
  RxBool lastCandidat = false.obs;
  RxString nomCandidatEncours = "".obs;
  RxString prenomCandidatEncours = "".obs;
  RxString imageCandidatEncours = "".obs;
  RxString numeroCandidatEncours = "".obs;
  RxString lotsCandidatEncours = "".obs;
  RxString desCandidatEncours = "".obs;
  RxString ageCandidatEncours = "".obs;
  RxString paysCandidatEncours = "".obs;
  RxString riwayaCandidatEncours = "".obs;
  RxString statusPartiEncours = "".obs;
  RxInt idCouncourEncours= 0.obs;
  RxInt numeroQuestionEncours = 0.obs;
  RxBool last = false.obs;
  RxBool statusQuestion = false.obs;
  RxBool statusClassement = false.obs;
  RxInt idQuestionEncours= 0.obs;
  RxString questionMessage= ''.obs;

  int retryCount = 0;
  int maxRetries = 5;
  Duration baseDelay = Duration(seconds: 2);

  RxBool testActuel = false.obs;


  getTokens() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    print("message Token ${prefs.getString('token')}");
    return prefs.getString('token');

  }
  getNumeeroCandidatt() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    print("message numeroCandidat ${prefs.getString('numeroActuel')}");
    return prefs.getString('numeroActuel');

  }

  @override
  void onInit() {
    super.onInit();
    loadSelectedLanguage();
    fetchLanguages();
    fetchCompetitions();
    fetchEventData();
    getTokens();
    getNumeeroCandidatt();
    fetchClassementData();
  }
  Future<void> fetchData() async {
    // Mettez à jour vos données ici
    await Future.delayed(Duration(seconds: 2));
    fetchCompetitions();
    fetchListCandidatsEnCours(1);
    //fetchEventData();
  }

  Future<void> fetchLanguages() async {
    try {
      const url = '$baseUrl/languages';
      print("$url");
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print("$data");

        if (data['result'] != null) {
          List<CodeLanguageModel> languageList = List<CodeLanguageModel>.from(
              data['result'].map((language) =>
                  CodeLanguageModel.fromJson(language)));

          // Maintenant, fusionnez les langues locales avec celles de l'API
          languageModel.addAll(languageList);


          // Assurez-vous de supprimer les doublons dans la liste si nécessaire
          languageModel = languageModel.toSet().toList();

          // Mise à jour de l'état pour notifier les observateurs
          update();
        }
      } else {
        // Gérez le cas où la réponse n'est pas OK
        print("Échec de la requête HTTP : ${response.statusCode}");
      }
    } catch (e) {
      // Gérez les erreurs potentielles ici
      print("Erreur lors de la récupération des langues : $e");
    }
  }
  Future<void> fetchCompetitions() async {
    authToken = await apiService.getAuthToken();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final storedLanguage = prefs.getString(kLanguageKey);
    if(storedLanguage != null) {
      selectedLanguage = storedLanguage;
      print("=========== $selectedLanguage ========");
      try {
        final url = "$baseUrl/mobile/jury/competitions?langue=$selectedLanguage"; // Use the retrieved language code
        print("URL : $url $authToken");

        final response = await http.get(Uri.parse(url), headers: {
          'Authorization': 'Bearer $authToken',
          'Content-Type': 'application/json',
          'Charset': 'utf-8', // Replace with your authentication token
        });

        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          //log("Data Compe : ${data}");
          final competitionData = CompetitionModels.fromJson(data);
          //log("-----------> ${competitionData.result![0].id}");
          competitionList.assignAll(competitionData.result!);
          selectedIdConcour.value=competitionList[0].id.toString();
          idConcour.value=competitionList[0].id!;
          fetchConcours(selectedIdConcour.toString());
          //fetchListQuestions(selectedIdConcour.toString());
          update();
        } else if(response.statusCode ==401){
          print("HTTP request failed: ${response.statusCode}");
        }
      } catch (e) {

      }
    }
  }
  Future<void> fetchConcours(String id) async {
    authToken = await apiService.getAuthToken();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final storedLanguage = prefs.getString(kLanguageKey);
    if(storedLanguage != null) {
      selectedLanguage = storedLanguage;
      try {
        final url = "$baseUrl/mobile/jury/concours/$id?langue=$selectedLanguage"; // Use the retrieved language code


        final response = await http.get(Uri.parse(url), headers: {
          'Authorization': 'Bearer $authToken',
          'Content-Type': 'application/json',
           // Replace with your authentication token
        }).timeout(Duration(seconds: 10));


        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          print("----------Data Concours liste body : ------------ ${response.body.runtimeType}");
          final concoursData = ConcoursModel.fromJson(data);

          print("----------Data Concours liste : ------------ ${data}");
          if (data['result'] != null) {
            // Continue le traitement des données
          } else {
            print("Données null");
          }

          concoursList.assignAll(concoursData.result!);
          print("---------URL HASSAN ----------");
          print("---------URL RESPONSE ----------: $concoursList");
          idCouncour.value = concoursList[0].id??0;


          update();
        } else {
          print("HTTP request failed: ${response.statusCode}");
        }
      } catch (e) {
        print("Error fetching concours =======: $e");
      }
    }
  }
  Future<void> fetchStartConcour(String id) async {
    authToken = await apiService.getAuthToken();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final storedLanguage = prefs.getString(kLanguageKey);
    if(storedLanguage != null) {
      selectedLanguage = storedLanguage;
      print("=========== $selectedLanguage ========");
      try {
        final url = "$baseUrl/mobile/jury/session/start/$id?langue=$selectedLanguage"; // Use the retrieved language code
        print("URL : $url");

        final response = await http.get(Uri.parse(url), headers: {
          'Authorization': 'Bearer $authToken',
          'Content-Type': 'application/json',
          'Charset': 'utf-8', // Replace with your authentication token
        });

        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          //log("Data Start Concours : ${data}");
          final startConcoursData = StartConcourModel.fromJson(data);
          startConcoursList.assignAll(startConcoursData.result!);
          startConcour.value=data['status'];
          update();
        } else {
          print("HTTP request failed: ${response.statusCode}");
        }
      } catch (e) {
        print("Error fetching Start concours: $e");
      }
    }
  }
  Future<void> fetchListCandidats(String id) async {
    authToken = await apiService.getAuthToken();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final storedLanguage = prefs.getString(kLanguageKey);
    if(storedLanguage != null) {
      selectedLanguage = storedLanguage;

      try {
        final url = "$baseUrl/mobile/jury/candidats/$id?langue=$selectedLanguage"; // Use the retrieved language code
        print("URL : $url");

        final response = await http.get(Uri.parse(url), headers: {
          'Authorization': 'Bearer $authToken',
          'Content-Type': 'application/json',
          'Charset': 'utf-8', // Replace with your authentication token
        });

        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          /*log("Data Candidats : ${data}");
          log("=========== ==================");
          log("=========== $data ========");
          log("=========== ==================");*/
          final candidatData = ListCandidatModel.fromJson(data);
          candidatList.assignAll(candidatData.result!);
          selectedNom.value=candidatList[0].firstname.toString();
          selectedPrenom.value=candidatList[0].lastname.toString();
          questionsList.assignAll(candidatList[0].listQuestions!);
         // selectedId.value=candidatList[0]..toString();
          //log("-------------- Question ${candidatList[1].listQuestions![0].numeroPage}");
          update();
        } else {
          print("HTTP request failed: ${response.statusCode}");
        }
      } catch (e) {
        print("Error fetching concours: $e");
      }
    }
  }
  Future<void> fetchListQuestions(String id) async {
    authToken = await apiService.getAuthToken();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final storedLanguage = prefs.getString(kLanguageKey);
    if(storedLanguage != null) {
      selectedLanguage = storedLanguage;
      //print("=========== $selectedLanguage ========");
      try {
        final url = "$baseUrl/mobile/jury/questions/$id?langue=$selectedLanguage"; // Use the retrieved language code
        //print("URL : $url");

        final response = await http.get(Uri.parse(url), headers: {
          'Authorization': 'Bearer $authToken',
          'Content-Type': 'application/json',
          'Charset': 'utf-8', // Replace with your authentication token
        });

        if (response.statusCode == 200) {
          final data = json.decode(response.body);
         print("Data Question : ${data}");
          final questionData = QuestionModel.fromJson(data);
          questionList.assignAll(questionData.result!);
          update();
        } else if(response.statusCode == 401){
          print("401 HTTP request failed: ${response.statusCode}");
        }
      } catch (e) {
        print("Error fetching question : $e");
      }
    }
  }
  Future<void> fetchListCritere(String id) async {
    authToken = await apiService.getAuthToken();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final storedLanguage = prefs.getString(kLanguageKey);
    if(storedLanguage != null) {
      selectedLanguage = storedLanguage;
      print("=========== $selectedLanguage ========");
      try {
        final url = "$baseUrl/mobile/jury/concours/$id?langue=$selectedLanguage"; // Use the retrieved language code
        //print("URL : $url");

        final response = await http.get(Uri.parse(url), headers: {
          'Authorization': 'Bearer $authToken',
          'Content-Type': 'application/json',
          'Charset': 'utf-8', // Replace with your authentication token
        });

        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          //log("Data Question : ${data}");
          final critereData = CritereModel.fromJson(data);
          critereList.assignAll(critereData.result!);
          update();
        } else {
          print("HTTP request failed: ${response.statusCode}");
        }
      } catch (e) {
        print("Error fetching critere : $e");
      }
    }
  }
  Future<void> fetchEventData() async {
    authToken = await apiService.getAuthToken();

    try {
      final url ="$baseUrl/live/event";
      print("------> $url");
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $authToken',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final dynamic jsonData = json.decode(response.body);
        evenements.assignAll([EvenModel.fromJson(jsonData)]);
        print("---------> $jsonData");
        update(); // Notifie les observateurs du changement
        print("Event -----------> ${evenements[0].url}");
        selectedUrlDirect.value=evenements[0].url.toString();
      } else {
        // Gérer les erreurs ici
        print('Erreur de récupération des données Event : ${response.statusCode}');
      }
    } catch (e) {
      // Gérer les exceptions ici
      print('Erreur de récupération des données Event : $e');
    }
  }

  Future<void> fetchListLots(String id) async {
    authToken = await apiService.getAuthToken();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final storedLanguage = prefs.getString(kLanguageKey);
   //
    print("ytyyyyy ${lotList.length}");

    if(storedLanguage != null) {
      selectedLanguage = storedLanguage;
      print("=========== $selectedLanguage ========");
      try {
        final url = "$baseUrl/mobile/lots/$id?langue=$selectedLanguage"; // Use the retrieved language code
        print("URL : $url");

        final response = await http.get(Uri.parse(url), headers: {
          'Authorization': 'Bearer $authToken',
          'Content-Type': 'application/json',
          'Charset': 'utf-8', // Replace with your authentication token
        });

        if (response.statusCode == 200) {
          lotList.clear();
          final data = json.decode(response.body);

          final lotData = LotsModel.fromJson(data);
          lotList.assignAll(lotData.result!);
          update();
        } else {
          print("HTTP request failed: ${response.statusCode}");
        }
      } catch (e) {
        print("Error fetching Lots : $e");
        //Get.offAll(() => LoginPage());
      }
    }
  }

  Future<void> envoyerDonneesDuction(String uniqueVerify,int concoursId,int candidatId,int juryId,int questionId,String critere,double note,String action) async {
    authToken = await apiService.getAuthToken();
    final url = '${baseUrl}/mobile/jury/deduction?unique_verify=${uniqueVerify}&concours_id=${concoursId}&candidat_id=${candidatId}&jury_id=${juryId}&question_id=${questionId}&critere=${critere}&note=${note}&action=${action}';
    print(" ------ $url ------");
    final headers = {
      'accept': 'application/json',
      'Authorization': 'Bearer $authToken',
    };

    try {
      // Sans réseau, la note est gardée sur l'appareil et renvoyée
      // automatiquement au retour de la connexion.
      final response = await PendingNotesService.to.post(url, kind: 'deduction');
      if (response == null) return;

      if (response.statusCode == 200) {
        // La requête a réussi, vous pouvez traiter la réponse ici si nécessaire
        print('Requête réussie: ${response.body}');
        final data = json.decode(response.body);
        if(data['status'] == true){
          Fluttertoast.showToast(
            msg: "${data['msg']}",
            toastLength: Toast.LENGTH_SHORT, // ou Toast.LENGTH_LONG
            gravity: ToastGravity.BOTTOM, // Position du toast (TOP, BOTTOM, CENTER)
            timeInSecForIosWeb: 2, // Durée d'affichage en secondes pour iOS et Web
            backgroundColor: kEncoursColor, // Couleur de fond du toast
            textColor: Colors.white, // Couleur du texte du toast
            fontSize: 25.0, // Taille de la police du texte du toast
          );
        }
      } else {
        // La requête a échoué, imprimez le code d'état et le corps de la réponse pour le débogage
        print('Échec de la requête: ${response.statusCode}, ${response.body}');
      }
    } catch (e) {
      // Une erreur s'est produite lors de la requête, imprimez l'erreur pour le débogage
      print('Erreur de la requête: $e');
    }
  }
  Future<void> envoyerDonneesNote(String uniqueVerify,int concoursId,int candidatId,int juryId,int questionId,String critere,double note) async {
    authToken = await apiService.getAuthToken();
    final url = '${baseUrl}/mobile/jury/deduction?unique_verify=${uniqueVerify}&concours_id=${concoursId}&candidat_id=${candidatId}&jury_id=${juryId}&question_id=${questionId}&critere=${critere}&note=${note}';

    final headers = {
      'accept': 'application/json',
      'Authorization': 'Bearer $authToken',
    };

    try {
      // Sans réseau, la note est gardée sur l'appareil et renvoyée
      // automatiquement au retour de la connexion.
      final response = await PendingNotesService.to.post(url, kind: 'note');
      if (response == null) return;

      if (response.statusCode == 200) {
        // La requête a réussi, vous pouvez traiter la réponse ici si nécessaire
        print('Requête réussie: ${response.body}');
        final data = json.decode(response.body);
        if(data['status'] == true){
          print(" ------  ------ question id $questionId   candidat $candidatId ---------------------");
          statusNote.value=data['status']==true;
          Fluttertoast.showToast(
            msg: "${data['msg']}",
            toastLength: Toast.LENGTH_SHORT, // ou Toast.LENGTH_LONG
            gravity: ToastGravity.BOTTOM, // Position du toast (TOP, BOTTOM, CENTER)
            timeInSecForIosWeb: 2, // Durée d'affichage en secondes pour iOS et Web
            backgroundColor: kEncoursColor, // Couleur de fond du toast
            textColor: Colors.white, // Couleur du texte du toast
            fontSize: 25.0, // Taille de la police du texte du toast
          );
        }else{
          Fluttertoast.showToast(
            msg: "${data['msg']}",
            toastLength: Toast.LENGTH_SHORT, // ou Toast.LENGTH_LONG
            gravity: ToastGravity.BOTTOM, // Position du toast (TOP, BOTTOM, CENTER)
            timeInSecForIosWeb: 2, // Durée d'affichage en secondes pour iOS et Web
            backgroundColor: Colors.red, // Couleur de fond du toast
            textColor: Colors.white, // Couleur du texte du toast
            fontSize: 25.0, // Taille de la police du texte du toast
          );
        }
      } else {
        // La requête a échoué, imprimez le code d'état et le corps de la réponse pour le débogage
        print('Échec de la requête: ${response.statusCode}, ${response.body}');
        print(" ------  ------ question id $questionId   candidat $candidatId ---------------------");
      }
    } catch (e) {
      // Une erreur s'est produite lors de la requête, imprimez l'erreur pour le débogage
      print('Erreur de la requête: $e');
    }
  }

  /*Future<void> fetchListCandidatsEnCours(int id) async {
    authToken = await apiService.getAuthToken();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final storedLanguage = prefs.getString(kLanguageKey);

    if (storedLanguage != null) {
      selectedLanguage = storedLanguage;

      try {
        final url = "$baseUrl/mobile/jury/candidat/encours/$id?langue=$selectedLanguage";
        print("URL : $url");

        final response = await http.get(Uri.parse(url), headers: {
          'Authorization': 'Bearer $authToken',
          'Content-Type': 'application/json',
          'Charset': 'utf-8',
        });

        if (response.statusCode == 200) {
          final data = json.decode(response.body);



          final candidatData = ListCandidatEnCoursModel.fromJson(data);
          candidatListEncours.assignAll([candidatData.result!]);
          selectedNom.value=candidatListEncours[0].firstname.toString();
          selectedPrenom.value=candidatListEncours[0].lastname.toString();
          questionsListEncours.assignAll(candidatListEncours[0].listQuestion!);
          idCandidatEncours.value=candidatListEncours[0].id.toString()??'';
          candidatIdEncour.value=candidatListEncours[0].id!;
          nomCandidatEncours.value=candidatListEncours[0].firstname.toString()??'';
          prenomCandidatEncours.value=candidatListEncours[0].lastname.toString()??'';
          desCandidatEncours.value=candidatListEncours[0].desc.toString()??'';
          ageCandidatEncours.value=candidatListEncours[0].dateNaiss.toString()??'';
          numeroCandidatEncours.value=candidatListEncours[0].numeroParticipation.toString()??'';
          imageCandidatEncours.value=candidatListEncours[0].image.toString()??'';
          paysCandidatEncours.value=candidatListEncours[0].pays.toString()??'';
          riwayaCandidatEncours.value=candidatListEncours[0].riwaya.toString()??'';
          statusPartiEncours.value=candidatListEncours[0].statusParticipation.toString()??'';
          questionsListEncours.value = candidatListEncours[0].listQuestion ?? [];
          print('${candidatListEncours[0].listQuestion}');
          fetchQuestionActuel(candidatListEncours[0].id.toString());
          print('-------------------------- Id du candidat en cours ${candidatListEncours[0].id.toString()}=======================');



          update();
        } else if(response.statusCode == 429){

          print("HTTP request failed with status 429 - Too Many Requests (retry $retryCount)");

          if (retryCount < maxRetries) {

            final delay = Duration(minutes: (baseDelay.inMilliseconds * pow(2, retryCount)).toInt());
            await Future.delayed(delay);
            await fetchListCandidatsEnCours(id);
            retryCount++;
          } else {

            print("Max retries reached, giving up");
            stopBackgroundTask();

          }
        } else {

        }
      } catch (e) {
        print("Error fetching Candidat en cours: $e");
      }
    }
  }*/
  Future<void> fetchListCandidatsEnCours(int id) async {
    authToken = await apiService.getAuthToken();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final storedLanguage = prefs.getString(kLanguageKey);

    if (storedLanguage != null) {
      selectedLanguage = storedLanguage;

      // Configurer Dio avec RetryInterceptor
      final dio = Dio();
      dio.interceptors.add(
        RetryInterceptor(
          dio: dio,
          logPrint: print, // spécifiez la fonction de journalisation (facultatif)
          retries: 1, // nombre de tentatives (facultatif)
          retryDelays: const [
            Duration(seconds: 1),

          ],
        ),
      );


    //  try {
        final url = "$baseUrl/mobile/jury/candidat/encours/$id?langue=$selectedLanguage";
        print("URL : $url");

        final response = await dio.get<dynamic>(url, options: Options(
          headers: {
            'Authorization': 'Bearer $authToken',
            'Content-Type': 'application/json',
            'Charset': 'utf-8',
          },
          validateStatus: null, // Ajoutez cette ligne pour désactiver la validation du statut
          sendTimeout: Duration(seconds: 5)
        ));
      print("  00000000000${response.data} 00000000000");
        if (response.statusCode == 200) {
          final data = response.data;
          print("  00000000000$data 00000000000");
          print("--------------fhjkljjljjjjljjjjjljl--${data}----------------------");

          final candidatData = ListCandidatEnCoursModel.fromJson(data);
          candidatListEncours.assignAll([candidatData.result!]);

          print("+++++++++++++++${ candidatListEncours}+++++++++++++++++++");

          flag.value=candidatData.flag.toString();
          //print('----Flag ${candidatData.flag.toString()} -------');
          selectedNom.value=candidatListEncours[0].firstname.toString();
          selectedPrenom.value=candidatListEncours[0].lastname.toString();
          questionsListEncours.assignAll(candidatListEncours[0].listQuestion!);
          idCandidatEncours.value=candidatListEncours[0].id??0;
          candidatIdEncour.value=candidatListEncours[0].id!;
          lotsCandidatEncours.value=candidatListEncours[0].lotId.toString();
          nomCandidatEncours.value=candidatListEncours[0].firstname.toString()??'';
          prenomCandidatEncours.value=candidatListEncours[0].lastname.toString()??'';
          desCandidatEncours.value=candidatListEncours[0].desc.toString()??'';
          ageCandidatEncours.value=candidatListEncours[0].dateNaiss.toString()??'';
          numeroCandidatEncours.value=candidatListEncours[0].numeroParticipation.toString()??'';
          imageCandidatEncours.value=candidatListEncours[0].image.toString()??'';
          paysCandidatEncours.value=candidatListEncours[0].pays.toString()??'';
          riwayaCandidatEncours.value=candidatListEncours[0].riwaya.toString()??'';
          lotStatus.value=candidatListEncours[0].lotStatus!;
          lastCandidat.value=candidatListEncours[0].lastcandidat!;
          lotfinishcandidat.value=candidatListEncours[0].lotquestionsfinished!;
          statusPartiEncours.value=candidatListEncours[0].statusParticipation.toString()??'';
          questionsListEncours.value = candidatListEncours[0].listQuestion ?? [];
          print('${candidatListEncours[0].listQuestion}');
          fetchQuestionActuel(candidatListEncours[0].id.toString());
          SharedPreferences prefs = await SharedPreferences.getInstance();

          prefs.setString('numero',candidatListEncours[0].numeroParticipation.toString()??'');
          print('-------------------------- Id du candidat en cours ${candidatListEncours[0].id.toString()}=======================');
          // Récupérer les préférences partagées


          // Récupérer le numéro actuel
          final String numeroActuel = prefs.getString('numeroActuel') ?? '';

          prefs.setString('numeroActuel', candidatListEncours[0].numeroParticipation.toString());
          // Comparer avec le numéro récupéré
          print("object ${candidatListEncours[0].numeroParticipation.toString()}  ${numeroActuel}");
          if (candidatListEncours[0].numeroParticipation.toString() == numeroActuel) {
            testActuel.value = true;
            print("Test ----------- $testActuel --------------");
          } else {
            testActuel.value = false;
            print("Test ----------- $testActuel --------------");
          }

          // Mettre à jour les préférences partagées avec le nouveau numéro
          prefs.setString('numeroActuel', candidatListEncours[0].numeroParticipation.toString());


          print(" --------reload ----------");


          update();
        } else if (response.statusCode == 429) {


        } else {
          // Gérer les autres erreurs
        }
    //  } catch (e) {
        print("Error fetching Candidat en cours: 2 $e");
        /*if (e is DioError && e.response?.statusCode == 429) {
          // Attendre pendant un certain temps avant de réessayer
          await Future.delayed(Duration(seconds: 10));
          // Réessayer la requête
          await fetchListCandidatsEnCours(id);
        } else {
          print("Error fetching Candidat en cours: $e");
          //Get.offAll(() => LoginPage());
        }*/
       // Get.offAll(() => LoginPage());
      //}
    }
  }




  Future<void> fetchListCandidatsInBackground(int id) async {
    // Votre logique ici
    fetchListCandidatsEnCours(id);
  }
  int _counter = 0;

  void startBackgroundTask(int id) {
    const duration = Duration(seconds: 30);
    bool _isFetching = false;

    // Démarrer la tâche en arrière-plan toutes les 10 secondes
    _timer = Timer.periodic(duration, (timer) async {
      print('Début de la tâche en arrière-plan...');

      // Vérifie si la fonction est déjà en cours d'exécution
      if (!_isFetching) {
        _isFetching = true;

        // Essayez d'appeler la fonction
        try {
          fetchListCandidatsInBackground(id);
        } catch (e) {
          // Si la requête échoue, attendez 5 secondes avant de réessayer
          if (e is DioError && e.response?.statusCode == 429) {
            print("HTTP request failed with status 429 - Too Many Requests");
            await Future.delayed(Duration(seconds: 5));
            startBackgroundTask(id);
          } else {
            // Gérer les autres erreurs
            print("Error fetching Candidat en cours: 1 $e");
          }
        }

        // Après la fin de l'appel, la fonction est considérée comme terminée
        _isFetching = false;
      }
      /*if (_counter == 1) {
        stopBackgroundTask();
        _counter = 0;
      } else {
        _counter++;
      }*/
      stopBackgroundTask();
    });
  }
  Future<void> envoyerChoixCandidat(int numeroCandidat, int lotNumber) async {
    authToken = await apiService.getAuthToken();
    final url = '$baseUrl/mobile/candidats/select/lot?numero_candidat=${numeroCandidat}&lot_number=$lotNumber';
    print(" ------ $url ------");
    final headers = {
      'accept': 'application/json',
      'Authorization': 'Bearer $authToken',
    };

    try {
      final response = await http.post(Uri.parse(url), headers: headers);

      if (response.statusCode == 200) {
        // La requête a réussi, vous pouvez traiter la réponse ici si nécessaire
        print('Requête réussie: ${response.body}');
        final data = json.decode(response.body);
        if(data['status'] == true){
          Fluttertoast.showToast(
            msg: "${data['msg']}",
            toastLength: Toast.LENGTH_SHORT, // ou Toast.LENGTH_LONG
            gravity: ToastGravity.BOTTOM, // Position du toast (TOP, BOTTOM, CENTER)
            timeInSecForIosWeb: 2, // Durée d'affichage en secondes pour iOS et Web
            backgroundColor: kEncoursColor, // Couleur de fond du toast
            textColor: Colors.white, // Couleur du texte du toast
            fontSize: 25.0, // Taille de la police du texte du toast
          );
        }else{
          Fluttertoast.showToast(
            msg: "${data['msg']}",
            toastLength: Toast.LENGTH_SHORT, // ou Toast.LENGTH_LONG
            gravity: ToastGravity.BOTTOM, // Position du toast (TOP, BOTTOM, CENTER)
            timeInSecForIosWeb: 2, // Durée d'affichage en secondes pour iOS et Web
            backgroundColor: Colors.red, // Couleur de fond du toast
            textColor: Colors.white, // Couleur du texte du toast
            fontSize: 25.0, // Taille de la police du texte du toast
          );
        }
      } else {
        // La requête a échoué, imprimez le code d'état et le corps de la réponse pour le débogage
        print('Échec de la requête: ${response.statusCode}, ${response.body}');
      }
    } catch (e) {
      // Une erreur s'est produite lors de la requête, imprimez l'erreur pour le débogage
      print('Erreur de la requête: $e');
    }
  }



  /*void startBackgroundTask(int id) {
    _timer = Timer.periodic(Duration(seconds: 20), (timer) {
      fetchListCandidatsInBackground(id);

    });
  }*/
  void stopBackgroundTask() {
    _timer.cancel();
  }

  Future<void> fetchQuestionActuel(String id) async {
    authToken = await apiService.getAuthToken();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final storedLanguage = prefs.getString(kLanguageKey);

    if (storedLanguage != null) {
      selectedLanguage = storedLanguage;

      try {
        final url = "$baseUrl/mobile/jury/candidat/question/actuel/$id?langue=$selectedLanguage";
        //print("URL : $url");

        final response = await http.get(Uri.parse(url), headers: {
          'Authorization': 'Bearer $authToken',
          'Content-Type': 'application/json',
          'Charset': 'utf-8',
        }).timeout(Duration(seconds: 3)); // Ajoutez le délai maximal ici (10 secondes dans cet exemple)

        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          //print("-------Data Question Actuel : ------- ${data['msg']}");

          if (data['result'] != null && data['result'] is List && data['result'].isEmpty) {
            // La liste dans data['result'] est vide
            // Faites quelque chose ici
            questionActuelTableVide.value=true;
            // print("------------- vide ${questionActuelTableVide.value=true} ${data['result'].isEmpty} -------------------");
          }else{
            questionActuelTableVide.value=false;
          }

          if(data['status'] ==false){

            questionMessage.value=data['msg'];
            questionStatus.value =data['status']=false;
            print("-------${data['status']}-======-====--===");
            /* Fluttertoast.showToast(
              msg: "${data['msg']}",
              toastLength: Toast.LENGTH_SHORT, // ou Toast.LENGTH_LONG
              gravity: ToastGravity.BOTTOM, // Position du toast (TOP, BOTTOM, CENTER)
              timeInSecForIosWeb: 2, // Durée d'affichage en secondes pour iOS et Web
              backgroundColor: Colors.red, // Couleur de fond du toast
              textColor: Colors.white, // Couleur du texte du toast
              fontSize: 25.0, // Taille de la police du texte du toast
            );*/
          }else{
            questionStatus.value =data['status']=true;
          }
          final questionActuelData = QuestionActuelModel.fromJson(data);
          if(questionActuelData.result !=null){
            questionActuelList.assignAll([questionActuelData.result!]);
          }

          //print("${questionActuelList.length} ============ question");
          startQuestion.value = data['status'];

          numeroQuestionEncours.value = questionActuelList[0].numeroPage ?? 0;
          last.value=questionActuelList[0].last!;
          idQuestionEncours.value=questionActuelList[0].questionId!;

          //prefs.setString('numeroPage', questionActuelList[0].numeroPage.toString());
          //print("-------------- mesg ${questionActuelData.msg} ---------------");


          //print("-------- status ${data['msg']} ------");

          update();
        } else {
          print("HTTP request failed: ${response.statusCode}");
        }
      } catch (e) {
        print("Error fetching Questio Actuel : $e");
        //Get.offAll(() => LoginPage());
      }
    }
  }



  void selectQuestion(QuestionModel question) {
    selectedQuestions.add(question);
  }

  void selectCritere(CritereModel critere) {
    selectedCriteres.add(critere);
  }

  Future<void> fetchClassementData() async {
    authToken = await apiService.getAuthToken();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final storedLanguage = prefs.getString(kLanguageKey);
    if(storedLanguage != null){
      selectedLanguage = storedLanguage;
      try {
        isLoading.value = true;

        final response = await Dio().get(
          '$baseUrl/mobile/notes/classement/1?langue=$selectedLanguage',
          options: Options(
            headers: {
              'accept': 'application/json',
              'Authorization': 'Bearer $authToken',
            },
          ),
        );

        if (response.statusCode == 200) {
          classementData.value = ClassementCandidatModel.fromJson(response.data);
          print("--==============ID ${classementData.value?.data![0].candidatId} --==============");
         print("-------------Statust classement --------------- ${classementData.value?.status==true} ${classementData.value?.data?.isNotEmpty??true}");
          if (classementData.value?.data?.isNotEmpty??true || classementData.value?.status==true) {
            statusClassement.value == true;

            print("-------------Statust classement --------------- ");
          } else {
            statusClassement.value == false;
          }

        } else {
          classementData.value = null;
        }
      } catch (e) {
        classementData.value = null;
      } finally {
        isLoading.value = false;
      }
    }


  }


  /*Future<void> sendVoteData() async {

    if (selectedQuestions.isNotEmpty && selectedCriteres.isNotEmpty) {
      final Map<String, dynamic> voteData = {
        "candidat_id": 1, // Remplacez par l'ID du candidat approprié
        "concours_id": 2, // Remplacez par l'ID du concours approprié
        "questions": [
          {
            "id": selectedQuestions[0].id,
            "criteres": [
              {
                "id": selectedCriteres[0].id,
                "note": noteController.note.value,
              }
            ],
          }
        ],
      };

      // Envoyez voteData à votre API
      final response = await http.post(
        Uri.parse('$baseUrl/mobile/jury/participants/vote/$id?langue=$selectedLanguage'),
        headers: {
          'Authorization': 'Bearer $authToken',
          'Content-Type': 'application/json'
        },
        body: jsonEncode(voteData),
      );

      if (response.statusCode == 200) {
        print('Vote réussi !');
      } else {
        print('Échec du vote. Statut de la réponse : ${response.statusCode}');
      }
    }
  }*/

  // Charge la langue sélectionnée depuis les shared preferences
  Map<String, Map<String, String>>? translations;

  Future<void> loadSelectedLanguage() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final storedLanguage = prefs.getString(kLanguageKey);

    if (storedLanguage != null) {
      selectedLanguage = storedLanguage;
      print("Trans $selectedLanguage");

      final translationsString = prefs.getString('$kLanguageKey.$selectedLanguage') ?? '{}';

      // Convertissez la chaîne JSON en dynamique (dynamic)
      final dynamic decodedTranslations = jsonDecode(translationsString);

      if (decodedTranslations is Map) {
        // Assurez-vous que decodedTranslations est une Map
        final Map<String, dynamic> translationsMap = decodedTranslations.cast<String, dynamic>();

        // Maintenant, vous pouvez travailler avec translationsMap comme une Map
        translations = {};

        for (final entry in translationsMap.entries) {
          if (entry.value is Map) {
            translations![entry.key] = entry.value.cast<String, String>();
          }
        }
      } else {
        // Gérez le cas où les données JSON ne correspondent pas aux attentes
        print("Les données JSON ne sont pas valides.");
        translations = {}; // Ou tout autre traitement nécessaire
      }

      MyAppTranslations myTranslations = MyAppTranslations();
      myTranslations.translations = translations!;
    } else {
      selectedLanguage = 'ar';
      // Première ouverture : aucune langue enregistrée, on part sur l'arabe.
      translations = {'ar': MyAppTranslations().translations['ar'] ?? {}};

      MyAppTranslations myTranslations = MyAppTranslations();
      myTranslations.translations = translations!;
    }

    Get.updateLocale(Locale(selectedLanguage));
  }


  Future<void> changeLanguage(String language) async {
    // Met à jour la langue sélectionnée
    selectedLanguage = language;

    // Enregistre la nouvelle langue dans les shared preferences
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString(kLanguageKey, language);

    final competitionController = Get.find<CompetitionController>();
    competitionController.selectedLanguageCode = language;
    competitionController.fetchCompetitions();
    // Met à jour les traductions associées à cette langue
    final translations = MyAppTranslations().translations[language] ?? {};
    prefs.setString('$kLanguageKey.$language', jsonEncode(translations));

    // Met à jour la langue du widget DropdownButton
    Get.updateLocale(Locale(language));
  }


}
