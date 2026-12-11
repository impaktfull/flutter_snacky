import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:impaktfull_ui/impaktfull_ui.dart';
import 'package:snacky_example/src/app.dart';
import 'package:snacky_example/src/showcase_settings.dart';
import 'package:snacky_example/src/shell/app_shell.dart';

void main() {
  testWidgets('the sidebar switches between light and dark', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SnackyShowcaseApp(initialRoute: '/'));
    await tester.pumpAndSettle();
    ImpaktfullUiThemeMode selected() => tester
        .widget<ImpaktfullUiSegmentedControl<ImpaktfullUiThemeMode>>(
          find.byType(ImpaktfullUiSegmentedControl<ImpaktfullUiThemeMode>),
        )
        .value;
    Brightness brightness() =>
        ImpaktfullUiTheme.of(tester.element(find.byType(AppLogo))).brightness;

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(ShowcaseSettings.instance.themeMode, ImpaktfullUiThemeMode.dark);
    expect(brightness(), Brightness.dark);
    expect(selected(), ImpaktfullUiThemeMode.dark);

    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();
    expect(ShowcaseSettings.instance.themeMode, ImpaktfullUiThemeMode.light);
    expect(brightness(), Brightness.light);
    expect(selected(), ImpaktfullUiThemeMode.light);

    // The platform is light in a test: the theme stays the same.
    await tester.tap(find.text('Auto'));
    await tester.pumpAndSettle();
    expect(selected(), ImpaktfullUiThemeMode.system);
  });
}
