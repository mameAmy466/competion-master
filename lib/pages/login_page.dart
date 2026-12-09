import 'dart:developer';

import 'package:competition_prix/pages/export_pages.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../controller/auth_controller.dart';
import '../controller/competition_controller.dart';
import '../controller/language_controller.dart';
import '../model/language_model.dart';
import '../utilis/export_utilis.dart';
import '../services/export_services.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ApiService authService = ApiService();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final languageController = Get.put(LanguageController());
  final CompetitionController competitionController = Get.find();
  final LanguageController Controller = Get.find();
  final authenticationController = Get.find<AuthController>();
  bool passwordVisible = false;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    // Charge la langue sélectionnée depuis les shared preferences
    languageController.loadSelectedLanguage();
    Responsive.setOrientations([
      DeviceOrientation.landscapeRight,
      DeviceOrientation.landscapeLeft,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    Orientation deviceOrientation = MediaQuery.of(context).orientation;
    final bool isPhone = Responsive.isPhone(context);
    final double screenWidth = MediaQuery.of(context).size.width;
    //log("message $deviceOrientation");
    return Scaffold(
      body: SingleChildScrollView(
        child: Container(
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.height,
          decoration: const BoxDecoration(
            image: DecorationImage(
                image: AssetImage('assets/images/back.png'),
                filterQuality: FilterQuality.high,
                fit: BoxFit.cover),
          ),
          child: deviceOrientation == Orientation.portrait && !isPhone
              ? Column(
                  children: [
                    Align(
                      alignment: Alignment.bottomRight,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 30.0, vertical: 30),
                        child: Container(
                          padding: EdgeInsets.all(10),
                          height: 50,
                          decoration: BoxDecoration(
                            color: kBackgoundColor,
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(
                              color: Color(0xff4991FD).withOpacity(0.1),
                              width: 4,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x19101828),
                                blurRadius: 18,
                                offset: Offset(0, 0),
                              ),
                            ],
                          ),
                          child: Center(
                            widthFactor: 1.0,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10.0),
                                  child: Text(
                                    'lesLaangues'.tr,
                                    style: TextStyle(
                                        fontSize: 17, color: Colors.white),
                                  ),
                                ),
                                GetBuilder<LanguageController>(
                                  builder: (controller) {
                                    if (controller.selectedLanguage == null) {
                                      // Shared preference is not configured, load the default language
                                      controller.loadSelectedLanguage();
                                    }

                                    return DropdownButton<String>(
                                      value: controller.selectedLanguage,
                                      onChanged: (String? value) {
                                        controller.changeLanguage(value!);
                                      },
                                      dropdownColor: Colors.blue,
                                      underline: SizedBox.shrink(),
                                      icon: RotatedBox(
                                          quarterTurns: 3,
                                          child: Icon(Icons.arrow_back_ios,
                                              size: 15, color: Colors.white)),
                                      style: TextStyle(color: Colors.white),
                                      items: controller.languages
                                          .map((language) => DropdownMenuItem(
                                                value: language,
                                                child: Text(
                                                    language.toUpperCase()),
                                              ))
                                          .toList(),
                                    );
                                  },
                                )
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Center(
                      child: Stack(
                        children: [
                          Container(
                            width: 510,
                            height: 498,
                            decoration: BoxDecoration(
                              color: kBackgoundColor,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Color(0xff4991FD).withOpacity(0.1),
                                width: 4,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x19101828),
                                  blurRadius: 18,
                                  offset: Offset(0, 0),
                                ),
                              ],
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 17.0, horizontal: 20),
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 10.0),
                                      child: Align(
                                          alignment: Alignment.topLeft,
                                          child: Padding(
                                            padding: EdgeInsets.symmetric(
                                                vertical: 10.0),
                                            child: Text(
                                              "lesUtilisateur".tr,
                                              style: TextStyle(
                                                  fontFamily: 'manrope',
                                                  fontSize: 16,
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w400),
                                            ),
                                          )),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10.0, vertical: 10),
                                      child: TextFormField(
                                        controller: _usernameController,
                                        style: TextStyle(
                                            color: Colors.white, fontSize: 15),
                                        decoration: InputDecoration(
                                          border: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(5.0),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderSide: BorderSide(
                                                color: Colors
                                                    .white), // Couleur de la bordure lorsque le champ est activé
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderSide: BorderSide(
                                                color: Colors.blue
                                                    .shade200), // Couleur de la bordure lorsque le champ n'est pas activé
                                          ),
                                          fillColor: Colors.blue.shade50,
                                        ),
                                        validator: (value) {
                                          if (value!.isEmpty) {
                                            return 'lesChampsNom'.tr;
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 10.0),
                                      child: Align(
                                          alignment: Alignment.topLeft,
                                          child: Padding(
                                            padding: EdgeInsets.symmetric(
                                                vertical: 10.0),
                                            child: Text(
                                              'lesPasse'.tr,
                                              style: TextStyle(
                                                  fontFamily: 'manrope',
                                                  fontSize: 16,
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w400),
                                            ),
                                          )),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10.0, vertical: 10),
                                      child: TextFormField(
                                        controller: _passwordController,
                                        style: TextStyle(
                                            color: Colors.white, fontSize: 14),
                                        decoration: InputDecoration(
                                          border: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(5.0),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderSide: BorderSide(
                                                color: Colors
                                                    .white), // Couleur de la bordure lorsque le champ est activé
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderSide: BorderSide(
                                                color: Colors.blue
                                                    .shade200), // Couleur de la bordure lorsque le champ n'est pas activé
                                          ),
                                          fillColor: Colors.blue.shade50,
                                        ),
                                        // obscureText: passwordVisible ?false: true,
                                        validator: (value) {
                                          if (value!.isEmpty) {
                                            return 'lesChampsPassword'.tr;
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                    const SizedBox(height: 25),
                                    ElevatedButton(
                                      onPressed: () async {
                                        if (_formKey.currentState!.validate()) {
                                          final username =
                                              _usernameController.text;
                                          final password =
                                              _passwordController.text;

                                          authService.authenticate(
                                              username, password, context);

                                          /*if (loggedIn) {
                                      // L'authentification a réussi, redirigez l'utilisateur vers la page d'accueil
                                      Get.offAll(() => HomePage());
                                    } else {
                                      // L'authentification a échoué, affichez un message d'erreur
                                      Get.snackbar('Erreur', 'L\'authentification a échoué. Veuillez réessayer.');
                                    }*/
                                        }
                                      },
                                      child: SizedBox(
                                        width:
                                            MediaQuery.of(context).size.width /
                                                3,
                                        height: 60,
                                        child: Center(
                                            child: Text('lesConnection'.tr,
                                                style: TextStyle(
                                                    fontFamily: 'manrope',
                                                    fontSize: 30,
                                                    color: Colors.white,
                                                    fontWeight:
                                                        FontWeight.w700))),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                )
              : SingleChildScrollView(
                  child: Column(
                    children: [
                      Align(
                        alignment: Alignment.bottomRight,
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: isPhone ? 20.0 : 55.0,
                              vertical: isPhone ? 20 : 34),
                          child: Container(
                            padding: EdgeInsets.all(10),
                            width: isPhone ? null : screenWidth / 6,
                            height: isPhone ? 56 : 70,
                            decoration: BoxDecoration(
                              color: kEncoursColor,
                              borderRadius: BorderRadius.circular(13),
                              border: Border.all(
                                color: kEncoursColor.withOpacity(0.1),
                                width: 4,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x19101828),
                                  blurRadius: 18,
                                  offset: Offset(0, 0),
                                ),
                              ],
                            ),
                            child: Center(
                              widthFactor: isPhone ? 1.0 : null,
                              child: GetBuilder<LanguageController>(
                                builder: (controller) {
                                  if (controller.selectedLanguage == null) {
                                    // Les préférences partagées ne sont pas configurées, chargez la langue par défaut
                                    controller.loadSelectedLanguage();
                                  }

                                  // Convert the selected language to a CodeLanguageModel object
                                  CodeLanguageModel? selectedLanguageModel;
                                  if (controller.selectedLanguage != null) {
                                    selectedLanguageModel =
                                        controller.languageModel.firstWhere(
                                      (language) =>
                                          language.code ==
                                          controller.selectedLanguage,
                                      orElse: () => CodeLanguageModel(
                                          code: 'default',
                                          name:
                                              'Langue par défaut'), // Valeur par défaut
                                    );
                                  }

                                  return Row(
                                    mainAxisSize: isPhone
                                        ? MainAxisSize.min
                                        : MainAxisSize.max,
                                    children: [
                                      /*Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                                        child: Text(
                                          'lesLaangues'.tr , // Affiche le nom de la langue sélectionnée
                                          style: TextStyle(
                                            fontSize: 8,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),*/
                                      DropdownButton<CodeLanguageModel>(
                                        value: controller.languageModel
                                                .contains(selectedLanguageModel)
                                            ? selectedLanguageModel
                                            : null,
                                        onChanged: (CodeLanguageModel? value) {
                                          // Mettez à jour la langue sélectionnée
                                          if (value != null) {
                                            controller
                                                .changeLanguage(value.code!);
                                          }
                                        },
                                        dropdownColor: kEncoursColor,
                                        underline: SizedBox.shrink(),
                                        icon: RotatedBox(
                                          quarterTurns: 3,
                                          child: Icon(Icons.arrow_back_ios,
                                              size: 10, color: Colors.white),
                                        ),
                                        style: TextStyle(color: Colors.white),
                                        items: controller.languageModel
                                            .map((language) => DropdownMenuItem<
                                                    CodeLanguageModel>(
                                                  value: language,
                                                  child: Text(language.name!
                                                      .toUpperCase()), // Affiche le nom de la langue
                                                ))
                                            .toList(),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                      Stack(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(bottom: 20.0),
                            child: Align(
                              alignment: Alignment.center,
                              child: Container(
                                width: isPhone
                                    ? (screenWidth - 32).clamp(0.0, 410.0)
                                    : 410,
                                height: 420,
                                decoration: BoxDecoration(
                                  color: kBackgoundColor,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: Color(0xff06883E).withOpacity(0.3),
                                    width: 4,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x19101828),
                                      blurRadius: 14,
                                      offset: Offset(0, 0),
                                    ),
                                  ],
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 14.0, horizontal: 20),
                                  child: Form(
                                    key: _formKey,
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Container(
                                          width: 150,
                                          height: 60,
                                          decoration: const BoxDecoration(
                                              image: DecorationImage(
                                                  image: AssetImage(
                                                      'assets/images/logo.png'),
                                                  fit: BoxFit.cover)),
                                        ),
                                        Padding(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 10.0),
                                          child: Align(
                                              alignment: Alignment.topLeft,
                                              child: Padding(
                                                padding: EdgeInsets.symmetric(
                                                    vertical: 10.0),
                                                child: Text(
                                                  "lesUtilisateur".tr,
                                                  style: TextStyle(
                                                      fontFamily: 'manrope',
                                                      fontSize: 16,
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.w400),
                                                ),
                                              )),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10.0, vertical: 10),
                                          child: TextFormField(
                                            controller: _usernameController,
                                            style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 15),
                                            decoration: InputDecoration(
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(5.0),
                                              ),
                                              focusedBorder: OutlineInputBorder(
                                                borderSide: BorderSide(
                                                    color: Colors
                                                        .white), // Couleur de la bordure lorsque le champ est activé
                                              ),
                                              enabledBorder: OutlineInputBorder(
                                                borderSide: BorderSide(
                                                    color: Colors.blue
                                                        .shade200), // Couleur de la bordure lorsque le champ n'est pas activé
                                              ),
                                              fillColor: Colors.blue.shade50,
                                            ),
                                            validator: (value) {
                                              if (value!.isEmpty) {
                                                return 'lesChampsNom'.tr;
                                              }
                                              return null;
                                            },
                                          ),
                                        ),
                                        Padding(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 10.0),
                                          child: Align(
                                              alignment: Alignment.topLeft,
                                              child: Padding(
                                                padding: EdgeInsets.symmetric(
                                                    vertical: 10.0),
                                                child: Text(
                                                  "lesPasse".tr,
                                                  style: TextStyle(
                                                      fontFamily: 'manrope',
                                                      fontSize: 15,
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.w400),
                                                ),
                                              )),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10.0, vertical: 10),
                                          child: TextFormField(
                                            controller: _passwordController,
                                            style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 14),
                                            decoration: InputDecoration(
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(5.0),
                                              ),
                                              focusedBorder: OutlineInputBorder(
                                                borderSide: BorderSide(
                                                    color: Colors
                                                        .white), // Couleur de la bordure lorsque le champ est activé
                                              ),
                                              enabledBorder: OutlineInputBorder(
                                                borderSide: BorderSide(
                                                    color: Colors.blue
                                                        .shade200), // Couleur de la bordure lorsque le champ n'est pas activé
                                              ),
                                              fillColor: Colors.blue.shade50,
                                              suffixIcon: IconButton(
                                                icon: Icon(
                                                  passwordVisible
                                                      ? Icons.visibility
                                                      : Icons.visibility_off,
                                                  color: Colors.white,
                                                ),
                                                onPressed: () {
                                                  setState(() {
                                                    passwordVisible =
                                                        !passwordVisible;
                                                  });
                                                },
                                              ),
                                            ),
                                            obscureText:
                                                passwordVisible ? false : true,
                                            validator: (value) {
                                              if (value!.isEmpty) {
                                                return 'lesChampsPassword'.tr;
                                              }
                                              return null;
                                            },
                                          ),
                                        ),
                                        SizedBox(height: 20),
                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: kEncoursColor,
                                            // Remplacez la couleur par celle que vous souhaitez
                                            // Autres propriétés de style ici
                                          ),
                                          onPressed: () async {
                                            /*if (_formKey.currentState!.validate()) {
                                    final username = _usernameController.text;
                                    final password = _passwordController.text;

                                    authService.authenticate(username, password);


                                  }*/
                                            if (_formKey.currentState!
                                                .validate()) {
                                              final username =
                                                  _usernameController.text;
                                              final password =
                                                  _passwordController.text;

                                              final loggedIn = await authService
                                                  .authenticate(username,
                                                      password, context);
                                              competitionController
                                                  .fetchCompetitions();
                                              languageController
                                                  .fetchCompetitions();
                                              languageController
                                                  .selectedCompetitionName
                                                  .value = languageController
                                                      .selectedCompetitionName
                                                      .toString() ??
                                                  '';
                                              competitionController.selectedId
                                                  .value = languageController
                                                      .selectedIdConcour
                                                      .toString() ??
                                                  '';
                                              languageController.fetchConcours(
                                                  languageController
                                                          .selectedIdConcour
                                                          .toString() ??
                                                      '');
                                            }
                                          },
                                          child: SizedBox(
                                            width: isPhone
                                                ? double.infinity
                                                : screenWidth / 3,
                                            height: 40,
                                            child: Center(
                                                child: Text('lesConnection'.tr,
                                                    style: TextStyle(
                                                        fontFamily: 'manrope',
                                                        fontSize: 20,
                                                        color: Colors.white,
                                                        fontWeight:
                                                            FontWeight.w700))),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          Padding(
                            padding: EdgeInsets.only(bottom: 50.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: double.infinity,
                                  child: Wrap(
                                  alignment: WrapAlignment.center,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      'prix'.tr.toUpperCase(),
                                      style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: Colors.black,
                                          fontSize: isPhone ? 18 : 25,
                                          letterSpacing: 1,
                                          fontFamily: 'openSans'),
                                    ),
                                    SizedBox(
                                      width: 5,
                                    ),
                                    Text(
                                      'president'.tr.toUpperCase(),
                                      style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: kEncoursColor,
                                          fontSize: isPhone ? 18 : 25,
                                          letterSpacing: 1),
                                    ),
                                    SizedBox(
                                      width: 5,
                                    ),
                                    Text(
                                      'pour'.tr.toUpperCase(),
                                      style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: kEncoursColor,
                                          fontSize: isPhone ? 18 : 25,
                                          letterSpacing: 1,
                                          fontFamily: 'openSans'),
                                    ),
                                  ],
                                ),
                                ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Flexible(child: Text(
                                      'coran'.tr.toUpperCase(),
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: kEncoursColor,
                                          fontSize: isPhone ? 18 : 25,
                                          letterSpacing: 1,
                                          fontFamily: 'openSans'),
                                    )),
                                  ],
                                ),
                              ],
                            ),
                          )
                        ],
                      )
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
