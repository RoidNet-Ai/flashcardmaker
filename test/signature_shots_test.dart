import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flashcardmaker/app.dart';
import 'package:flashcardmaker/data/store.dart';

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

void main() {
  testWidgets('home screen with the signature surface', (tester) async {
    debugDisableShadows = false;
    await _loadFonts();
    SharedPreferences.setMockInitialValues({'records': jsonEncode(_seed)});
    final controller = await AppController.load();
    tester.view.physicalSize = const Size(1170, 4800);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(RoidApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/signature.png'));
    debugDisableShadows = true;
  });
}
