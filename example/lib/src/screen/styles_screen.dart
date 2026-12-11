import 'package:impaktfull_ui/impaktfull_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:snacky_example/src/showcase_settings.dart';
import 'package:snacky_example/src/style/snacky_style.dart';
import 'package:snacky_example/src/widget/code_block.dart';
import 'package:snacky_example/src/widget/showcase_page.dart';
import 'package:snacky_example/src/widget/snacky_preview.dart';

/// Every builder of snacky with every type of snacky.
class StylesScreen extends StatelessWidget {
  const StylesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ShowcaseSettings.instance,
      builder: (context, _) => ShowcasePage(
        title: 'Seven styles built in, yours in one class',
        subtitle: 'A builder draws every snacky of the app. Pick one of the builders that ship with snacky, tune its colours, icons and text styles, or write your own.',
        children: [
          ShowcaseGrid(
            minChildWidth: 420,
            children: [
              for (final style in SnackyStyle.values) ...[
                StyleCard(style: style),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// The snackies of every [SnackyType] in [style], with its code.
class StyleCard extends StatelessWidget {
  final SnackyStyle style;

  /// False in the README screenshots: only the snackies.
  final bool showCode;

  const StyleCard({required this.style, this.showCode = true, super.key});

  static const examples = [
    (SnackyType.success, 'Payment received', 'We sent the receipt to you.'),
    (SnackyType.error, 'Upload failed', 'Check your connection and try again.'),
    (SnackyType.warning, 'Storage almost full', 'You have used 92% of 5 GB.'),
    (SnackyType.info, 'New version available', 'Restart the app to update.'),
    (SnackyType.branded, 'Welcome to Snacky', 'You deserve a simple snack!'),
  ];

  @override
  Widget build(BuildContext context) {
    final settings = ShowcaseSettings.instance;
    final isActive = settings.style == style;
    return ShowcaseCard(
      title: style.title,
      subtitle: style.description,
      trailing: !showCode
          ? null
          : isActive
          ? const ImpaktfullUiBadge(
              type: ImpaktfullUiBadgeType.success,
              title: 'In use',
              leadingAsset: ImpaktfullUiAsset.icon(PhosphorIcons.check),
            )
          : ImpaktfullUiButton(
              type: ImpaktfullUiButtonType.secondary,
              size: ImpaktfullUiButtonSize.small,
              title: 'Use this style',
              onTap: () {
                settings.style = style;
                SnackyController.instance.showMessage(
                  (context) => Snacky(
                    title: 'Every snacky is now ${style.title.toLowerCase()}',
                    subtitle: 'Open the playground to try every option.',
                    type: SnackyType.branded,
                  ),
                );
              },
            ),
      child: ImpaktfullUiAutoLayout.vertical(
        spacing: 16,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ImpaktfullUiAutoLayout.vertical(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (type, title, subtitle) in examples) ...[
                SnackyPreview(
                  builder: style.builder,
                  snacky: SnackyPreview.prepare(
                    title: title,
                    subtitle: style == SnackyStyle.toast ? null : subtitle,
                    type: type,
                  ),
                ),
              ],
            ],
          ),
          if (showCode) ...[CodeBlock(code: style.code)],
        ],
      ),
    );
  }
}
