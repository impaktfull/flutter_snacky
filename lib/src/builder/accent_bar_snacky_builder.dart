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

/// A snacky in the style of the notifications of
/// [IBM Carbon](https://carbondesignsystem.com) and
/// [Microsoft Fluent](https://fluent2.microsoft.design): a card with a bar in
/// the colour of its type on its start edge.
class AccentBarSnackyBuilder extends SnackyBuilder {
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

  /// The width of the bar on the start edge.
  final double accentWidth;

  const AccentBarSnackyBuilder({
    this.brightness,
    this.backgroundColorBuilder,
    this.iconColorBuilder,
    this.iconBuilder,
    this.textStyleBuilder,
    this.closeIconBuilder,
    this.disableInkwell = false,
    this.borderBuilder,
    this.accentWidth = 3,
    this.margin = const EdgeInsets.all(16),
    this.padding = const EdgeInsetsDirectional.fromSTEB(13, 16, 16, 16),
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
    final color =
        iconColorBuilder?.call(snacky) ?? palette.typeColor(snacky.type);
    final icon = iconBuilder != null
        ? iconBuilder!(snacky)
        : SnackyPalette.outlinedIcon(snacky.type);
    // The spacing of the Carbon toast notification: a 3 px bar and 13 px
    // padding (16 px together), 16 px around the texts of 14/18, a 20 px icon
    // with a 16 px gap, and a 48 px close button flush in the top end corner.
    return Container(
      decoration: BoxDecoration(
        color: backgroundColorBuilder?.call(snacky) ?? palette.surface,
        border:
            borderBuilder?.call(snacky) ?? Border.all(color: palette.border),
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: palette.isDark
                ? const Color(0x66000000)
                : const Color(0x33000000),
            offset: const Offset(0, 2),
            blurRadius: 6,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ColoredBox(color: color, child: SizedBox(width: accentWidth)),
              Expanded(
                child: SnackyContentRow(
                  cancelableSnacky: cancelableSnacky,
                  padding: padding,
                  leadingGap: 16,
                  textGap: 0,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  disableInkWell: disableInkwell,
                  leading:
                      icon == null ? null : Icon(icon, size: 20, color: color),
                  titleStyle: _textStyle(
                    snacky,
                    SnackyTextType.title,
                    TextStyle(
                      color: palette.foreground,
                      fontSize: 14,
                      height: 18 / 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitleStyle: _textStyle(
                    snacky,
                    SnackyTextType.subtitle,
                    TextStyle(
                      color: palette.foreground,
                      fontSize: 14,
                      height: 18 / 14,
                    ),
                  ),
                  closeButtonStyle: SnackyCloseButtonStyle(
                    icon: closeIconBuilder?.call(snacky) ?? Icons.close,
                    iconSize: 16,
                    size: const Size.square(48),
                    color: palette.foreground,
                    gap: 16,
                    padding: EdgeInsets.zero,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  TextStyle _textStyle(Snacky snacky, SnackyTextType type, TextStyle style) =>
      textStyleBuilder?.call(snacky, type) ?? style;
}
