import 'dart:math';
import 'package:competition_prix/utilis/constants.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../utilis/responsive.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

import '../controller/competition_controller.dart';
import '../controller/language_controller.dart';
import '../model/language_model.dart';
import '../services/auth_service.dart';
import '../utilis/colors.dart';
import 'drawer_page.dart';


class CongratulationPage extends StatefulWidget {
  @override
  _CongratulationPageState createState() => _CongratulationPageState();
}

class _CongratulationPageState extends State<CongratulationPage> {
  late ConfettiController _controllerCenter;
  late ConfettiController _controllerCenterRight;
  late ConfettiController _controllerCenterLeft;
  late ConfettiController _controllerTopCenter;
  late ConfettiController _controllerBottomCenter;

  bool status = false;
  ApiService apiService = ApiService();
  var scaffold = GlobalKey<ScaffoldState>();
  final CompetitionController competitionController = Get.find();
  final LanguageController languageController = Get.find();
  var type;

  @override
  void initState() {
    super.initState();

    Responsive.setOrientations([
      DeviceOrientation.landscapeRight,

    ]);
  }

  @override
  void dispose() {

    Responsive.setOrientations(
        [
          DeviceOrientation.landscapeRight,

        ]
    );
    super.dispose();
  }

  /// A custom Path to paint stars.
  Path drawStar(Size size) {
    // Method to convert degree to radians
    double degToRad(double deg) => deg * (pi / 180.0);

    const numberOfPoints = 5;
    final halfWidth = size.width / 2;
    final externalRadius = halfWidth;
    final internalRadius = halfWidth / 2.5;
    final degreesPerStep = degToRad(360 / numberOfPoints);
    final halfDegreesPerStep = degreesPerStep / 2;
    final path = Path();
    final fullAngle = degToRad(360);
    path.moveTo(size.width, halfWidth);

    for (double step = 0; step < fullAngle; step += degreesPerStep) {
      path.lineTo(halfWidth + externalRadius * cos(step),
          halfWidth + externalRadius * sin(step));
      path.lineTo(halfWidth + internalRadius * cos(step + halfDegreesPerStep),
          halfWidth + internalRadius * sin(step + halfDegreesPerStep));
    }
    path.close();
    return path;
  }

