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

/// A snacky in the style of the snackbar of
/// [Material 3](https://m3.material.io/components/snackbar): the inverse
/// surface of the `ColorScheme` of the app, so it follows its Material theme,
/// with an icon in the colour of its type.
class MaterialSnackyBuilder extends SnackyBuilder {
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

  const MaterialSnackyBuilder({
    this.brightness,
    this.backgroundColorBuilder,
    this.iconColorBuilder,
    this.iconBuilder,
    this.textStyleBuilder,
    this.closeIconBuilder,
    this.disableInkwell = false,
    this.margin = const EdgeInsets.all(16),
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    this.borderRadius = const BorderRadius.all(Radius.circular(4)),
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
    final colorScheme = Theme.of(context).colorScheme;
    final background =
        backgroundColorBuilder?.call(snacky) ?? colorScheme.inverseSurface;
    final foreground = colorScheme.onInverseSurface;
    // The inverse surface is dark on a light screen: the type colours of a
    // dark screen read best on it, and the other way around.
    final palette = SnackyPalette(
      brightness ?? ThemeData.estimateBrightnessForColor(background),
    );
    final icon = iconBuilder != null
        ? iconBuilder!(snacky)
        : SnackyPalette.filledIcon(snacky.type);
    // The spacing of the Material 3 snackbar: 14 px above and below lines of
    // 14/20 (48 px for one line, 68 px for two), 16 px at the start and a
    // 48 px close button at the end.
    return Container(
      decoration: BoxDecoration(
        color: background,
        borderRadius: borderRadius,
        boxShadow: kElevationToShadow[6],
      ),
      child: SnackyContentRow(
        cancelableSnacky: cancelableSnacky,
        padding: padding,
        leadingGap: 12,
        textGap: 0,
        disableInkWell: disableInkwell,
        leading: icon == null
            ? null
            : Icon(
                icon,
                size: 20,
                color: iconColorBuilder?.call(snacky) ??
                    palette.typeColor(snacky.type),
              ),
        titleStyle: _textStyle(
          snacky,
          SnackyTextType.title,
          TextStyle(
            color: foreground,
            fontSize: 14,
            height: 20 / 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitleStyle: _textStyle(
          snacky,
          SnackyTextType.subtitle,
          TextStyle(
            color: foreground.withAlpha(0xCC),
            fontSize: 14,
            height: 20 / 14,
          ),
        ),
        closeButtonStyle: SnackyCloseButtonStyle(
          icon: closeIconBuilder?.call(snacky) ?? Icons.close,
          iconSize: 24,
          size: const Size.square(48),
          color: foreground,
          gap: 0,
          padding: const EdgeInsets.symmetric(horizontal: 16 / 12),
        ),
      ),
    );
  }

  TextStyle _textStyle(Snacky snacky, SnackyTextType type, TextStyle style) =>
      textStyleBuilder?.call(snacky, type) ?? style;
}
