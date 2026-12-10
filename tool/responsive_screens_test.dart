// Outil de vérification visuelle (pas un test automatique) : rend chaque écran
// avec des données factices sur téléphone et tablette, enregistre une capture
// PNG et liste les erreurs de mise en page (débordements…).
//
//   flutter test tool/responsive_screens_test.dart
//
// Options (variables d'environnement) :
//   SCREENS=home,live        écrans à rendre (par défaut : tous)
//   DEVICES=phone_portrait   tailles à rendre (par défaut : toutes)
//   LANG_CODE=ar             langue (par défaut : fr)
//   LIVE_STATE=question      écran live avec une question en cours
//   TAP_PENALTY=1            ouvre la fenêtre de pénalité (écran live)
//   LONG_TEXT=1              textes de pénalité très longs
//
// Les captures et le rapport (report_*.txt) sont écrits dans
// build/responsive_screens/. Les tests peuvent être marqués en échec à cause
// des appels réseau sans serveur : seul le rapport compte.
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:competition_prix/controller/export_controller.dart';
import 'package:competition_prix/model/export_models.dart';
import 'package:competition_prix/model/candidat_en_cours.dart';
import 'package:competition_prix/model/classement_candiidat_model.dart';
import 'package:competition_prix/pages/export_pages.dart';
import 'package:competition_prix/pages/commencer_commpetion_candidat.dart';
import 'package:competition_prix/pages/choix_question_candidat_page.dart';
import 'package:competition_prix/pages/live_concour_page.dart';
import 'package:competition_prix/pages/translation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Device {
  final String name;
  final Size size;
  final double ratio;
  const Device(this.name, this.size, this.ratio);
}

const devices = [
  Device('phone_portrait', Size(390, 844), 3),
  Device('phone_small', Size(360, 640), 2),
  Device('tablet_landscape', Size(1280, 800), 1.5),
  Device('tablet_portrait', Size(800, 1280), 1.5),
];

final screens = <String, Widget Function()>{
  'login': () => const LoginPage(),
  'home': () => const HomePage(),
  'drawer': () => Scaffold(body: Row(children: const [DrawerPage()])),
  'details': () => DetailsCompetitionPage(),
  'live': () => LiveConcourPage(),
  'commencer': () => CommencerCompetitionCandidat(),
  'choix_question': () => ChoixquestionCandidatPage(),
  'congratulation': () => CongratulationPage(),
};

Future<void> loadFonts() async {
  Future<void> load(String family, List<String> paths) async {
    final loader = FontLoader(family);
    var count = 0;
    for (final p in paths) {
      final f = File(p);
      if (!f.existsSync()) continue;
      final bytes = f.readAsBytesSync();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
      count++;
    }
    if (count > 0) await loader.load();
  }

  final flutterRoot = Platform.environment['FLUTTER_ROOT']!;
  final mat = '$flutterRoot/bin/cache/artifacts/material_fonts';
  // DejaVu couvre le latin et l'arabe : on l'utilise comme police par défaut.
  await load('Roboto', [
    '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', // Linux
    '/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',
    '/System/Library/Fonts/Supplemental/Arial Unicode.ttf', // macOS
    'fonts/OpenSans-Regular.ttf', // repli (sans arabe)
  ]);
  await load('MaterialIcons', ['$mat/MaterialIcons-Regular.otf']);
  await load('manrope', [
    'fonts/Manrope-Regular.ttf',
    'fonts/Manrope-Bold.ttf',
  ]);
  await load('openSans', [
    'fonts/OpenSans-Regular.ttf',
    'fonts/OpenSans-Bold.ttf',
  ]);
}

const longName = 'Abdourahmane Mouhamadou Moustapha';

