// ignore_for_file: unused_element, unused_import
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flashcardmaker/app.dart';
import 'package:flashcardmaker/core/theme.dart';
import 'package:flashcardmaker/data/store.dart';
import 'package:flashcardmaker/ui/settings_page.dart';
import 'package:flashcardmaker/ui/tools_page.dart';
import 'package:flashcardmaker/ui/record_editor.dart';
import 'package:flashcardmaker/core/clock.dart';

Future<void> _loadFonts() async {
  final en = FontLoader('Noto Sans')
    ..addFont(rootBundle.load('assets/fonts/noto/NotoSans-Regular.ttf'))
    ..addFont(rootBundle.load('assets/fonts/noto/NotoSans-Bold.ttf'));
  await en.load();
  final ar = FontLoader('Almarai')
    ..addFont(rootBundle.load('assets/fonts/almarai/Almarai-Regular.ttf'))
    ..addFont(rootBundle.load('assets/fonts/almarai/Almarai-Bold.ttf'));
  await ar.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
  await icons.load();
}

const _seed = [
  {
    "id": "1",
    "front": "What is the powerhouse of the cell?",
    "back": "The mitochondrion, which makes ATP by respiration.",
    "deck": "Biology 8B",
    "due": "2026-12-19",
    "known": true,
    "notes": ""
  },
  {
    "id": "2",
    "front": "State the quadratic formula",
    "back": "x = (-b \u00b1 \u221a(b\u00b2 - 4ac)) / 2a",
    "deck": "Maths 9A",
    "due": "2026-12-19",
    "known": false,
    "notes": "Write it out each time"
  },
  {
    "id": "3",
    "front": "What ended the Cold War arms race talks in 1987?",
    "back": "The INF Treaty, signed by Reagan and Gorbachev.",
    "deck": "History 10",
    "due": "2026-12-20",
    "known": false,
    "notes": ""
  },
  {
    "id": "4",
    "front": "Define osmosis",
    "back": "Movement of water across a membrane from low to high solute concentration.",
    "deck": "Biology 8B",
    "due": "2026-12-20",
    "known": false,
    "notes": ""
  },
  {
    "id": "5",
    "front": "Translate: the experiment failed",
    "back": "\u0641\u0634\u0644\u062a \u0627\u0644\u062a\u062c\u0631\u0628\u0629",
    "deck": "Arabic 7C",
    "due": "2026-12-21",
    "known": true,
    "notes": ""
  }
];

Future<AppController> _boot({bool arabic = false}) async {
  SharedPreferences.setMockInitialValues({
    'records': jsonEncode(_seed),
    if (arabic) 'language': 'ar',
  });
  return AppController.load();
}

void _size(WidgetTester tester) {
  tester.view.physicalSize = const Size(1170, 4800);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _shell(WidgetTester tester, AppController controller) async {
  await tester.pumpWidget(RoidApp(controller: controller));
  // Two pumps: the first frame starts any animated appearance (an error line,
  // a fade) and the second lands it. A single pump captures the frame where the
  // new thing is present in the tree but still transparent, which is how a
  // reserved-but-blank error line was mistaken for a defect.
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

/// A single page in the app's own theme and scope, so a capture does not depend
/// on tapping through an animated shell.
Future<void> _page(WidgetTester tester, AppController controller, Widget page) async {
  await tester.pumpWidget(
    AppScope(
      controller: controller,
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) => MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.build(
            controller.spec,
            Brightness.light,
            arabic: controller.arabic,
          ),
          locale: controller.arabic ? const Locale('ar') : const Locale('en'),
          supportedLocales: const [Locale('en'), Locale('ar')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: Scaffold(body: page),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  // The frame is drawn on the pinned day, not on the day the capture ran.
  setUp(() => debugPinNow(DateTime(2026, 12, 19, 9)));
  tearDown(() => debugPinNow(null));

  setUpAll(() async {
    await _loadFonts();
  });

  // The control. It is not the app: it is a fixed screen drawn through the same
  // capture path, holding the two things that went wrong in this harness before
  // (a title drawn by the harness above the app's own, and an error line caught
  // mid-fade). If the control image shows either, the harness is the suspect
  // and the app captures are not evidence.
  testWidgets('control screen', (tester) async {
    debugDisableShadows = false;
    final controller = await _boot();
    _size(tester);
    await _page(
      tester,
      controller,
      const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 4),
            child: Text('Control screen', style: TextStyle(fontSize: 28)),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: TextField(
              decoration: InputDecoration(
                labelText: 'Title',
                errorText: 'This field is required',
              ),
            ),
          ),
        ],
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/control.png'),
    );
    debugDisableShadows = true;
  });
}
