import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:snacky/snacky.dart';
import 'package:snacky_example/src/app.dart';
import 'package:snacky_example/src/shell/app_section.dart';
import 'package:snacky_example/src/screen/demos_screen.dart';
import 'package:snacky_example/src/widget/snacky_parts.dart';

Finder _text(String text) =>
    find.byWidgetPredicate((widget) => widget is Text && widget.data == text);

void main() {
  for (final size in const [Size(390, 844), Size(1440, 900)]) {
    group('${size.width.round()} x ${size.height.round()}', () {
      for (final section in AppSection.values) {
        testWidgets('${section.title} renders', (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            SnackyShowcaseApp(initialRoute: section.route),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });
      }

      testWidgets('the playground shows a snacky', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(const SnackyShowcaseApp(initialRoute: '/'));
        await tester.pumpAndSettle();
        // The preview.
        expect(_text('Changes saved'), findsOneWidget);

        await tester.tap(find.text('Show snacky'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(_text('Changes saved'), findsNWidgets(2));
        expect(SnackyController.instance.activeSnacky.value, isNotNull);

        // Let the snacky close.
        await tester.pump(const Duration(seconds: 10));
        await tester.pumpAndSettle();
        expect(_text('Changes saved'), findsOneWidget);
      });
    });
  }

  testWidgets('the upload snacky fills its progress bar', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SnackyShowcaseApp(initialRoute: '/demos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Upload 12 photos'));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    final track = tester.getSize(find.byType(SnackyProgressBar));
    final fill = tester.getSize(
      find.descendant(
        of: find.byType(FractionallySizedBox),
        matching: find.byType(ColoredBox),
      ),
    );
    expect(fill.height, 4);
    expect(fill.width, greaterThan(0));
    expect(fill.width, lessThan(track.width));
    // Let the upload finish and its snackies close.
    await tester.pump(const Duration(seconds: 5));
    SnackyController.instance.cancelAll();
    await tester.pump(const Duration(seconds: 30));
  });

  testWidgets('a widget snacky is as high as its content', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SnackyShowcaseApp(initialRoute: '/demos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Receive a message'));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(MessageSnacky)).height, lessThan(120));
    SnackyController.instance.cancelAll();
    await tester.pump(const Duration(seconds: 30));
  });
}