void seedData() {
  final lc = Get.find<LanguageController>();
  final cc = Get.find<CompetitionController>();
  lc.languageModel = [
    CodeLanguageModel(code: 'ar', name: 'العربية'),
    CodeLanguageModel(code: 'fr', name: 'Français'),
    CodeLanguageModel(code: 'en', name: 'English'),
  ];
  lc.selectedLanguage = 'fr';
  final comp = ResultCompetitionModel.fromJson({
    'id': 1,
    'name': 'Prix International du Coran 2026',
    'lieu': 'Dakar',
    'date': '2026-12-01',
    'desc':
        'Grand concours international de récitation du Coran réunissant des candidats de plusieurs pays.',
  });
  lc.competitionList.assignAll([comp]);
  cc.competitionList.assignAll([comp]);
  cc.selectedCompetitionName.value = comp.name!;
  lc.selectedCompetitionName.value = comp.name!;
  lc.selectedCompetitionDescription.value = comp.desc!;
  final etats = ['ouvert', 'fermé', 'avenir', 'ouvert'];
  lc.concoursList.assignAll(List.generate(
      4,
      (i) => ResultConcourModel.fromJson({
            'id': i + 1,
            'name': [
              'Mémorisation intégrale avec tajwid',
              'Hizb 30',
              'Récitation - Catégorie junior',
              'Demi Coran'
            ][i],
            'type': 'coran',
            'start_at': '2026-12-0${i + 1}',
            'end_at': '2026-12-1${i + 1}',
            'etat': etats[i],
            'coran': '',
            'criteres': [
              {
                'id': 1,
                'concours_id': 1,
                'name': 'Tajwid',
                'indicateur': 'x',
                'bareme': 10
              },
              {
                'id': 2,
                'concours_id': 1,
                'name': 'Mémorisation',
                'indicateur': 'x',
                'bareme': 10
              },
              {
                'id': 3,
                'concours_id': 1,
                'name': 'Voix',
                'indicateur': 'x',
                'bareme': 10
              },
            ],
          })));
  final questions =
      List.generate(5, (i) => {'id': i + 1, 'numero_page': 10 + i * 7});
  lc.candidatList.assignAll(List.generate(
      6,
      (i) => ResultListCandidatModel.fromJson({
            'id': i + 1,
            'image': '',
            'numero': '${i + 1}',
            'firstname': i == 0 ? longName : 'Candidat ${i + 1}',
            'lastname': 'Diop',
            'sexe': 'M',
            'date_naiss': '2008-05-12',
            'pays': i == 0 ? 'République Centrafricaine' : 'Sénégal',
            'riwaya': 'Hafs',
            'numero_participation': '${i + 1}',
            'status_participation': ['upcoming', 'next', 'progress'][i % 3],
            'lot_id': 1,
            'desc':
                'Candidat originaire de Touba, élève de l\'école coranique.',
            'list_questions': questions,
          })));
  lc.questionsList.assignAll(lc.candidatList[0].listQuestions!);
  final enCours = ResultListCandidatEnCoursModel.fromJson({
    'id': 1,
    'image': '',
    'numero': '1',
    'firstname': longName,
    'lastname': 'Diop',
    'date_naiss': '2008-05-12',
    'pays': 'Sénégal',
    'riwaya': 'Hafs',
    'numero_participation': '12',
    'status_participation': 'progress',
    'lot_id': 1,
    'desc': 'Candidat originaire de Touba.',
    'last_candidat': false,
    'lot_questions_finished': false,
    'lot_status': true,
    'list_questions': questions,
  });
  lc.candidatListEncours.assignAll([enCours]);
  lc.questionsListEncours.assignAll(enCours.listQuestion!);
  lc.idCandidatEncours.value = 1;
  lc.nomCandidatEncours.value = longName;
  lc.prenomCandidatEncours.value = 'Diop';
  lc.numeroCandidatEncours.value = '12';
  lc.paysCandidatEncours.value = 'Sénégal';
  lc.riwayaCandidatEncours.value = 'Hafs';
  lc.ageCandidatEncours.value = '2008-05-12';
  lc.desCandidatEncours.value = 'Candidat originaire de Touba.';
  lc.statusPartiEncours.value = 'progress';
  lc.numeroQuestionEncours.value = 2;
  lc.selectedStatus.value = 'ouvert';
  // LIVE_STATE=question : une question est en cours (les pénalités sont actives).
  if (Platform.environment['LIVE_STATE'] == 'question') {
    lc.questionStatus.value = true;
    lc.lotStatus.value = false;
  }
  lc.idCouncour.value = 1;
  lc.lotList.assignAll(List.generate(10,
      (i) => ResultLotsModel.fromJson({'id': i + 1, 'status': i % 3 == 0})));
  lc.critereList.assignAll(List.generate(
      3,
      (i) => ResultCritereModel.fromJson({
            'id': i + 1,
            'concours_id': 1,
            'name': ['Tajwid', 'Mémorisation', 'Voix'][i],
            'indicateur': 'x',
            'bareme': 10,
          })));
  lc.classementData.value = ClassementCandidatModel.fromJson({
    'status': true,
    'data': List.generate(
        5,
        (i) => {
              'candidat_id': i + 1,
              'moyenne': '${19 - i}.5',
              'desc': 'Sénégal',
              'fullname': i == 0 ? '$longName Diop' : 'Candidat ${i + 1} Diop',
              'firstname': 'Candidat',
              'lastname': 'Diop',
              'image': '',
              'pays': 'Sénégal',
              'position': i + 1,
              'color': '#138017',
            }),
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final only = Platform.environment['SCREENS']?.split(',');
  final onlyDevices = Platform.environment['DEVICES']?.split(',');
  final lang = Platform.environment['LANG_CODE'] ?? 'fr';
  final outDir = Directory('build/responsive_screens')
    ..createSync(recursive: true);
  final report = <String>[];

  setUpAll(() async {
    await loadFonts();
  });

  tearDownAll(() {
    File('${outDir.path}/report_${Platform.environment['SCREENS'] ?? 'all'}.txt')
        .writeAsStringSync(report.join('\n'));
  });

  for (final entry in screens.entries) {
    if (only != null && !only.contains(entry.key)) continue;
    for (final device in devices) {
      if (onlyDevices != null && !onlyDevices.contains(device.name)) continue;
      final id = '${entry.key}__${device.name}';
      testWidgets(id, (tester) async {
        // Sans serveur, les appels réseau de l'app échouent en arrière-plan :
        // on intercepte ces erreurs pour qu'elles ne fassent pas échouer
        // le rendu (elles n'ont rien à voir avec la mise en page).
        await runZonedGuarded(
            () => _render(tester, entry, device, id, lang, outDir, report),
            (error, stack) {});
      });
    }
  }
}

Future<void> _render(
    WidgetTester tester,
    MapEntry<String, Widget Function()> entry,
    Device device,
    String id,
    String lang,
    Directory outDir,
    List<String> report) async {
  final errors = <String>[];
  final oldHandler = FlutterError.onError;
  FlutterError.onError = (details) {
    final s = details.exceptionAsString().split('\n').first;
    // Erreurs réseau attendues (pas de serveur en test) : ignorées.
    if (s.contains('HTTP request failed') ||
        s.contains('DioException') ||
        s.contains('elapsedInSeconds') ||
        s.contains('MissingPluginException')) return;
    if (!errors.contains(s)) errors.add(s);
  };
  // Les plugins natifs (wakelock, pdf…) n'existent pas en test.
  for (final ch in [
    'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.toggle',
    'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.isEnabled',
  ]) {
    tester.binding.defaultBinaryMessenger.setMockMessageHandler(
        ch, (_) async => const StandardMessageCodec().encodeMessage([false]));
  }
  SharedPreferences.setMockInitialValues({
    'token': 'fake',
    'selectedLanguage': lang,
    'selectedLanguageCode': lang,
    'type': 'jury',
    'isPresidentJury': '1',
    'idJury': '1',
    'firstname': 'Mamadou',
    'lastname': 'Ndiaye',
    'username': 'jury1',
    'image': '',
    'numero': '12',
    'numeroActuel': '12',
  });
  tester.view.physicalSize = device.size * device.ratio;
  tester.view.devicePixelRatio = device.ratio;
  Get.reset();
  Get.testMode = true;
  Get.put(AuthController());
  Get.put(LanguageController());
  Get.put(CompetitionController());
  seedData();

  final key = GlobalKey();
  await tester.pumpWidget(RepaintBoundary(
    key: key,
    child: GetMaterialApp(
      debugShowCheckedModeBanner: false,
      translations: _TestTranslations(lang),
      locale: Locale(lang),
      home: entry.value(),
    ),
  ));
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
  // Laisse le temps aux images (assets) d'être décodées.
  await tester
      .runAsync(() => Future.delayed(const Duration(milliseconds: 800)));
  seedData();
  Get.find<LanguageController>().update();
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));

  // TAP_PENALTY=1 : ouvre la fenêtre de confirmation d'une pénalité (écran live).
  if (Platform.environment['TAP_PENALTY'] == '1') {
    final f = find.text('-0,5 point');
    if (f.evaluate().isNotEmpty) {
      await tester.tap(f.first, warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  final boundary =
      key.currentContext!.findRenderObject() as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('${outDir.path}/$id.png')
        .writeAsBytesSync(bytes!.buffer.asUint8List());
  });
  FlutterError.onError = oldHandler;
  final exc = tester.takeException();
  if (exc != null) errors.add('EXC: ${exc.toString().split('\n').first}');
  report.add('$id: ${errors.isEmpty ? 'OK' : ''}');
  for (final e in errors) {
    report.add('    $e');
  }
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 30));
  tester.view.reset();
}

/// Traductions de l'app ; avec LONG_TEXT=1, les textes de pénalité sont
/// remplacés par des textes très longs pour tester les fenêtres (popups).
class _TestTranslations extends MyAppTranslations {
  _TestTranslations(this.lang);
  final String lang;

  @override
  Map<String, Map<String, String>> get keys {
    final base = super.keys;
    if (Platform.environment['LONG_TEXT'] != '1') return base;
    final long = List.filled(12,
            'Si un candidat bute sur les règles de Tajwîd, il perd des points.')
        .join(' ');
    return {
      ...base,
      lang: {
        ...?base[lang],
        for (final k in [
          'message1',
          'message2',
          'message3',
          'message4',
          'message5'
        ])
          k: long,
        'taj': 'Règles de tajwid et de prononciation des lettres',
      },
    };
  }
}
