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

  group('spacing follows the design', () {
    Rect cardOf(WidgetTester tester, String title) => tester.getRect(
          find
              .ancestor(of: find.text(title), matching: find.byType(Container))
              .evaluate()
              .where(
                (element) =>
                    (element.widget as Container).decoration is BoxDecoration,
              )
              .map((element) => find.byWidget(element.widget))
              .first,
        );

    Future<(Rect, Rect)> measure(
      WidgetTester tester,
      SnackyBuilder builder,
      Snacky snacky,
    ) async {
      await pumpApp(tester, builder);
      await show(tester, snacky);
      final result = (
        cardOf(tester, snacky.title),
        tester.getRect(find.text(snacky.title)),
      );
      await closeAll(tester);
      return result;
    }

    testWidgets('shadcn/ui: Sonner', (tester) async {
      final (card, title) = await measure(
        tester,
        const ShadcnSnackyBuilder(),
        const Snacky(title: 'Saved', openUntillClosed: true),
      );
      // 1 px border, 16 px padding, 13 px at a line height of 1.5.
      // Text lines are rounded to whole pixels.
      expect(card.height, closeTo(2 + 16 + 19.5 + 16, 0.5));
      // The icon is pulled 3 px into the padding: 16 - 3 + 16 + 4 + 6.
      expect(title.left - card.left, 1 + 39);
    });

    testWidgets('Material 3: 48 px for one line, 68 px for two',
        (tester) async {
      final (oneLine, title) = await measure(
        tester,
        const MaterialSnackyBuilder(iconBuilder: _noIcon),
        const Snacky(title: 'Saved', openUntillClosed: true),
      );
      expect(oneLine.height, 48);
      expect(title.left - oneLine.left, 16);
      final (twoLines, _) = await measure(
        tester,
        const MaterialSnackyBuilder(),
        const Snacky(
          title: 'Saved',
          subtitle: 'In your drafts',
          openUntillClosed: true,
        ),
      );
      expect(twoLines.height, 68);
      final (closable, _) = await measure(
        tester,
        const MaterialSnackyBuilder(),
        const Snacky(
          title: 'Saved',
          canBeClosed: true,
          openUntillClosed: true,
        ),
      );
      expect(closable.height, 48);
    });

    testWidgets('Accent bar: Carbon toast notification', (tester) async {
      final (card, title) = await measure(
        tester,
        const AccentBarSnackyBuilder(),
        const Snacky(
          title: 'Saved',
          subtitle: 'In your drafts',
          openUntillClosed: true,
        ),
      );
      // 16 px above and below two lines of 14/18, in a 1 px border.
      expect(card.height, 2 + 16 + 18 + 18 + 16);
      // 3 px bar + 13 px padding, a 20 px icon and a 16 px gap.
      expect(title.left - card.left, 1 + 3 + 13 + 20 + 16);
      expect(title.top - card.top, 1 + 16);
    });

    testWidgets('Soft: Ant Design alert, with and without a description',
        (tester) async {
      final (compact, compactTitle) = await measure(
        tester,
        const SoftSnackyBuilder(),
        const Snacky(title: 'Saved', openUntillClosed: true),
      );
      // The 40 px of an Ant Design alert: 8 px, a line of 22 px, 8 px.
      expect(compact.height, 40);
      expect(compactTitle.left - compact.left, 1 + 12 + 14 + 8);
      final (full, fullTitle) = await measure(
        tester,
        const SoftSnackyBuilder(),
        const Snacky(
          title: 'Saved',
          subtitle: 'In your drafts',
          openUntillClosed: true,
        ),
      );
      expect(full.height, closeTo(2 + 20 + 16 * 22 / 14 + 8 + 22 + 20, 0.5));
      expect(fullTitle.left - full.left, 1 + 24 + 24 + 12);
      expect(fullTitle.top - full.top, 1 + 20);
    });
  });
}

IconData? _noIcon(Snacky snacky) => null;
