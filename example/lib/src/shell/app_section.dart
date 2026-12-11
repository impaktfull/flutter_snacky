import 'package:flutter/widgets.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:snacky_example/src/screen/demos_screen.dart';
import 'package:snacky_example/src/screen/layout_screen.dart';
import 'package:snacky_example/src/screen/playground_screen.dart';
import 'package:snacky_example/src/screen/queue_screen.dart';
import 'package:snacky_example/src/screen/styles_screen.dart';

/// The parts of the showcase, in its sidebar and bottom navigation.
enum AppSection {
  playground(
    title: 'Playground',
    shortTitle: 'Play',
    route: '/',
    icon: PhosphorIcons.sliders,
    selectedIcon: PhosphorIcons.slidersFill,
  ),
  styles(
    title: 'Styles',
    shortTitle: 'Styles',
    route: '/styles',
    icon: PhosphorIcons.paintBrush,
    selectedIcon: PhosphorIcons.paintBrushFill,
  ),
  demos(
    title: 'In an app',
    shortTitle: 'In an app',
    route: '/demos',
    icon: PhosphorIcons.squaresFour,
    selectedIcon: PhosphorIcons.squaresFourFill,
  ),
  queue(
    title: 'Queue',
    shortTitle: 'Queue',
    route: '/queue',
    icon: PhosphorIcons.stack,
    selectedIcon: PhosphorIcons.stackFill,
  ),
  layout(
    title: 'Responsive',
    shortTitle: 'Layout',
    route: '/responsive',
    icon: PhosphorIcons.browsers,
    selectedIcon: PhosphorIcons.browsersFill,
  );

  final String title;

  /// The title in the bottom navigation of a phone.
  final String shortTitle;
  final String route;
  final IconData icon;
  final IconData selectedIcon;

  const AppSection({
    required this.title,
    required this.shortTitle,
    required this.route,
    required this.icon,
    required this.selectedIcon,
  });

  static AppSection? fromRoute(String? route) {
    for (final section in values) {
      if (section.route == route) return section;
    }
    return null;
  }

  Widget buildScreen() => switch (this) {
    AppSection.playground => const PlaygroundScreen(),
    AppSection.styles => const StylesScreen(),
    AppSection.demos => const DemosScreen(),
    AppSection.queue => const QueueScreen(),
    AppSection.layout => const LayoutScreen(),
  };
}
