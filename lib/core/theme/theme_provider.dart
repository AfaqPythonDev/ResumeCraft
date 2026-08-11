import 'package:flutter/material.dart';
import '../../data/local/hive_boxes.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = HiveBoxes.getThemeMode();

  ThemeMode get themeMode => _themeMode;

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    HiveBoxes.saveThemeMode(mode);
    notifyListeners();
  }
}
