import 'dart:developer';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import '../utilis/export_utilis.dart';
class ListViewHorizontal extends StatelessWidget {
  final String imageUrl;
  final String? title;
  final String? desc;
  final String? iconPlayerImage;
  bool status=false;
  final Color? colors;
  final VoidCallback? onTap;

  ListViewHorizontal({Key? key,required this.status,this.desc,this.title,this.onTap,required this.imageUrl,this.iconPlayerImage, this.colors}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    log("width ${MediaQuery.of(context).size.width}");
    log("height ${MediaQuery.of(context).size.height}");
    Orientation deviceOrientation = MediaQuery.of(context).orientation;
    return GestureDetector(
      onTap: onTap,
      child: deviceOrientation==Orientation.landscape
          ? Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
        child: Container(
          width: MediaQuery.of(context).size.width * 0.8, // Augmentez la largeur selon vos besoins
          height: 90,
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Color(0x194991FD),
                blurRadius: 40,
                offset: Offset(0, 12),
                spreadRadius: 20,
              ),
            ],
          ),
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Stack(
                  children: [
                    SizedBox(
                      width: 90,
                      height: 100,
                      child: CircleAvatar(),
                    ),
                    Positioned(
                      left: 55,
                      bottom: 20,
                      child: Container(
                        width: 35,
                        height: 35,
                        decoration: BoxDecoration(
                          image: DecorationImage(
                            image: AssetImage('assets/images/equalize.png'),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 30),
              SizedBox(
                width: 230,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title ?? '',
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 15,
                        fontFamily: 'inter',
                        color: Colors.black,
                      ),
                      textAlign: TextAlign.justify,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                    SizedBox(height: 5),
                    Text(
                      desc ?? '',
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 13,
                        fontFamily: 'inter',
                        color: Colors.black,
                      ),
                      textAlign: TextAlign.start,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
              deviceOrientation == Orientation.landscape
                  ? SizedBox(width: 100)
                  : SizedBox(width: 0),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Container(
                  width: 60,
                  height: 40,
                  decoration: BoxDecoration(
                    color: kEncoursColor,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Center(
                    child: Text(
                      'En cours',
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      )
          : Padding(
        padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 15),
        child: Container(
          width: MediaQuery.of(context).size.width * 0.3, // Augmentez la largeur selon vos besoins
          height: 90,
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Color(0x194991FD),
                blurRadius: 40,
                offset: Offset(0, 12),
                spreadRadius: 20,
              ),
            ],
          ),
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Stack(
                  children: [
                    SizedBox(
                      width: 60,
                      height: 90,
                      child: CircleAvatar(),
                    ),
                    Positioned(
                      left: 20,
                      bottom: 20,
                      child: Container(
                        width: 35,
                        height: 35,
                        decoration: BoxDecoration(
                          image: DecorationImage(
                            image: AssetImage('assets/images/equalize.png'),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              //SizedBox(width: 30),
              SizedBox(
                width: 230,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title ?? '',
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 15,
                        fontFamily: 'inter',
                        color: Colors.black,
                      ),
                      textAlign: TextAlign.justify,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                    SizedBox(height: 5),
                    Text(
                      desc ?? '',
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 13,
                        fontFamily: 'inter',
                        color: Colors.black,
                      ),
                      textAlign: TextAlign.start,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
              deviceOrientation == Orientation.landscape
                  ? SizedBox(width: 100)
                  : SizedBox(width: 0),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Container(
                  width: 60,
                  height: 40,
                  decoration: BoxDecoration(
                    color: kEncoursColor,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Center(
                    child: Text(
                      'En cours',
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
