/*
GestureDetector(
              onTap: (){

              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 25),
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.8, // Augmentez la largeur selon vos besoins
                  height: 80,
                  decoration: const BoxDecoration(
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
                        child: SizedBox(
                          width: 108,
                          child: CircleAvatar(
                            radius: 50, // Ajustez le rayon en fonction de vos besoins
                            backgroundColor: Colors.transparent, // Fond transparent pour que l'image soit visible
                            child: ClipOval(
                              child: UtilitiesClass.buildCachedNetworkImage(candidat.image ?? '', 100, 100),
                            ),
                          ),
                        ),
                      ),

                      Flexible(
                        child: SizedBox(
                          width: 330,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      ' ${candidat.firstname}  ${candidat.lastname} - '  ?? '',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 18,
                                        fontFamily: 'openSans',
                                        color: kAppBarColor,
                                      ),
                                      textAlign: TextAlign.justify,
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      '${candidat.pays}'  ?? '',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w400,
                                        fontSize: 15,
                                        fontFamily: 'openSans',
                                        color: kAppBarColor,
                                      ),
                                      textAlign: TextAlign.justify,
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 5,),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 5.0),
                                  child: Text(
                                    candidat.desc ?? '',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w400,
                                      fontSize: 13,
                                      fontFamily: 'openSans',
                                      color: kAppBarColor,
                                    ),
                                    textAlign: TextAlign.start,
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 2,
                                  ),
                                ),
                              ),

                            ],
                          ),
                        ),
                      ),
                       /*const SizedBox(width: 20),*/

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 15.0,),
                        child: Container(
                          width: 60,
                          height: 30,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Center(
                            child: Text(
                              '$titre',
                              style: TextStyle(color: Colors.white, fontSize: 12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
*/