import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Aides pour adapter l'interface aux téléphones et aux tablettes.
///
/// Un appareil est considéré comme un téléphone quand son plus petit côté
/// fait moins de 600 dp (seuil standard d'Android / Material).
class Responsive {
  Responsive._();

  static const double tabletBreakpoint = 600;

  /// Vrai si l'écran courant est celui d'un téléphone.
  static bool isPhone(BuildContext context) =>
      MediaQuery.sizeOf(context).shortestSide < tabletBreakpoint;

  /// Vrai si l'écran courant est celui d'une tablette.
  static bool isTablet(BuildContext context) => !isPhone(context);

  /// Même test que [isPhone], mais utilisable sans `BuildContext`
  /// (dans `initState`, `dispose`, `main`…).
  static bool get deviceIsPhone {
    final views = PlatformDispatcher.instance.views;
    if (views.isEmpty) return false;
    final view = views.first;
    return view.physicalSize.shortestSide / view.devicePixelRatio <
        tabletBreakpoint;
  }

  /// Applique les orientations voulues sur tablette ; sur téléphone,
  /// l'application reste toujours en portrait.
  static Future<void> setOrientations(List<DeviceOrientation> tablet) {
    return SystemChrome.setPreferredOrientations(
        deviceIsPhone ? const [DeviceOrientation.portraitUp] : tablet);
  }

  /// Retourne [phone] sur téléphone, sinon [tablet].
  static T value<T>(BuildContext context, {required T phone, required T tablet}) =>
      isPhone(context) ? phone : tablet;
}
