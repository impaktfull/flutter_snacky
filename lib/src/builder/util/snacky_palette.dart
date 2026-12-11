// Flutter 3.47 deprecates the Material library in favour of the material_ui
// package. Snacky keeps it, so it needs no package and looks exactly the same.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:snacky/src/model/snacky_type.dart';

/// The colours the newer builders share, for a light and a dark screen.
class SnackyPalette {
  final Brightness brightness;

  const SnackyPalette(this.brightness);

  /// The brightness of [brightness] or, when it is null, of the Material
  /// theme of [context].
  factory SnackyPalette.of(BuildContext context, Brightness? brightness) =>
      SnackyPalette(brightness ?? Theme.of(context).brightness);

  bool get isDark => brightness == Brightness.dark;

  Color get surface =>
      isDark ? const Color(0xFF18181B) : const Color(0xFFFFFFFF);

  Color get border =>
      isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7);

  Color get foreground =>
      isDark ? const Color(0xFFFAFAFA) : const Color(0xFF09090B);

  Color get mutedForeground =>
      isDark ? const Color(0xFFA1A1AA) : const Color(0xFF71717A);

  Color get shadow =>
      isDark ? const Color(0x66000000) : const Color(0x1A000000);

  /// The colour of [type]: a darker shade on a light screen, a lighter one on
  /// a dark screen, so it stays readable.
  Color typeColor(SnackyType type) {
    switch (type) {
      case SnackyType.success:
        return isDark ? const Color(0xFF4ADE80) : const Color(0xFF16A34A);
      case SnackyType.error:
        return isDark ? const Color(0xFFF87171) : const Color(0xFFDC2626);
      case SnackyType.warning:
        return isDark ? const Color(0xFFFBBF24) : const Color(0xFFD97706);
      case SnackyType.info:
        return isDark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB);
      case SnackyType.branded:
        return isDark ? const Color(0xFFA594F9) : const Color(0xFF7D64F2);
    }
  }

  /// A filled icon for [type].
  static IconData filledIcon(SnackyType type) {
    switch (type) {
      case SnackyType.success:
        return Icons.check_circle;
      case SnackyType.error:
        return Icons.error;
      case SnackyType.warning:
        return Icons.warning_rounded;
      case SnackyType.info:
        return Icons.info;
      case SnackyType.branded:
        return Icons.auto_awesome;
    }
  }

  /// An outlined icon for [type].
  static IconData outlinedIcon(SnackyType type) {
    switch (type) {
      case SnackyType.success:
        return Icons.check_circle_outline;
      case SnackyType.error:
        return Icons.error_outline;
      case SnackyType.warning:
        return Icons.warning_amber_rounded;
      case SnackyType.info:
        return Icons.info_outline;
      case SnackyType.branded:
        return Icons.auto_awesome_outlined;
    }
  }
}
