import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class GridListCompetitionPage extends StatelessWidget {
  GridListCompetitionPage({Key? key,this.onTap,this.name,this.desc,this.date,this.lieu}) : super(key: key);
  final VoidCallback? onTap;
  String? name='';
  String? lieu='';
  String? desc='';
  String? date='';
  @override
  Widget build(BuildContext context) {
    Orientation deviceOrientation = MediaQuery.of(context).orientation;
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 25.0, vertical: 20),
        child: Container(
          width: 489,
          height: 211,
          decoration: BoxDecoration(
            color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Color(0x194991FD),
                  blurRadius: 40,
                  offset: Offset(0, 12),
                  spreadRadius: 20,
                )
              ],
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        width: 366,
                        height: 100,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          // Aligner le texte à gauche
                          child: Text(
                            name??'',
                            style: TextStyle(
                                fontSize: 20,
                                fontFamily: 'openSans',
                                fontWeight: FontWeight.w600,
                              color: Color(0xFF0A2751),
                                height: 0
                            ),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(bottom: 50, right: 12),
                      child: SizedBox(
                        width: 40,
                        height: 20,
                        child: Image.asset('assets/images/flech.png'),
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 40.0),
                    child: Row(
                      children: [
                        Container(
                          width: 30,
                          height: 40,
                          child: Icon(Icons.calendar_month, color: Color(0xff0A2752)),
                          alignment: Alignment.center,
                        ),
                        Container(
                          width: 80,
                          height: 40,
                          child: Text('23/11/2023', style: TextStyle(color: Color(0xff0A2752))),
                          alignment: Alignment.center,
                        ),
                        Container(
                          width: 30,
                          height: 40,
                          child: Icon(Icons.access_time_rounded, color: Color(0xff0A2752)),
                          alignment: Alignment.center,
                        ),
                        Container(
                            width: 80,
                            height: 40,
                            alignment: Alignment.center,
                            child: Text('16:45min', style: TextStyle(color: Color(0xff0A2752)),

                            )
                        ),
                      ],
                    ),
                  ),
                  deviceOrientation==Orientation.portrait
                      ? SizedBox.shrink()
                      : SizedBox(
                    width: 100,
                  ),
                  Row(

                    children: [
                      Container(
                        width: 77,
                        height: 30,
                        color: Color(0xff138017),
                        child: Center(
                          child: Text(
                            "Ouvert",
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              )

            ],
          ),
        ),
      ),
    );
  }
}
