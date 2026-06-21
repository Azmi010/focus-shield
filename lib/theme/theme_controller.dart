import 'package:flutter/material.dart';

class ThemeController extends ValueNotifier<ThemeMode> {
  ThemeController() : super(ThemeMode.system);

  void toggleTheme() {
    if (value == ThemeMode.system) {
      final brightness = WidgetsBinding.instance.platformDispatcher.platformBrightness;
      value = brightness == Brightness.light ? ThemeMode.dark : ThemeMode.light;
    } else {
      value = value == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    }
  }

  bool get isThemeLight {
    if (value == ThemeMode.system) {
      final brightness = WidgetsBinding.instance.platformDispatcher.platformBrightness;
      return brightness == Brightness.light;
    }
    return value == ThemeMode.light;
  }
}
