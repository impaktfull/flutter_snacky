import 'package:impaktfull_ui/impaktfull_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

/// A [SnackyBuilder] of the showcase itself, to show that a snacky can look
/// like anything: an inverted card that takes its colours from the
/// impaktfull_ui theme, so it follows light and dark.
class ShowcaseSnackyBuilder extends SnackyBuilder {
  const ShowcaseSnackyBuilder();

  static const _borderRadius = BorderRadius.all(Radius.circular(16));

  @override
  Widget build(
    BuildContext context,
    SnackyLayoutConfig layoutConfig,
    CancelableSnacky cancelableSnacky,
    SnackyController snackyController,
  ) {
    final snacky = cancelableSnacky.snacky;
    return BaseSnackyWidget(
      cancelableSnacky: cancelableSnacky,
      snackyController: snackyController,
      layoutConfig: layoutConfig,
      margin: snacky.margin ?? const EdgeInsets.all(16),
      width: layoutConfig.getSnackyWidth(context),
      borderRadius: _borderRadius,
      customBuilder:
          snacky.builder ??
          (context, cancelableSnacky) =>
              _ShowcaseSnackyCard(cancelableSnacky: cancelableSnacky),
    );
  }
}

class _ShowcaseSnackyCard extends StatelessWidget {
  final CancelableSnacky cancelableSnacky;

  const _ShowcaseSnackyCard({required this.cancelableSnacky});

  @override
  Widget build(BuildContext context) {
    final theme = ImpaktfullUiTheme.of(context);
    final snacky = cancelableSnacky.snacky;
    // The inverse of the screen: dark on a light screen, light on a dark one.
    final background = theme.colors.text;
    final foreground = theme.colors.canvas;
    final color = switch (snacky.type) {
      SnackyType.success => theme.colors.success,
      SnackyType.error => theme.colors.error,
      SnackyType.warning => theme.colors.warning,
      SnackyType.info => theme.colors.info,
      SnackyType.branded => theme.colors.accent,
    };
    final icon = switch (snacky.type) {
      SnackyType.success => PhosphorIcons.checkCircleFill,
      SnackyType.error => PhosphorIcons.xCircleFill,
      SnackyType.warning => PhosphorIcons.warningFill,
      SnackyType.info => PhosphorIcons.infoFill,
      SnackyType.branded => PhosphorIcons.sparkleFill,
    };
    final textStyle = theme.textStyles.onCanvas.text.medium;
    return Container(
      decoration: BoxDecoration(
        color: background,
        borderRadius: ShowcaseSnackyBuilder._borderRadius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.16),
            offset: const Offset(0, 8),
            blurRadius: 24,
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
      child: Row(
        children: [
          if (snacky.leadingWidgetBuilder != null) ...[
            snacky.leadingWidgetBuilder!(context, cancelableSnacky),
          ] else ...[
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.18),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
          ],
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  snacky.title,
                  style: textStyle.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (snacky.subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    snacky.subtitle!,
                    style: theme.textStyles.onCanvas.text.small.copyWith(
                      color: foreground.withValues(alpha: 0.72),
                    ),
                  ),
                ],
                if (snacky.bottomWidgetBuilder != null) ...[
                  snacky.bottomWidgetBuilder!(context, cancelableSnacky),
                ],
              ],
            ),
          ),
          if (snacky.trailingWidgetBuilder != null) ...[
            const SizedBox(width: 8),
            snacky.trailingWidgetBuilder!(context, cancelableSnacky),
          ],
          if (snacky.canBeClosed) ...[
            const SizedBox(width: 4),
            ImpaktfullUiIconButton(
              onTap: cancelableSnacky.cancel,
              asset: const ImpaktfullUiAsset.icon(PhosphorIcons.x),
              color: foreground,
              tooltip: 'Close',
            ),
          ] else if (snacky.onTap != null) ...[
            const SizedBox(width: 4),
            Icon(PhosphorIcons.caretRight, color: foreground, size: 20),
            const SizedBox(width: 4),
          ] else ...[
            const SizedBox(width: 4),
          ],
        ],
      ),
    );
  }
}
