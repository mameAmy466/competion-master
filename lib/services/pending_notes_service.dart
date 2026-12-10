import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// File d'attente des notes du jury (pénalités et votes).
///
/// Quand une note ne peut pas partir (pas de réseau, serveur injoignable ou
/// en erreur 5xx), elle est enregistrée sur l'appareil puis renvoyée
/// automatiquement, dans l'ordre, dès que la connexion revient — même si
/// l'application a été fermée entre-temps.
///
/// Chaque note porte un `unique_verify` : le serveur peut donc reconnaître
/// une note déjà reçue si un envoi est répété.
class PendingNotesService extends GetxService {
  static const _storageKey = 'pendingNotes';
  static const _timeout = Duration(seconds: 15);
  static const _retryEvery = Duration(seconds: 20);

  /// Notes en attente d'envoi : `{url, kind, createdAt}`.
  final pending = <Map<String, dynamic>>[].obs;

  /// Envoi réel d'une requête (remplaçable dans les tests).
  @visibleForTesting
  Future<http.Response> Function(Uri url, Map<String, String> headers) sender =
      (url, headers) => http.post(url, headers: headers);

  /// Terminé quand les notes enregistrées ont été rechargées.
  late final Future<void> ready;

  bool _flushing = false;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  Timer? _retryTimer;

  /// Le service, créé au premier usage s'il n'existe pas encore.
  static PendingNotesService get to => Get.isRegistered<PendingNotesService>()
      ? Get.find<PendingNotesService>()
      : Get.put(PendingNotesService(), permanent: true);

  @override
  void onInit() {
    super.onInit();
    ready = _load().then((_) => flush());
    try {
      _connectivitySub = Connectivity().onConnectivityChanged.listen((results) {
        if (results.any((r) => r != ConnectivityResult.none)) flush();
      }, onError: (Object e) => log('PendingNotes: connectivité ($e)'));
    } catch (e) {
      log('PendingNotes: connectivité indisponible ($e)');
    }
    // Le réseau peut être annoncé sans Internet réel : on réessaie aussi
    // régulièrement tant qu'il reste des notes.
    _retryTimer = Timer.periodic(_retryEvery, (_) {
      if (pending.isNotEmpty) flush();
    });
  }

  @override
  void onClose() {
    _connectivitySub?.cancel();
    _retryTimer?.cancel();
    super.onClose();
  }

  /// Envoie la note (requête POST sur [url]).
  ///
  /// Retourne la réponse du serveur, ou `null` si la note n'a pas pu partir :
  /// elle est alors mise en file d'attente et sera renvoyée plus tard.
  Future<http.Response?> post(String url, {required String kind}) async {
    // Des notes plus anciennes attendent : on garde l'ordre d'envoi.
    if (pending.isNotEmpty) {
      await flush();
      if (pending.isNotEmpty) {
        await _enqueue(url, kind);
        return null;
      }
    }
    try {
      final response = await _send(url);
      if (response.statusCode >= 500) {
        await _enqueue(url, kind);
        return null;
      }
      return response;
    } catch (e) {
      log('PendingNotes: envoi impossible, note mise en attente ($e)');
      await _enqueue(url, kind);
      return null;
    }
  }

  /// Renvoie les notes en attente, dans l'ordre. S'arrête à la première
  /// note qui ne passe toujours pas (réseau encore coupé).
  Future<void> flush() async {
    if (_flushing || pending.isEmpty) return;
    _flushing = true;
    var sent = 0;
    try {
      while (pending.isNotEmpty) {
        final item = pending.first;
        http.Response response;
        try {
          response = await _send(item['url'] as String);
        } catch (_) {
          break; // toujours pas de réseau
        }
        if (response.statusCode >= 500) break; // serveur indisponible
        // 2xx : reçue. 4xx : refusée par le serveur, la renvoyer n'y
        // changerait rien. Dans les deux cas on la retire de la file.
        if (response.statusCode >= 400) {
          log('PendingNotes: note refusée (${response.statusCode}) '
              '${response.body}');
        } else {
          sent++;
        }
        pending.removeAt(0);
        await _save();
      }
    } finally {
      _flushing = false;
    }
    if (sent > 0) {
      _toast('notesEnvoyees'.trParams({'n': '$sent'}), const Color(0xFF138017));
    }
  }

  Future<http.Response> _send(String url) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    return sender(Uri.parse(url), {
      'accept': 'application/json',
      'Authorization': 'Bearer $token',
    }).timeout(_timeout);
  }

  Future<void> _enqueue(String url, String kind) async {
    if (!pending.any((p) => p['url'] == url)) {
      pending.add({
        'url': url,
        'kind': kind,
        'createdAt': DateTime.now().toIso8601String(),
      });
      await _save();
    }
    _toast('noteHorsLigne'.tr, const Color(0xFFF68721));
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null) return;
    try {
      final list = (jsonDecode(raw) as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      pending.assignAll(list);
    } catch (e) {
      log('PendingNotes: lecture impossible ($e)');
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(pending.toList()));
  }

  void _toast(String msg, Color color) {
    try {
      Fluttertoast.showToast(
        msg: msg,
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: color,
        textColor: Colors.white,
        fontSize: 18,
      ).catchError((_) => null);
    } catch (_) {}
  }
}

/// Petit bandeau affiché en haut de l'écran tant que des notes attendent
/// d'être envoyées. Il laisse passer les appuis.
class PendingNotesBanner extends StatelessWidget {
  const PendingNotesBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final service = PendingNotesService.to;
    return Obx(() {
      final n = service.pending.length;
      if (n == 0) return const SizedBox.shrink();
      return IgnorePointer(
        child: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Material(
                color: const Color(0xFFF68721),
                borderRadius: BorderRadius.circular(20),
                elevation: 4,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.cloud_off,
                          size: 16, color: Colors.white),
                      const SizedBox(width: 6),
                      Text(
                        'notesEnAttente'.trParams({'n': '$n'}),
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}
