import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:snacky/snacky.dart';
import 'package:snacky_example/src/app.dart';
import 'package:snacky_example/src/shell/app_section.dart';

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
}
