// Flutter 3.47 deprecates the Material library in favour of the material_ui
// package. Snacky keeps it, so it needs no package and looks exactly the same.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:snacky/src/model/cancelable_snacky.dart';
import 'package:snacky/src/widget/touch_feedback.dart';

/// The content of a snacky of the newer builders: a leading icon, the title,
/// the subtitle and the bottom widget, the trailing widget, and a close button
/// or a chevron when the snacky can be tapped.
class SnackyContentRow extends StatelessWidget {
  final CancelableSnacky cancelableSnacky;

  /// Shown when the snacky has no leadingWidgetBuilder. Null for none.
  final Widget? leading;
  final TextStyle titleStyle;
  final TextStyle subtitleStyle;
  final IconData closeIcon;
  final Color iconColor;
  final double actionIconSize;
  final EdgeInsetsGeometry padding;
  final bool disableInkWell;
  final CrossAxisAlignment crossAxisAlignment;

  const SnackyContentRow({
    required this.cancelableSnacky,
    required this.leading,
    required this.titleStyle,
    required this.subtitleStyle,
    required this.closeIcon,
    required this.iconColor,
    required this.padding,
    required this.disableInkWell,
    this.actionIconSize = 18,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final snacky = cancelableSnacky.snacky;
    final leading = snacky.leadingWidgetBuilder?.call(
          context,
          cancelableSnacky,
        ) ??
        this.leading;
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: crossAxisAlignment,
        children: [
          if (leading != null) ...[
            leading,
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(snacky.title, style: titleStyle),
                if (snacky.subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(snacky.subtitle!, style: subtitleStyle),
                ],
                if (snacky.bottomWidgetBuilder != null) ...[
                  snacky.bottomWidgetBuilder!(context, cancelableSnacky),
                ],
              ],
            ),
          ),
          if (snacky.trailingWidgetBuilder != null) ...[
            const SizedBox(width: 12),
            snacky.trailingWidgetBuilder!(context, cancelableSnacky),
          ],
          if (snacky.canBeClosed) ...[
            const SizedBox(width: 8),
            TouchFeedback(
              borderRadius: BorderRadius.circular(999),
              onTap: cancelableSnacky.cancel,
              disableInkWell: disableInkWell,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Icon(closeIcon, color: iconColor, size: actionIconSize),
              ),
            ),
          ] else if (snacky.onTap != null) ...[
            const SizedBox(width: 8),
            Icon(
              Icons.keyboard_arrow_right,
              color: iconColor,
              size: actionIconSize + 4,
            ),
          ],
        ],
      ),
    );
  }
}
