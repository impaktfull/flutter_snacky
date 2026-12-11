import 'package:flutter/widgets.dart';
import 'package:snacky_example/src/shell/app_section.dart';
import 'package:snacky_example/src/shell/app_shell.dart';

/// The routes of the showcase: one per [AppSection], so every section has its
/// own URL on the web (`/#/styles`).
class ShowcaseNavigator {
  static final instance = ShowcaseNavigator();

  final navigatorKey = GlobalKey<NavigatorState>();

  String get initialRoute =>
      WidgetsBinding.instance.platformDispatcher.defaultRouteName;

  Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final section =
        AppSection.fromRoute(settings.name) ?? AppSection.playground;
    return PageRouteBuilder<void>(
      settings: RouteSettings(name: section.route),
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
      pageBuilder: (context, _, _) =>
          AppShell(section: section, child: section.buildScreen()),
    );
  }

  /// Opens [section]. The [SnackyNavigationObserver] of the app closes the
  /// snackies of the previous section.
  void goTo(AppSection section) => navigatorKey.currentState
      ?.pushNamedAndRemoveUntil(section.route, (_) => false);
}
