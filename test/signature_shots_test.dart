import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:readinglog/app.dart';
import 'package:readinglog/data/store.dart';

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
    "title": "The Book Thief",
    "author": "Markus Zusak",
    "pages": 552,
    "readPages": 410,
    "genre": "fiction",
    "started": "2026-12-02",
    "target": "2026-12-24",
    "finished": false,
    "notes": "Slow middle section"
  },
  {
    "id": "2",
    "title": "Sapiens",
    "author": "Yuval Noah Harari",
    "pages": 498,
    "readPages": 498,
    "genre": "nonfiction",
    "started": "2026-11-04",
    "target": "2026-12-01",
    "finished": true,
    "notes": ""
  },
  {
    "id": "3",
    "title": "Selected Poems",
    "author": "Mahmoud Darwish",
    "pages": 220,
    "readPages": 80,
    "genre": "poetry",
    "started": "2026-12-10",
    "target": "2027-01-10",
    "finished": false,
    "notes": ""
  },
  {
    "id": "4",
    "title": "Things Fall Apart",
    "author": "Chinua Achebe",
    "pages": 209,
    "readPages": 35,
    "genre": "school",
    "started": "2026-12-15",
    "target": "2027-01-05",
    "finished": false,
    "notes": "Set text for term 2"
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
