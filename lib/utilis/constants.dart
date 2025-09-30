import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

const baseUrl = 'https://daara.acan.group/api';

class UtilitiesClass{
  static buildCachedNetworkImage(String imageUrl,double width,double height) {
    return CachedNetworkImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      fit: BoxFit.cover,
      placeholder: (context, url) => Image.asset('assets/images/vignette.png',width: width,height:height,fit: BoxFit.cover,), // Affichage en attendant le chargement

      errorWidget: (context, url, error) => Image.asset('assets/images/vignette.png',width: width,height:height,fit: BoxFit.cover,), // Affichage en cas d'erreur de chargement
      cacheManager: DefaultCacheManager(), // Gestionnaire de cache
    );
  }
  static  String calculerAgeFromString(String dateDeNaissanceString) {
    // Convertir la chaîne en objet DateTime
    DateTime dateDeNaissance = DateTime.parse(dateDeNaissanceString);

    // Obtenir la date actuelle
    DateTime maintenant = DateTime.now();

    // Calculer la différence en années
    int differenceEnAnnees = maintenant.year - dateDeNaissance.year;

    // Vérifier si l'anniversaire n'est pas encore arrivé cette année
    if (maintenant.month < dateDeNaissance.month ||
        (maintenant.month == dateDeNaissance.month && maintenant.day < dateDeNaissance.day)) {
      differenceEnAnnees--;
    }

    // Retourner l'âge sous forme de chaîne
    return differenceEnAnnees.toString();
  }
}

///ih5a9lmo09iQb41uvKd9uSaRDusUhPsMihGlwWBn