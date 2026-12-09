import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ConnexionController extends GetxController {
  var isConnected = true.obs;

  @override
  void onInit() {
    super.onInit();
    checkConnectivity();
    Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> result) {
      checkConnectivity();
    });
  }

  Future<void> checkConnectivity() async {
    var connectivityResult = await Connectivity().checkConnectivity();

    if (connectivityResult.every((r) => r == ConnectivityResult.none)) {
      isConnected.value = false;
      showNoConnectionDialog();
    } else {
      isConnected.value = true;
    }
  }

  void showNoConnectionDialog() {
    Get.defaultDialog(
      title: "Pas de connexion",
      middleText: "Veuillez vous connecter à Internet pour utiliser l'application.",
      confirm: ElevatedButton(
        onPressed: () {
          Get.back(closeOverlays: true); // Ferme le dialogue
        },
        child: Text("OK"),
      ),
    );
  }
}
