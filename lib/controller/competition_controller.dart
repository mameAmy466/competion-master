import 'dart:convert';
import 'dart:developer';

import 'package:competition_prix/services/export_services.dart';
import 'package:competition_prix/utilis/export_utilis.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../model/export_models.dart';
import '../pages/login_page.dart';
import 'language_controller.dart';
class CompetitionController extends GetxController {
  ApiService apiService =ApiService();
  String? authToken;
  String? languageCode;
  var competitionList = <ResultCompetitionModel>[].obs;
  String selectedLanguageCode = Get.find<LanguageController>().selectedLanguage;
  RxString selectedCompetitionName = "".obs;
  RxInt idJury = 0.obs;
  final LanguageController languageController = Get.find();
  RxString selectedID = "".obs;

  RxString selectedId = "".obs;
  String? oldSelectedLanguageCode;

  getTokens() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    log("message Token ${prefs.getString('token')}");
    return prefs.getString('token');

  }

  saveSelectedLanguageCode() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('selectedLanguageCode', selectedLanguageCode);
  }

  getCode() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('selectedLanguageCode') ?? 'fr';
  }

  //CompetitionController(this.authToken);
  @override
  void onInit() {
    super.onInit();
    fetchCompetitions();
    apiService.getAuthToken();

    getTokens();


  }

  Future<void> fetchCompetitions() async {
    authToken = await getTokens();
    log('selectedLanguageCode : $selectedLanguageCode');
    oldSelectedLanguageCode = await getCode(); // Get the previously selected language code
    if (selectedLanguageCode != oldSelectedLanguageCode) {
      // Language has changed, so save the new language code and reload the competitions
      log("old $oldSelectedLanguageCode");
      await saveSelectedLanguageCode();
      languageCode = await getCode(); // Get the updated language code
      competitionList.clear(); // Clear the existing competition list
    } else {
      // Language has not changed, so just get the current language code
      languageCode = await getCode();
      log("New $languageCode");
    }

    try {
      final url = "$baseUrl/mobile/jury/competitions?langue=$languageCode"; // Use the retrieved language code
      log("URL : $url");

      final response = await http.get(Uri.parse(url), headers: {
        'Authorization': 'Bearer $authToken',
        'Content-Type': 'application/json',
        'Charset': 'utf-8', // Replace with your authentication token
      });

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        log("Data Competittion : ${data}");
        final competitionData = CompetitionModels.fromJson(data);
        competitionList.assignAll(competitionData.result!);
        selectedCompetitionName.value='GRAND PRIX NATIONAL NAFAR POUR LE RECITAL DU SAINT CORAN';
        selectedID.value=competitionList[0].id.toString();


        log("jai click langue");
        log("com ${selectedCompetitionName}");

        update();
      } else if(response.statusCode == 429){
        print("HTTP request failed: ${response.statusCode}");
        Get.offAll(() => LoginPage());

      }
    } catch (e) {
      print("Error fetching competitions: $e");

      Get.offAll(() => LoginPage());
    }
  }

}
