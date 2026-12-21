// ignore_for_file: unused_element, unused_import
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:readinglog/app.dart';
import 'package:readinglog/core/theme.dart';
import 'package:readinglog/data/store.dart';
import 'package:readinglog/ui/settings_page.dart';
import 'package:readinglog/ui/tools_page.dart';
import 'package:readinglog/ui/record_editor.dart';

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

/// The instant these goldens were drawn at. Every date in the fixture is an
/// offset from it, so the frame does not depend on the day the suite runs.
/// The home page reads clock.now(): the "this week" counter and the
/// today/upcoming split move at midnight, so an unpinned golden goes red the
/// next morning with no code change behind it.
final DateTime _pin = DateTime(2026, 12, 21, 12);

String _day(int offset) {
  final d = DateTime(
    _pin.year,
    _pin.month,
    _pin.day,
  ).add(Duration(days: offset));
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '${d.year}-$m-$day';
}

List<Map<String, dynamic>> _seed() => [
  {
    "id": "1",
    "title": "The Book Thief",
    "author": "Markus Zusak",
    "pages": 552,
    "readPages": 410,
    "genre": "fiction",
    "started": _day(-18),
    "target": _day(4),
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
    "started": _day(-46),
    "target": _day(-19),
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
    "started": _day(-10),
    "target": _day(21),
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
    "started": _day(-5),
    "target": _day(16),
    "finished": false,
    "notes": "Set text for term 2"
  }
];

Future<AppController> _boot({bool arabic = false}) async {
  SharedPreferences.setMockInitialValues({
    'records': jsonEncode(_seed()),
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
  setUpAll(() async {
    await _loadFonts();
  });

  testWidgets('the signature surface in Arabic', (tester) async {
    await withClock(Clock.fixed(_pin), () async {
      debugDisableShadows = false;
      final controller = await _boot(arabic: true);
      _size(tester);
      await _shell(tester, controller);
      await tester.pump(const Duration(milliseconds: 200));
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/signature_ar.png'),
      );
      debugDisableShadows = true;
    });
  });
}
