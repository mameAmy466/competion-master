import 'dart:io';

import 'package:competition_prix/services/pending_notes_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Faux serveur : `online` contrôle la présence du réseau.
class FakeServer {
  bool online = true;
  int status = 200;
  final received = <String>[];

  Future<http.Response> call(Uri url, Map<String, String> headers) async {
    if (!online) throw const SocketException('Network is unreachable');
    received.add(url.toString());
    return http.Response('{"status":true,"msg":"ok"}', status);
  }
}

String note(int i) =>
    'https://example.test/api/mobile/jury/deduction?unique_verify=1+$i&note=0.5';

Future<PendingNotesService> startService(FakeServer server) async {
  final service = PendingNotesService()..sender = server.call;
  Get.put(service, permanent: true);
  await service.ready;
  return service;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    Get.reset();
    SharedPreferences.setMockInitialValues({'token': 'abc'});
  });

  test('en ligne : la note part tout de suite', () async {
    final server = FakeServer();
    final service = await startService(server);

    final res = await service.post(note(1), kind: 'deduction');

    expect(res?.statusCode, 200);
    expect(server.received, [note(1)]);
    expect(service.pending, isEmpty);
  });

  test(
      'hors ligne : la note est gardée, même après redémarrage, '
      'puis envoyée au retour du réseau', () async {
    final server = FakeServer()..online = false;
    var service = await startService(server);

    expect(await service.post(note(1), kind: 'deduction'), isNull);
    expect(await service.post(note(2), kind: 'note'), isNull);
    expect(service.pending.length, 2);
    expect(server.received, isEmpty);

    // L'application est fermée puis rouverte, toujours sans réseau.
    Get.reset();
    service = await startService(server);
    expect(service.pending.length, 2);

    // Le réseau revient : les notes partent, dans l'ordre.
    server.online = true;
    await service.flush();
    expect(server.received, [note(1), note(2)]);
    expect(service.pending, isEmpty);

    // Plus rien n'est stocké sur l'appareil.
    Get.reset();
    service = await startService(server);
    expect(service.pending, isEmpty);
  });

  test('une nouvelle note attend que les anciennes soient parties', () async {
    final server = FakeServer()..online = false;
    final service = await startService(server);
    await service.post(note(1), kind: 'deduction');

    server.online = true;
    await service.post(note(2), kind: 'deduction');

    expect(server.received, [note(1), note(2)]);
    expect(service.pending, isEmpty);
  });

  test('erreur serveur 5xx : la note est gardée ; refus 4xx : abandonnée',
      () async {
    final server = FakeServer()..status = 503;
    final service = await startService(server);

    expect(await service.post(note(1), kind: 'deduction'), isNull);
    expect(service.pending.length, 1);

    server.status = 422;
    await service.flush();
    expect(service.pending, isEmpty);
  });
}
