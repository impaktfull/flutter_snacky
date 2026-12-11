// Flutter 3.47 deprecates the Material library in favour of the material_ui
// package. Snacky keeps it, so it needs no package and looks exactly the same.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:snacky/src/model/cancelable_snacky.dart';
import 'package:snacky/src/widget/touch_feedback.dart';

/// How the close button (or the chevron of a tappable snacky) of a
/// [SnackyContentRow] looks and where it sits.
class SnackyCloseButtonStyle {
  final IconData icon;
  final double iconSize;

  /// The size of the button: its tap target.
  final Size size;
  final Color color;

  /// Space between the content and the button.
  final double gap;

  /// Space between the button and the edges of the snacky: the padding of the
  /// snacky when the button sits inside it, zero when it sits flush.
  final EdgeInsetsGeometry padding;
  final BoxDecoration? decoration;

  const SnackyCloseButtonStyle({
    required this.icon,
    required this.iconSize,
    required this.size,
    required this.color,
    required this.gap,
    required this.padding,
    this.decoration,
  });
}

/// The content of a snacky of the newer builders: a leading icon, the title,
/// the subtitle and the bottom widget, the trailing widget, and a close button
/// or a chevron when the snacky can be tapped.
class SnackyContentRow extends StatelessWidget {
  final CancelableSnacky cancelableSnacky;

  /// Shown when the snacky has no leadingWidgetBuilder. Null for none.
  final Widget? leading;
  final TextStyle titleStyle;
  final TextStyle subtitleStyle;

  /// The padding of the content. Without a close button or chevron its end is
  /// the space to the edge; with one, [SnackyCloseButtonStyle.gap] is.
  final EdgeInsetsGeometry padding;

  /// Space between the leading widget and the texts.
  final double leadingGap;

  /// Space between the title and the subtitle.
  final double textGap;
  final SnackyCloseButtonStyle closeButtonStyle;
  final bool disableInkWell;
  final CrossAxisAlignment crossAxisAlignment;

  const SnackyContentRow({
    required this.cancelableSnacky,
    required this.leading,
    required this.titleStyle,
    required this.subtitleStyle,
    required this.padding,
    required this.leadingGap,
    required this.textGap,
    required this.closeButtonStyle,
    required this.disableInkWell,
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
    final closeButton = _buildCloseButton();
    final padding = this.padding.resolve(Directionality.of(context));
    final contentPadding = closeButton == null
        ? padding
        : EdgeInsetsDirectional.only(
            start: Directionality.of(context) == TextDirection.ltr
                ? padding.left
                : padding.right,
            top: padding.top,
            end: closeButtonStyle.gap,
            bottom: padding.bottom,
          );
    return Row(
      crossAxisAlignment: crossAxisAlignment,
      children: [
        Expanded(
          child: Padding(
            padding: contentPadding,
            child: Row(
              crossAxisAlignment: crossAxisAlignment,
              children: [
                if (leading != null) ...[
                  leading,
                  SizedBox(width: leadingGap),
                ],
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(snacky.title, style: titleStyle),
                      if (snacky.subtitle != null) ...[
                        SizedBox(height: textGap),
                        Text(snacky.subtitle!, style: subtitleStyle),
                      ],
                      if (snacky.bottomWidgetBuilder != null) ...[
                        snacky.bottomWidgetBuilder!(context, cancelableSnacky),
                      ],
                    ],
                  ),
                ),
                if (snacky.trailingWidgetBuilder != null) ...[
                  SizedBox(width: leadingGap),
                  snacky.trailingWidgetBuilder!(context, cancelableSnacky),
                ],
              ],
            ),
          ),
        ),
        if (closeButton != null)
          Padding(padding: closeButtonStyle.padding, child: closeButton),
      ],
    );
  }

  Widget? _buildCloseButton() {
    final snacky = cancelableSnacky.snacky;
    final style = closeButtonStyle;
    if (snacky.canBeClosed) {
      return TouchFeedback(
        borderRadius: BorderRadius.circular(999),
        onTap: cancelableSnacky.cancel,
        disableInkWell: disableInkWell,
        child: _box(Icon(style.icon, color: style.color, size: style.iconSize)),
      );
    }
    if (snacky.onTap != null) {
      return _box(
        Icon(
          Icons.keyboard_arrow_right,
          color: style.color,
          size: style.iconSize + 4,
        ),
        decorated: false,
      );
    }
    return null;
  }

  Widget _box(Widget icon, {bool decorated = true}) => Container(
        width: closeButtonStyle.size.width,
        height: closeButtonStyle.size.height,
        alignment: Alignment.center,
        decoration: decorated ? closeButtonStyle.decoration : null,
        child: icon,
      );
}
