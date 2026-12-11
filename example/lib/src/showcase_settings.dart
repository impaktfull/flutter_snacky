import 'package:flutter/foundation.dart';
import 'package:impaktfull_ui/impaktfull_ui.dart';
import 'package:snacky_example/src/style/snacky_style.dart';

/// The choices that apply to the whole showcase: the look of every snacky and
/// light or dark.
class ShowcaseSettings extends ChangeNotifier {
  static final instance = ShowcaseSettings();

  SnackyStyle _style = SnackyStyle.simple;
  ImpaktfullUiThemeMode _themeMode = ImpaktfullUiThemeMode.system;

  /// The [SnackyStyle] every snacky of the showcase is shown with.
  SnackyStyle get style => _style;

  ImpaktfullUiThemeMode get themeMode => _themeMode;

  set style(SnackyStyle value) {
    if (_style == value) return;
    _style = value;
    notifyListeners();
  }

  set themeMode(ImpaktfullUiThemeMode value) {
    if (_themeMode == value) return;
    _themeMode = value;
    notifyListeners();
  }
}
