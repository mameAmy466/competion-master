import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import '../helper/export_helper.dart';
import '../services/export_services.dart';
class AuthController extends GetxController {
  final authService = ApiService();

  final RxBool isAuthenticated = false.obs;
  BuildContext? context;
  @override
  void onInit() async {
    super.onInit();
    await checkAuthentication(); // Attendez la vérification de l'authentification
  }

  Future<void> checkAuthentication() async {
    final isAuthenticatedValue = await SharedPreferencesHelper.getBool('isAuthenticated');
    if (isAuthenticatedValue != null && isAuthenticatedValue) {
      isAuthenticated.value = true;
    }
    log("message ${isAuthenticated.value}");
  }

  Future<void> login(String username, String password) async {
    final success = await authService.authenticate(username, password,context!);
    if (success) {
      isAuthenticated.value = true;
      await SharedPreferencesHelper.setBool('isAuthenticated', true); // Attendez que les préférences partagées soient mises à jour
    }
  }

  void logout() {
    isAuthenticated.value = false;
    SharedPreferencesHelper.setBool('isAuthenticated', false); // Mettez à jour les préférences partagées
  }
}