  @override
  Widget build(BuildContext context) {
    //languageController.fetchConcours(competitionController.selectedID.toString()??'');
   // languageController.fetchCompetitions();


    print('------>competition ${competitionController.selectedCompetitionName}');
    //_controllerCenter.play();
    //_controllerCenterRight.play();
    final isPhone = Responsive.isPhone(context);
    final Widget podiumThird = Stack(
                      children: [

                        Column(
                          children: [


                            Container(
                              width: 200,
                              height: 250,
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  color: Color(0xffe9c922)),
                              child: Column(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                                    child: Container(
                                      width: 190,
                                      height: 140,
                                        decoration: BoxDecoration(
                                            border: Border.all(color: Colors.white,width: 3,),
                                            borderRadius: BorderRadius.circular(16)
                                        ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: UtilitiesClass.buildCachedNetworkImage('${languageController.classementData.value?.data![2].image.toString()??''}', 192, 140),
                                      ),

                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 10.0),
                                    child: Text(
                                        "${languageController.classementData.value?.data![2].firstname.toString()??''}   ${languageController.classementData.value?.data![2].firstname.toString()??''}",
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xff138017),
                                        ),
                                      maxLines: 1, // Set the maximum number of lines
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 20.0,vertical: 8),
                                    child: Row(
                                      //mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                            "Pays : ${languageController.classementData.value?.data![2].pays.toString().replaceAll("République du ", "").replaceAll("République fédérale du", "").replaceAll("République de ", "")??''}",
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w400,
                                              color: Color(0xff138017)
                                            ),
                                          maxLines: 1, // Set the maximum number of lines
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Row(
                                          children: [
                                            Icon(Icons.star,color: Color(0xff138017),),

                                          ],
                                        )
                                      ],
                                    ),
                                  )
                                ],
                              ),

                            ),
                          ],
                        ),
                        Positioned(
                          top: -1,
                          left: 1,
                          child: Image.asset(
                            "assets/images/eclips3.png",
                            width: 40,
                            height: 40,
                          ),),
                      ],
                    );
    final Widget podiumFirst = Stack(
                      children: [

                        Column(
                          children: [


                            Container(
                                width: 240,
                                height: 266,
                                decoration:     BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    color: Color(0xff137f17)
                                ),
                              child: Column(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                                    child: Container(
                                      width: 216,
                                      height: 155,
                                      decoration: BoxDecoration(
                                        border: Border.all(color: Colors.white,width: 3,),
                                        borderRadius: BorderRadius.circular(16)
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: UtilitiesClass.buildCachedNetworkImage('${languageController.classementData.value?.data![0].image.toString()??''}', 216, 155),
                                      ),

                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 10.0),
                                    child: Text(
                                        "${languageController.classementData.value?.data![0].firstname.toString()??''}   ${languageController.classementData.value?.data![0].firstname.toString()??''}",
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      maxLines: 1, // Set the maximum number of lines
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 20.0,vertical: 8),
                                    child: Row(
                                      //mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                            "Pays : ${languageController.classementData.value?.data![0].pays.toString().replaceAll("République du ", "").replaceAll("République fédérale du", "").replaceAll("République de ", "")??''}",
                                            style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w400,
                                                color: Colors.white
                                            ),
                                          maxLines: 1, // Set the maximum number of lines
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Row(
                                          children: [
                                            Icon(Icons.star,color: Colors.white,),
                                            Icon(Icons.star,color: Colors.white,),
                                            Icon(Icons.star,color: Colors.white,),

                                          ],
                                        )
                                      ],
                                    ),
                                  )
                                ],
                              ),

                            ),
                          ],
                        ),
                        Positioned(
                          top: 1,
                          left: 1,
                          child: Image.asset(
                            "assets/images/eclips1.png",
                            width: 50,
                            height: 50,
                          ),),
                      ],
                    );
    final Widget podiumSecond = Stack(
                      children: [

                        Column(
                          children: [


                            Container(
                              width: 200,
                              height: 250,
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    color: Color(0xfff49800)),
                              child: Column(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                                    child: Container(
                                      width: 190,
                                      height: 140,
                                        decoration: BoxDecoration(
                                            border: Border.all(color: Colors.white,width: 3,),
                                            borderRadius: BorderRadius.circular(16)
                                        ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: UtilitiesClass.buildCachedNetworkImage('${languageController.classementData.value?.data![1].image.toString()??''}', 192, 143),
                                      ),

                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 10.0),
                                    child: Text(
                                        "${languageController.classementData.value?.data![1].firstname.toString()??''}   ${languageController.classementData.value?.data![1].firstname.toString()??''}",
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        )
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 7),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            "Pays : ${languageController.classementData.value?.data?[1].pays?.toString().replaceAll("République du ", "").replaceAll("République fédérale du", "").replaceAll("République de ", "") ?? ''}",
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w400,
                                              color: Colors.white,
                                            ),
                                            maxLines: 1, // Set the maximum number of lines
                                            overflow: TextOverflow.ellipsis, // Handle overflow by showing ellipsis
                                          ),
                                        ),
                                        Row(
                                          children: [
                                            Icon(Icons.star, color: Colors.white),
                                            Icon(Icons.star, color: Colors.white),
                                          ],
                                        )
                                      ],
                                    ),
                                  )

                                ],
                              ),

                            ),
                          ],
                        ),
                        Positioned(
                          top: -1,
                          left: 140,
                          child: Image.asset(
                            "assets/images/eclips2.png",
                            width: 50,
                            height: 50,
                          ),),
                      ],
                    );
    return Scaffold(
      key: scaffold,
      appBar: AppBar(
        backgroundColor: kAppBarColor,

        leading: GestureDetector(
          onTap: (){
            scaffold.currentState?.openDrawer();
          },
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Container(
              width: 30,
              height: 40,
              decoration: BoxDecoration(
                  image: DecorationImage(
                      image: AssetImage('assets/images/menu.png'),
                    fit: BoxFit.cover
                  ),

              ),
            ),
          ),
        ),
        title: Obx((){
          return Text(competitionController.selectedCompetitionName.toString()??'',style: TextStyle(fontWeight: FontWeight.w400,fontFamily: 'openSans',fontSize: 20,letterSpacing: 1,color: Colors.white),);
        }),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15.0),
            child: Row(
              children: [

                SizedBox(
                  width: 20,
                ),

              ],
            ),
          )

        ],
      ),
      drawer: DrawerPage(),
      body: Container(
        width: MediaQuery.of(context).size.width,
        height: MediaQuery.of(context).size.height,
        decoration: BoxDecoration(
            image: DecorationImage(
                image: AssetImage('assets/images/background.png'),
                fit: BoxFit.cover
            )
        ),
        child: SingleChildScrollView(
          child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 15.0),
                child: Text(
                    "lesResultat".tr,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w400,
                        fontFamily: 'openSans',
                      color: Color(0xff142618)
                    )
                ),
              ),


              Padding(
                padding: const EdgeInsets.symmetric(vertical: 0.0),
                child: isPhone
                    ? Column(
                        children: [
                          podiumFirst,
                          const SizedBox(height: 16,),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  podiumThird,
                                  const SizedBox(width: 16,),
                                  podiumSecond,
                                ],
                              ),
                            ),
                          ),
                        ],
                      )
                    : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    podiumThird,
                    SizedBox(width: 40,),
                    podiumFirst,
                    SizedBox(width: 40,),
                    podiumSecond,
                  ],
                ),
              ),
              SizedBox(height: isPhone ? 24 : 40,),
              isPhone
                  ? listDesGagnantPhone()
                  : Container(
                width: MediaQuery.of(context).size.width,
                height: 200,

                child: listDesGagnant(),
              ),




            ],
          ),
        ),
      ),
    );
  }

  Text _display(String text) {
    return Text(
      text,
      style: const TextStyle(color: Colors.blue, fontSize: 20),
    );
  }


  /// Classement en liste verticale, plus lisible sur téléphone.
  Widget listDesGagnantPhone() {
    final classementData = languageController.classementData.value;

    int itemCount = classementData != null && classementData.data != null && classementData.data!.isNotEmpty
        ? classementData.data!.length
        : 0;
    final shown = itemCount > 10 ? 7 : itemCount;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: Column(
        children: List.generate(shown, (position) {
          int adjustedPosition = itemCount > 10 ? itemCount - 7 + position : position;
          if (adjustedPosition < 0 || adjustedPosition >= itemCount) {
            return const SizedBox.shrink();
          }
          final item = classementData?.data![adjustedPosition];
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.85),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Container(
                  width: 27,
                  height: 27,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFFF49800),
                        Color(0xFFE9C923),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      '${item?.position ?? ''}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ClipOval(
                  child: UtilitiesClass.buildCachedNetworkImage(
                      item?.image ?? '', 40, 40),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "${item?.fullname ?? ''}",
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'openSans',
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if ((item?.pays ?? '').isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      item?.pays ?? '',
                      style: const TextStyle(fontSize: 12, color: Color(0xff137F17)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget listDesGagnant() {
    final classementData = languageController.classementData.value;

    int itemCount = classementData != null && classementData.data != null && classementData.data!.isNotEmpty
        ? classementData.data!.length
        : 0;

    return ListView.builder(
      scrollDirection: Axis.horizontal,
      itemCount: itemCount > 10 ? 7 : itemCount, // Display the last 7 elements if more than 10, else display all
      itemBuilder: (context, position) {
        int adjustedPosition = itemCount > 10 ? itemCount - 7 + position : position;

        // Make sure adjustedPosition is within valid bounds
        if (adjustedPosition >= 0 && adjustedPosition < itemCount) {
          final item = classementData?.data![adjustedPosition];

          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                children: [
                  Positioned(
                    left: 20,
                    top: 5,
                    child: Container(
                      width: 27,
                      height: 27,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: LinearGradient(
                          colors: [
                            Color(0xFFF49800),
                            Color(0xFFE9C923),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          stops: [0.0, 1.0],
                          tileMode: TileMode.clamp,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          '${item?.position ?? ''}',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 5.0, horizontal: 5),
                    child: Column(
                      children: [
                        SizedBox(
                          width: 40,
                          child: CircleAvatar(
                            radius: 40, // Adjust the radius according to your needs
                            // Transparent background to make the image visible
                            child: ClipOval(
                              child: UtilitiesClass.buildCachedNetworkImage(
                                  item?.image ?? '', 40, 40),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5.0),
                          child: SizedBox(
                            width: 90,
                            child: Text(
                              "${item?.fullname ?? ''}",
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'openSans',
                              ),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Container(
                width: 4,
                height: 4,
                decoration: BoxDecoration(
                  color: Color(0xff137F17),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ],
          );
        } else {
          return SizedBox.shrink(); // Return an empty widget if the position is out of bounds
        }
      },
    );
  }



}