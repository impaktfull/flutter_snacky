import 'package:flutter/services.dart';
import 'package:impaktfull_ui/impaktfull_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

/// Dart code, with a button to copy it.
class CodeBlock extends StatelessWidget {
  final String code;

  const CodeBlock({required this.code, super.key});

  @override
  Widget build(BuildContext context) {
    final theme = ImpaktfullUiTheme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.colors.card2,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colors.border),
      ),
      child: Stack(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 16, 56, 16),
            child: SelectableText(
              code,
              style: theme.textStyles.onCard.text.small.copyWith(
                fontFamily: 'GeistMono',
                height: 1.6,
              ),
            ),
          ),
          PositionedDirectional(
            top: 6,
            end: 6,
            child: ImpaktfullUiIconButton(
              onTap: () {
                Clipboard.setData(ClipboardData(text: code));
                SnackyController.instance.showMessage(
                  (context) => const Snacky(
                    title: 'Copied to the clipboard',
                    type: SnackyType.success,
                    showDuration: Duration(seconds: 2),
                  ),
                );
              },
              asset: const ImpaktfullUiAsset.icon(PhosphorIcons.copy),
              tooltip: 'Copy',
            ),
          ),
        ],
      ),
    );
  }
}
