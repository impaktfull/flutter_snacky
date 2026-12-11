import 'package:impaktfull_ui/impaktfull_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:snacky_example/src/showcase_settings.dart';
import 'package:snacky_example/src/shell/showcase_navigator.dart';

/// The showcase of snacky.
///
/// Like any app that uses snacky, it wraps its app once in a
/// [SnackyConfiguratorWidget] and shows every snacky with
/// [SnackyController.instance]. The builder of that configurator is the style
/// picked in the showcase, so switching styles restyles every snacky.
class SnackyShowcaseApp extends StatelessWidget {
  /// The route the app opens on. Defaults to the route of the platform (the
  /// URL on the web).
  final String? initialRoute;

  const SnackyShowcaseApp({this.initialRoute, super.key});

  /// The responsive layout of the showcase: full width at the top of a phone,
  /// a card in the top end corner of a wider screen.
  static const layoutConfig = SnackyLayoutConfig(
    breakpoints: [
      SnackyLayoutBreakpointConfig(
        minWidth: 0,
        maxWidth: 600,
        snackyMaxWidth: double.infinity,
        snackyLocation: SnackyLocation.top,
      ),
      SnackyLayoutBreakpointConfig(
        minWidth: 600,
        maxWidth: 900,
        snackyMaxWidth: 360,
        snackyLocation: SnackyLocation.topEnd,
      ),
      SnackyLayoutBreakpointConfig(
        minWidth: 900,
        maxWidth: double.infinity,
        snackyPercentage: 0.33,
        snackyMaxWidth: 480,
        snackyLocation: SnackyLocation.topEnd,
      ),
    ],
  );

  static final lightTheme = ImpaktfullUiTheme.getDefault(
    fontFamilyDisplay: 'Geist',
    fontFamilyText: 'Geist',
  );

  static final darkTheme = ImpaktfullUiTheme.getDefaultDark(
    fontFamilyDisplay: 'Geist',
    fontFamilyText: 'Geist',
  );

  /// The Material theme of the app: the built-in builders of snacky draw their
  /// text with its font.
  static final materialTheme = ThemeData(
    fontFamily: 'Geist',
    colorScheme: ColorScheme.fromSeed(seedColor: lightTheme.colors.accent),
  );

  /// impaktfull_ui shows its own notifications with a snacky configurator of
  /// its own. It gets its own controller, so [SnackyController.instance]
  /// belongs to the configurator of the showcase.
  static final _impaktfullUiSnackyController = SnackyController();

  @override
  Widget build(BuildContext context) {
    final settings = ShowcaseSettings.instance;
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => SnackyConfiguratorWidget(
        snackyBuilder: settings.style.builder,
        layoutConfig: layoutConfig,
        // The built-in builders of snacky draw their text with the font of the
        // Material theme.
        app: Theme(
          data: materialTheme,
          child: ImpaktfullUiApp(
            title: 'Snacky',
            impaktfullUiTheme: lightTheme,
            impaktfullUiDarkTheme: darkTheme,
            themeMode: settings.themeMode,
            showDebugFlag: false,
            snackyController: _impaktfullUiSnackyController,
            // Closes the snackies of SnackyController.instance when a screen is
            // pushed.
            snackyUseNavigationObserver: false,
            navigatorObservers: [SnackyNavigationObserver()],
            navigatorKey: ShowcaseNavigator.instance.navigatorKey,
            initialRoute:
                initialRoute ?? ShowcaseNavigator.instance.initialRoute,
            onGenerateRoute: ShowcaseNavigator.instance.onGenerateRoute,
          ),
        ),
      ),
    );
  }
}
