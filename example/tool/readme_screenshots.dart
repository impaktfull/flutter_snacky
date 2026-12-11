@TestOn('vm')
library;

import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:impaktfull_ui/impaktfull_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:snacky_example/src/app.dart';
import 'package:snacky_example/src/screen/styles_screen.dart';
import 'package:snacky_example/src/showcase_settings.dart';
import 'package:snacky_example/src/style/snacky_style.dart';
import 'package:snacky_example/src/widget/showcase_page.dart';

/// Renders the scenes of the README images to `<SHOT_DIR>/<name>.png`.
///
/// A tool, not a test: `tool/build_readme_images.sh` runs it with
/// `flutter test tool/readme_screenshots.dart --dart-define=SHOT_DIR=<dir>`
/// and composes the scenes into `docs/assets/readme/`. Each scene says where
/// its image is used in README.md.
void main() {
  const dir = String.fromEnvironment('SHOT_DIR');
  const desktop = Size(1440, 900);
  const phone = Size(390, 844);
  setUpAll(_loadAppFonts);

  /// Opens the showcase on [route], runs [act] and saves the screen.
  void scene(
    String name, {
    required String route,
    Size size = desktop,
    bool dark = false,
    SnackyStyle style = SnackyStyle.simple,
    Future<void> Function(WidgetTester tester)? act,
  }) {
    testWidgets(name, (tester) async {
      if (dir.isEmpty) fail('Pass --dart-define=SHOT_DIR=<dir>');
      ShowcaseSettings.instance
        ..style = style
        ..themeMode = dark
            ? ImpaktfullUiThemeMode.dark
            : ImpaktfullUiThemeMode.light;
      await _pump(tester, size, SnackyShowcaseApp(initialRoute: route));
      await act?.call(tester);
      await _save(tester, size, '$dir/$name.png');
      await _dispose(tester);
    });
  }

  // README: the hero image, on the left.
  scene(
    'hero_desktop',
    route: '/',
    act: (tester) => _tapAndWait(tester, 'Show snacky'),
  );
  // README: the hero image, on the right.
  scene(
    'hero_phone',
    route: '/',
    size: phone,
    dark: true,
    style: SnackyStyle.custom,
    act: (tester) => _tapAndWait(tester, 'Show snacky'),
  );

  // README: "Made for real apps", one light and one dark half per tile.
  for (final dark in [false, true]) {
    final suffix = dark ? '_dark' : '';
    scene(
      'playground$suffix',
      route: '/',
      dark: dark,
      style: SnackyStyle.gradient,
      act: (tester) => _tapAndWait(tester, 'Show snacky'),
    );
    scene(
      'demos$suffix',
      route: '/demos',
      dark: dark,
      act: (tester) async {
        await tester.tap(find.text('Upload 12 photos'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 1800));
      },
    );
    scene(
      'queue$suffix',
      route: '/queue',
      dark: dark,
      style: SnackyStyle.custom,
      act: (tester) async {
        await tester.tap(find.text('Queue 3 snackies'));
        // The first one, then the second one slides in.
        for (var i = 0; i < 30; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      },
    );
    scene(
      'responsive$suffix',
      route: '/responsive',
      dark: dark,
      style: SnackyStyle.gradient,
      act: (tester) => _tapAndWait(tester, 'bottomEnd'),
    );
  }

  // README: "Seven styles built in, yours in one class".
  for (final dark in [false, true]) {
    testWidgets('styles${dark ? ' dark' : ''}', (tester) async {
      if (dir.isEmpty) fail('Pass --dart-define=SHOT_DIR=<dir>');
      const size = Size(1680, 2000);
      await _pump(
        tester,
        size,
        Theme(
          data: SnackyShowcaseApp.materialTheme,
          child: ImpaktfullUiApp(
            title: 'Snacky',
            impaktfullUiTheme: SnackyShowcaseApp.lightTheme,
            impaktfullUiDarkTheme: SnackyShowcaseApp.darkTheme,
            themeMode: dark
                ? ImpaktfullUiThemeMode.dark
                : ImpaktfullUiThemeMode.light,
            showDebugFlag: false,
            home: ImpaktfullUiScreen(
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: ShowcaseGrid(
                  minChildWidth: 480,
                  spacing: 32,
                  children: [
                    for (final style in SnackyStyle.values) ...[
                      StyleCard(style: style, showCode: false),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await _save(tester, size, '$dir/styles${dark ? '_dark' : ''}.png');
      await _dispose(tester);
    });
  }
}

/// Opens [app] at [size], with real shadows: flutter_test draws them as solid
/// shapes. [_dispose] turns that back off before the test ends.
Future<void> _pump(WidgetTester tester, Size size, Widget app) async {
  debugDisableShadows = false;
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(app);
  // Images are decoded outside of the fake async zone of the test.
  await tester.runAsync(() async {
    for (final element in find.byType(Image).evaluate()) {
      await precacheImage((element.widget as Image).image, element);
    }
  });
  await tester.pumpAndSettle();
}

/// Taps [text] and waits until the snacky slid in.
Future<void> _tapAndWait(WidgetTester tester, String text) async {
  await tester.tap(find.text(text).first);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
}

Future<void> _save(WidgetTester tester, Size size, String path) async {
  await tester.runAsync(() async {
    final view = tester.binding.renderViews.first;
    final layer = view.debugLayer! as OffsetLayer;
    final image = await layer.toImage(Offset.zero & size);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File(path)
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

/// Removes the app and lets the timers of its snackies end.
Future<void> _dispose(WidgetTester tester) async {
  SnackyController.instance.cancelAll();
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 30));
  debugDisableShadows = true;
}

/// Loads every font of the app (Geist, Geist Mono and the icon fonts) instead
/// of the test font.
Future<void> _loadAppFonts() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  for (final family in manifest.cast<Map<String, dynamic>>()) {
    final loader = FontLoader(family['family'] as String);
    for (final font in (family['fonts'] as List).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}
