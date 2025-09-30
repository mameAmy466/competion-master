import 'dart:developer';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import '../utilis/export_utilis.dart';
class ListCandidatPage extends StatelessWidget {
  final String imageUrl;
  final String? title;
  final String? desc;
  final String? iconPlayerImage;
  bool status=false;
  final Color? colors;
  final VoidCallback? onTap;

  ListCandidatPage({Key? key,required this.status,this.desc,this.title,this.onTap,required this.imageUrl,this.iconPlayerImage, this.colors}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    log("width ${MediaQuery.of(context).size.width}");
    log("height ${MediaQuery.of(context).size.height}");
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 8
        ),
        child: Container(
          width: MediaQuery.of(context).size.height,
          height: 90,
          decoration: BoxDecoration(
            color: colors,
            borderRadius: BorderRadius.circular(5),

          ),
          child: Row(

            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Stack(
                  children: [
                    SizedBox(
                      width: 90,
                      height: 80,
                      child: CircleAvatar(),
                    ),
                    Positioned(
                      left: 50,
                      bottom: 5,
                      child: Container(
                        width: 35,
                        height: 35,
                        decoration: BoxDecoration(
                            image: DecorationImage(
                                image: AssetImage('assets/images/equalize.png')
                            )
                        ),
                      ),
                    )
                  ],
                ),
              ),
              SizedBox(width: 10,),
              Flexible(
                child: SizedBox(
                  width: MediaQuery.of(context).size.width,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title??'',
                        style: TextStyle(
                          fontWeight: FontWeight.w400,
                          fontSize: 18,
                          fontFamily: 'openSans',
                          color: Colors.black,

                        ),
                        textAlign: TextAlign.justify,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                      SizedBox(height: 5),
                      Text(
                        desc??'',
                        style: TextStyle(
                          fontWeight: FontWeight.w400,
                          fontSize: 12,
                          fontFamily: 'openSans',
                          color: Colors.black,
                        ),
                        textAlign: TextAlign.start,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 2,
                      ),

                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5.0),
                child: Container(
                  width: 60,
                  height: 30,
                  decoration: BoxDecoration(
                      color: kEncoursColor,
                    borderRadius: BorderRadius.circular(5)
                  ),
                  child: Center(child: Text('En cours',style: TextStyle(color: Colors.white,fontSize: 12),),),
                ),
              )

            ],
          ),
        ),
      ),
    );
  }
}
