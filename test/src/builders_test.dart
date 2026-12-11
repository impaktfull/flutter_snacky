// Flutter 3.47 deprecates the Material library in favour of the material_ui
// package. Snacky keeps it, so it needs no package and looks exactly the same.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:snacky/snacky.dart';

void main() {
  const builders = <String, SnackyBuilder>{
    'ShadcnSnackyBuilder': ShadcnSnackyBuilder(),
    'MaterialSnackyBuilder': MaterialSnackyBuilder(),
    'AccentBarSnackyBuilder': AccentBarSnackyBuilder(),
    'SoftSnackyBuilder': SoftSnackyBuilder(),
  };

  late SnackyController controller;

  setUp(() => controller = SnackyController());

  Future<void> pumpApp(
    WidgetTester tester,
    SnackyBuilder builder, {
    Brightness brightness = Brightness.light,
    ColorScheme? colorScheme,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      SnackyConfiguratorWidget(
        snackyController: controller,
        snackyBuilder: builder,
        app: MaterialApp(
          theme: ThemeData(
            brightness: brightness,
            colorScheme: colorScheme,
          ),
          home: const SizedBox(),
        ),
      ),
    );
  }

  Future<void> show(WidgetTester tester, Snacky snacky) async {
    controller.showMessage((context) => snacky);
    await tester.pumpAndSettle();
  }

  Future<void> closeAll(WidgetTester tester) async {
    controller.cancelAll();
    await tester.pumpAndSettle();
  }

  for (final MapEntry(key: name, value: builder) in builders.entries) {
    group(name, () {
      for (final brightness in Brightness.values) {
        testWidgets('shows every type with every part, ${brightness.name}',
            (tester) async {
          await pumpApp(tester, builder, brightness: brightness);
          for (final type in SnackyType.values) {
            await show(
              tester,
              Snacky(
                title: 'Title of ${type.name}',
                subtitle: 'A subtitle that is long enough to wrap onto a '
                    'second line on a phone.',
                type: type,
                canBeClosed: true,
                openUntillClosed: true,
                trailingWidgetBuilder: (context, snacky) => const Text('Undo'),
                bottomWidgetBuilder: (context, snacky) =>
                    const SizedBox(height: 4, child: Placeholder()),
              ),
            );
            expect(find.text('Title of ${type.name}'), findsOneWidget);
            expect(find.text('Undo'), findsOneWidget);
            expect(find.byIcon(Icons.close), findsOneWidget);
            expect(tester.takeException(), isNull);
            await closeAll(tester);
          }
        });
      }

      testWidgets('the close button closes the snacky', (tester) async {
        await pumpApp(tester, builder);
        await show(
          tester,
          const Snacky(
            title: 'Closable',
            canBeClosed: true,
            openUntillClosed: true,
          ),
        );
        await tester.tap(find.byIcon(Icons.close));
        await tester.pumpAndSettle();
        expect(find.text('Closable'), findsNothing);
      });

      testWidgets('a snacky with onTap shows a chevron and can be tapped',
          (tester) async {
        var tapped = false;
        await pumpApp(tester, builder);
        await show(
          tester,
          Snacky(
            title: 'Tappable',
            openUntillClosed: true,
            onTap: () => tapped = true,
          ),
        );
        expect(find.byIcon(Icons.keyboard_arrow_right), findsOneWidget);
        await tester.tap(find.text('Tappable'));
        expect(tapped, isTrue);
        await closeAll(tester);
      });

      testWidgets('iconBuilder and textStyleBuilder change the look',
          (tester) async {
        final custom = switch (builder) {
          ShadcnSnackyBuilder() => ShadcnSnackyBuilder(
              iconBuilder: (snacky) => Icons.star,
              textStyleBuilder: (snacky, type) => const TextStyle(fontSize: 21),
            ),
          MaterialSnackyBuilder() => MaterialSnackyBuilder(
              iconBuilder: (snacky) => Icons.star,
              textStyleBuilder: (snacky, type) => const TextStyle(fontSize: 21),
            ),
          AccentBarSnackyBuilder() => AccentBarSnackyBuilder(
              iconBuilder: (snacky) => Icons.star,
              textStyleBuilder: (snacky, type) => const TextStyle(fontSize: 21),
            ),
          _ => SoftSnackyBuilder(
              iconBuilder: (snacky) => Icons.star,
              textStyleBuilder: (snacky, type) => const TextStyle(fontSize: 21),
            ),
        };
        await pumpApp(tester, custom);
        await show(
          tester,
          const Snacky(title: 'Custom', openUntillClosed: true),
        );
        expect(find.byIcon(Icons.star), findsOneWidget);
        expect(tester.widget<Text>(find.text('Custom')).style?.fontSize, 21);
        await closeAll(tester);
      });
    });
  }

  testWidgets('MaterialSnackyBuilder uses the inverse surface of the theme',
      (tester) async {
    const scheme = ColorScheme.light(
      inverseSurface: Color(0xFF123456),
      onInverseSurface: Color(0xFFABCDEF),
    );
    await pumpApp(tester, const MaterialSnackyBuilder(), colorScheme: scheme);
    await show(tester, const Snacky(title: 'Themed', openUntillClosed: true));
    final decoration = tester
        .widgetList<Container>(
          find.ancestor(
            of: find.text('Themed'),
            matching: find.byType(Container),
          ),
        )
        .map((container) => container.decoration)
        .whereType<BoxDecoration>()
        .first;
    expect(decoration.color, const Color(0xFF123456));
    expect(
      tester.widget<Text>(find.text('Themed')).style?.color,
      const Color(0xFFABCDEF),
    );
    await closeAll(tester);
  });
}
