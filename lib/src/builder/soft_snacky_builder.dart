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

/// A snacky in the style of the alerts of [Ant Design](https://ant.design)
/// and [Chakra UI](https://chakra-ui.com): a background and a border tinted
/// with the colour of its type.
class SoftSnackyBuilder extends SnackyBuilder {
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry margin;

  /// Defaults to the padding of the Ant Design alert: 20 by 24 with a
  /// subtitle, 8 by 12 without.
  final EdgeInsetsGeometry? padding;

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

  const SoftSnackyBuilder({
    this.brightness,
    this.backgroundColorBuilder,
    this.iconColorBuilder,
    this.iconBuilder,
    this.textStyleBuilder,
    this.closeIconBuilder,
    this.disableInkwell = false,
    this.borderBuilder,
    this.margin = const EdgeInsets.all(16),
    this.padding,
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
    final color =
        iconColorBuilder?.call(snacky) ?? palette.typeColor(snacky.type);
    final icon = iconBuilder != null
        ? iconBuilder!(snacky)
        : SnackyPalette.filledIcon(snacky.type);
    final background = backgroundColorBuilder?.call(snacky) ??
        Color.alphaBlend(
          color.withAlpha(palette.isDark ? 0x2E : 0x1A),
          palette.surface,
        );
    // The spacing of the Ant Design alert. With a subtitle: 20/24 px padding,
    // a 24 px icon with a 12 px gap at the top, a 16 px title and 8 px to the
    // subtitle. Without: 8/12 px padding, a 14 px icon with an 8 px gap.
    final hasSubtitle = snacky.subtitle != null;
    final padding = (this.padding ??
            (hasSubtitle
                ? const EdgeInsets.symmetric(vertical: 20, horizontal: 24)
                : const EdgeInsets.symmetric(vertical: 8, horizontal: 12)))
        .resolve(textDirection);
    final titleStyle = _textStyle(
      snacky,
      SnackyTextType.title,
      TextStyle(
        color: palette.foreground,
        fontSize: hasSubtitle ? 16 : 14,
        height: 22 / 14,
        fontWeight: FontWeight.w600,
      ),
    );
    final titleLineHeight =
        (titleStyle.fontSize ?? 14) * (titleStyle.height ?? 22 / 14);
    return Container(
      decoration: BoxDecoration(
        color: background,
        border: borderBuilder?.call(snacky) ??
            Border.all(color: color.withAlpha(palette.isDark ? 0x66 : 0x59)),
        borderRadius: borderRadius,
      ),
      child: SnackyContentRow(
        cancelableSnacky: cancelableSnacky,
        padding: padding,
        leadingGap: hasSubtitle ? 12 : 8,
        textGap: 8,
        crossAxisAlignment:
            hasSubtitle ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        disableInkWell: disableInkwell,
        leading: icon == null
            ? null
            : Icon(icon, size: hasSubtitle ? 24 : 14, color: color),
        titleStyle: titleStyle,
        subtitleStyle: _textStyle(
          snacky,
          SnackyTextType.subtitle,
          TextStyle(
            color: palette.foreground.withAlpha(0xD9),
            fontSize: 14,
            height: 22 / 14,
          ),
        ),
        closeButtonStyle: SnackyCloseButtonStyle(
          icon: closeIconBuilder?.call(snacky) ?? Icons.close,
          iconSize: 12,
          size: Size(16, titleLineHeight),
          color: palette.foreground.withAlpha(0x73),
          gap: 8,
          padding: EdgeInsets.only(
            top: hasSubtitle ? padding.top : 0,
            left: textDirection == TextDirection.ltr ? 0 : padding.left,
            right: textDirection == TextDirection.ltr ? padding.right : 0,
          ),
        ),
      ),
    );
  }

  TextStyle _textStyle(Snacky snacky, SnackyTextType type, TextStyle style) =>
      textStyleBuilder?.call(snacky, type) ?? style;
}
