import 'package:flutter/material.dart';

/// App-wide UI state: theme and the selected NavigationBar tab.
class AppState extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.dark;
  int _navIndex = 0;

  ThemeMode get themeMode => _themeMode;
  int get navIndex => _navIndex;

  void toggleThemeMode() {
    _themeMode =
        _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  void setNavIndex(int index) {
    if (_navIndex == index) return;
    _navIndex = index;
    notifyListeners();
  }
}
