// Flutter 3.47 deprecates the Material library in favour of the material_ui
// package. Snacky keeps it, so it needs no package and looks exactly the same.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:snacky/src/builder/snacky_builder.dart';
import 'package:snacky/src/builder/snacky_text_type.dart';
import 'package:snacky/src/builder/util/snacky_content_row.dart';
import 'package:snacky/src/builder/util/snacky_palette.dart';
import 'package:snacky/src/config/snacky_layout_config.dart';
import 'package:snacky/src/controller/snacky_controller.dart';
import 'package:snacky/src/model/cancelable_snacky.dart';
import 'package:snacky/src/model/snacky.dart';
import 'package:snacky/src/widget/base_snacky_widget.dart';

/// A snacky in the style of the toasts of [shadcn/ui](https://ui.shadcn.com)
/// (Sonner): a card with a hairline border and a soft shadow, a small icon in
/// the colour of its type and a muted description.
class ShadcnSnackyBuilder extends SnackyBuilder {
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry padding;

  /// Light or dark. Defaults to the brightness of the Material theme.
  final Brightness? brightness;
  final Color Function(Snacky)? backgroundColorBuilder;

  /// The colour of the type of a snacky: its icon, and its accent.
  final Color Function(Snacky)? iconColorBuilder;
  final IconData? Function(Snacky)? iconBuilder;
  final TextStyle Function(Snacky, SnackyTextType)? textStyleBuilder;
  final IconData? Function(Snacky)? closeIconBuilder;
  final bool disableInkwell;
  final BoxBorder Function(Snacky)? borderBuilder;

  const ShadcnSnackyBuilder({
    this.brightness,
    this.backgroundColorBuilder,
    this.iconColorBuilder,
    this.iconBuilder,
    this.textStyleBuilder,
    this.closeIconBuilder,
    this.disableInkwell = false,
    this.borderBuilder,
    this.margin = const EdgeInsets.all(16),
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = const BorderRadius.all(Radius.circular(8)),
  });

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
      margin: snacky.margin ?? margin,
      width: layoutConfig.getSnackyWidth(context),
      disableInkWell: disableInkwell,
      borderRadius: borderRadius,
      layoutConfig: layoutConfig,
      customBuilder: snacky.builder ??
          (context, cancelableSnacky) => _build(context, cancelableSnacky),
    );
  }

  Widget _build(BuildContext context, CancelableSnacky cancelableSnacky) {
    final snacky = cancelableSnacky.snacky;
    final palette = SnackyPalette.of(context, brightness);
    final textDirection = Directionality.of(context);
    final padding = this.padding.resolve(textDirection);
    final icon = iconBuilder != null
        ? iconBuilder!(snacky)
        : SnackyPalette.filledIcon(snacky.type);
    // The spacing of Sonner: a 16 px icon pulled 3 px into the padding, 4 px
    // margin and a 6 px gap to the texts, and a 2 px gap between them.
    return Container(
      decoration: BoxDecoration(
        color: backgroundColorBuilder?.call(snacky) ?? palette.surface,
        border:
            borderBuilder?.call(snacky) ?? Border.all(color: palette.border),
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: palette.shadow,
            offset: const Offset(0, 4),
            blurRadius: 12,
          ),
        ],
      ),
      child: SnackyContentRow(
        cancelableSnacky: cancelableSnacky,
        padding: padding,
        leadingGap: 7,
        textGap: 2,
        disableInkWell: disableInkwell,
        leading: icon == null
            ? null
            : Transform.translate(
                offset: Offset(textDirection == TextDirection.ltr ? -3 : 3, 0),
                child: Icon(
                  icon,
                  size: 16,
                  color: iconColorBuilder?.call(snacky) ??
                      palette.typeColor(snacky.type),
                ),
              ),
        titleStyle: _textStyle(
          snacky,
          SnackyTextType.title,
          TextStyle(
            color: palette.foreground,
            fontSize: 13,
            height: 1.5,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitleStyle: _textStyle(
          snacky,
          SnackyTextType.subtitle,
          TextStyle(
            color: palette.mutedForeground,
            fontSize: 13,
            height: 1.4,
          ),
        ),
        closeButtonStyle: SnackyCloseButtonStyle(
          icon: closeIconBuilder?.call(snacky) ?? Icons.close,
          iconSize: 12,
          size: const Size.square(20),
          color: palette.foreground,
          gap: 6,
          padding: EdgeInsets.only(
            left: textDirection == TextDirection.ltr ? 0 : padding.left,
            right: textDirection == TextDirection.ltr ? padding.right : 0,
          ),
          decoration: BoxDecoration(
            color: palette.surface,
            shape: BoxShape.circle,
            border: Border.all(color: palette.border),
          ),
        ),
      ),
    );
  }

  TextStyle _textStyle(Snacky snacky, SnackyTextType type, TextStyle style) =>
      textStyleBuilder?.call(snacky, type) ?? style;
}
