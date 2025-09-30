import 'dart:convert';
import 'dart:developer';

import 'package:competition_prix/model/export_models.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../controller/competition_controller.dart';
import '../controller/language_controller.dart';
import '../utilis/export_utilis.dart';
import '../pages/home_page.dart';

class ApiService {
  //static const baseUrl = 'https://dev.acan.group/competition/api';
  final Future<SharedPreferences> _prefs = SharedPreferences.getInstance();

  AuthModel? authModel;
  String? token;
  String? isPresidentJury;
  String? idJury;
  String? type;
  String? firstName;
  String? lastName;
  String? userName;
  String? image;


  Future<bool> authenticate(String username, String password,BuildContext context) async {
    try {
      const loginUrl = '$baseUrl/login';
      final response = await http.post(
        Uri.parse(loginUrl),
        body: {
          'username': username,
          'password': password,
        },
      );
      //log("status code response ${response.statusCode}");
      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        var data = jsonResponse;
        log("======================");
        //log("User ${data['user']['is_president_jury']}");
        log("====================");
        if (data['status'] == true) {

          token = data['token'];
          isPresidentJury = data['user']['is_president_jury'].toString();
          idJury= data['user']['id'].toString();
          type=data['user']['type'].toString();
          firstName=data['user']['firstname'].toString();
          lastName=data['user']['lastname'].toString();
          userName=data['user']['user_name'].toString();
          image=data['user']['image'].toString();
          log(" ------------Prenom: $firstName :Nom $lastName Type: $userName =============");
          log(" ---------TOKEN ---------: $token");
          //isPresidentJury = data['is_president_jury'];
          final SharedPreferences? prefs = await _prefs;
          await prefs?.setString('token', token??'');
          await prefs?.setString('isPresidentJury', isPresidentJury??'');
          await prefs?.setString('idJury', idJury??'');
          await prefs?.setString('type', type??'');
          await prefs?.setString('firstname', firstName??'');
          await prefs?.setString('lastname', lastName??'');
          await prefs?.setString('username', userName??'');
          await prefs?.setString('image', image??'');

          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => Center(
              child: CircularProgressIndicator(),
            ),
          );
          await Future.delayed(const Duration(seconds: 3));



          Get.offAll(() => HomePage());
        } else {
          Get.snackbar(
              'error'.tr,'',
              backgroundColor: Colors.red,
              colorText: Colors.white,

              snackPosition: SnackPosition.BOTTOM,
            messageText: Text('lesErreur'.tr,style: TextStyle(fontSize: 20,color: Colors.white),),
          );
        }
      } else {
        Get.snackbar(

            'Erreur', 'L\'authentification a échoué. Veuillez réessayer.',
          backgroundColor: Colors.red,

          snackPosition: SnackPosition.BOTTOM
        );
      }
    } on Exception catch (e) {
      Get.snackbar(
          'Erreur', '$e');
    }
    return false;
  }

  Future<void> logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.clear();

  }
  Future<String?> getAuthToken() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }
  Future<String?> getIsPresidenJury() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('isPresidentJury');
  }
  Future<String?> getIdJury() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('idJury');
  }
  Future<String?> getType() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('type');
  }
  Future<String?> getFirstName() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('firstname');
  }
  Future<String?> getLastName() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('lastname');
  }
  Future<String?> getUserName() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('username');
  }
  Future<String?> getImage() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('image');
  }
}
