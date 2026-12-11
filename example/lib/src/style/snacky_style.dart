import 'package:flutter/widgets.dart';
import 'package:snacky/snacky.dart';
import 'package:snacky_example/src/style/showcase_snacky_builder.dart';

/// A look for every snacky: the [SnackyBuilder] passed to
/// `SnackyConfiguratorWidget`.
enum SnackyStyle {
  simple(
    title: 'Simple',
    description: 'A clean white card with an icon in the colour of its type. The default builder.',
    code: '''SnackyConfiguratorWidget(
  snackyBuilder: const SimpleSnackyBuilder(
    borderRadius: BorderRadius.all(Radius.circular(12)),
  ),
  app: MaterialApp(...),
)''',
  ),
  gradient(
    title: 'Gradient',
    description: 'A soft glow in the colour of its type behind the icon, for a little more personality.',
    code: '''SnackyConfiguratorWidget(
  snackyBuilder: const GradientSnackyBuilder(
    borderRadius: BorderRadius.all(Radius.circular(12)),
  ),
  app: MaterialApp(...),
)''',
  ),
  toast(
    title: 'Toast',
    description: 'A compact toast that hugs its text, for short confirmations that should not get in the way.',
    code: '''SnackyConfiguratorWidget(
  snackyBuilder: const ToastSnackyBuilder(),
  app: MaterialApp(...),
)''',
  ),
  shadcn(
    title: 'shadcn/ui',
    description: 'In the style of the toasts of shadcn/ui (Sonner): a hairline border, a soft shadow and a muted description. Light and dark.',
    code: '''SnackyConfiguratorWidget(
  snackyBuilder: const ShadcnSnackyBuilder(),
  app: MaterialApp(...),
)''',
  ),
  material(
    title: 'Material 3',
    description: 'In the style of the Material 3 snackbar: the inverse surface of the ColorScheme of your app, so it follows your Material theme.',
    code: '''SnackyConfiguratorWidget(
  snackyBuilder: const MaterialSnackyBuilder(),
  app: MaterialApp(...),
)''',
  ),
  accentBar(
    title: 'Accent bar',
    description: 'In the style of IBM Carbon and Microsoft Fluent: a card with a bar in the colour of its type on its start edge. Light and dark.',
    code: '''SnackyConfiguratorWidget(
  snackyBuilder: const AccentBarSnackyBuilder(),
  app: MaterialApp(...),
)''',
  ),
  soft(
    title: 'Soft',
    description: 'In the style of Ant Design and Chakra UI: a background and a border tinted with the colour of its type. Light and dark.',
    code: '''SnackyConfiguratorWidget(
  snackyBuilder: const SoftSnackyBuilder(),
  app: MaterialApp(...),
)''',
  ),
  custom(
    title: 'Your own',
    description: 'Extend SnackyBuilder and draw anything. This one follows the theme of the app, in light and dark.',
    code: '''class MySnackyBuilder extends SnackyBuilder {
  const MySnackyBuilder();

  @override
  Widget build(context, layoutConfig, cancelableSnacky, controller) {
    return BaseSnackyWidget(
      cancelableSnacky: cancelableSnacky,
      snackyController: controller,
      layoutConfig: layoutConfig,
      width: layoutConfig.getSnackyWidth(context),
      customBuilder: (context, cancelableSnacky) =>
          MySnackyCard(snacky: cancelableSnacky.snacky),
    );
  }
}

SnackyConfiguratorWidget(
  snackyBuilder: const MySnackyBuilder(),
  app: MaterialApp(...),
)''',
  );

  final String title;
  final String description;

  /// How an app sets up this style.
  final String code;

  const SnackyStyle({
    required this.title,
    required this.description,
    required this.code,
  });

  SnackyBuilder get builder => switch (this) {
    SnackyStyle.simple => const SimpleSnackyBuilder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
    ),
    SnackyStyle.gradient => const GradientSnackyBuilder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
    ),
    SnackyStyle.toast => const ToastSnackyBuilder(),
    SnackyStyle.shadcn => const ShadcnSnackyBuilder(),
    SnackyStyle.material => const MaterialSnackyBuilder(),
    SnackyStyle.accentBar => const AccentBarSnackyBuilder(),
    SnackyStyle.soft => const SoftSnackyBuilder(),
    SnackyStyle.custom => const ShowcaseSnackyBuilder(),
  };
}
