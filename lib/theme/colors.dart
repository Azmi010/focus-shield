import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:focus_shield/theme/theme_controller.dart';
import 'package:focus_shield/tool/common.dart';

class AppColors {
  AppColors._();

  static const Color primaryColor     = Color(0xFF6285F6);
  static const Color primaryLight     = Color(0xFF8BA4F9);
  static const Color primaryDark      = Color(0xFF4A6AF0);
  static const Color primarySurfaceLg   = Color(0xFFEEF2FF);
  static const Color primarySurfaceDk = Color(0xFF1A2040);

  static Color get primarySurface =>
      isThemeLight ? primarySurfaceLg : primarySurfaceDk;

  // Gradient
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF6285F6), Color(0xFF4A6AF0)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Gradient subtle
  static const LinearGradient subtleGradient = LinearGradient(
    colors: [Color(0xFFEEF2FF), Color(0xFFF5F0FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient subtleGradientDark = LinearGradient(
    colors: [Color(0xFF1A2040), Color(0xFF1E1830)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient get subtleGradientColor =>
      isThemeLight ? subtleGradient : subtleGradientDark;

  // BACKGROUND
  static const Color pageBackgroundLight = Color(0xFFF7F8FC);
  static const Color pageBackgroundDark  = Color(0xFF0D0F18);

  static Color get pageBackground =>
      isThemeLight ? pageBackgroundLight : pageBackgroundDark;

  // CARD
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color cardDark  = Color(0xFF141720);

  static Color get cardColors =>
      isThemeLight ? cardLight : cardDark;

  // Card elevated
  static const Color cardElevatedLight = Color(0xFFF0F2FA);
  static const Color cardElevatedDark  = Color(0xFF1C1F2E);

  static Color get cardElevated =>
      isThemeLight ? cardElevatedLight : cardElevatedDark;

  // BORDER
  static const Color borderLight = Color(0xFFE8EAF2);
  static const Color borderDark  = Color(0xFF252836);

  static Color get borderColor =>
      isThemeLight ? borderLight : borderDark;

  // Border focus
  static Color get borderFocus => primaryColor.withAlpha(150);

  // SHADOW
  static const Color shadowLight = Color(0x126285F6);
  static const Color shadowDark  = Color(0x40000000);

  static Color get shadowColor =>
      isThemeLight ? shadowLight : shadowDark;

  // Shadow untuk card elevated
  static List<BoxShadow> get cardShadow => isThemeLight
      ? [
          BoxShadow(
            color: const Color(0x0D6285F6),
            blurRadius: 24,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: const Color(0x08000000),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ]
      : [
          BoxShadow(
            color: const Color(0x33000000),
            blurRadius: 24,
            offset: const Offset(0, 4),
          ),
        ];

  // File type colors
  static const Color wordColor  = Color(0xFF2B579A);
  static const Color excelColor = Color(0xFF217346);
  static const Color pptColor   = Color(0xFFD04727);
  static const Color pdfColor   = Color(0xFFD32F2F);
  static const Color imageColor = Color(0xFF6285F6);

  // Surface per file type
  static const Color wordSurface  = Color(0x142B579A);
  static const Color excelSurface = Color(0x14217346);
  static const Color pptSurface   = Color(0x14D04727);
  static const Color pdfSurface   = Color(0x14D32F2F);

  // TEXT
  static const Color textPrimaryLight = Color(0xFF0F1523);
  static const Color textPrimaryDark  = Color(0xFFECEEF6);

  static Color get textColorPrimary =>
      isThemeLight ? textPrimaryLight : textPrimaryDark;

  // Secondary
  static const Color textSecondaryLight = Color(0xFF5C6480);
  static const Color textSecondaryDark  = Color(0xFF8B91A8);

  static Color get textColorSecondary =>
      isThemeLight ? textSecondaryLight : textSecondaryDark;

  // Tertiary/placeholder
  static const Color textGreyLight = Color(0xFFABB0C4);
  static const Color textGreyDark  = Color(0xFF565D78);

  static Color get textColorGrey =>
      isThemeLight ? textGreyLight : textGreyDark;

  // INPUT
  static const Color inputLight = Color(0xFFF0F2FA);
  static const Color inputDark  = Color(0xFF181B28);

  static Color get textFieldBackground =>
      isThemeLight ? inputLight : inputDark;

  // STATUS
  static const Color errorColor   = Color(0xFFEF4444);
  static const Color warningColor = Color(0xFFF59E0B);
  static const Color successColor = Color(0xFF10B981);
  static const Color infoColor    = Color(0xFF6285F6);
  static const Color disabledColor = Color(0xFFB0B7CC);
  static const Color undanganColor = Color.fromARGB(255, 230, 109, 213);
  static const Color suratColor    = Color.fromARGB(255, 46, 151, 153);

  // Status surface
  static const Color errorSurface   = Color(0xFFFEF2F2);
  static const Color warningSurface = Color(0xFFFFFBEB);
  static const Color successSurface = Color(0xFFECFDF5);

  // MISC
  static const Color switchActiveColor   = primaryColor;
  static const Color switchInactiveColor = Color(0xFFD1D5E8);

  static const Color whiteColor = Color(0xFFFFFFFF);
  static const Color blackColor = Color(0xFF000000);

  // THEME CHECK
  static bool get isThemeLight {
    try {
      final themeController = Modular.get<ThemeController>();
      if (themeController.value == ThemeMode.system) {
        final context = Common.navigatorKey.currentContext;
        if (context != null) {
          final brightness = MediaQuery.of(context).platformBrightness;
          return brightness == Brightness.light;
        }
        final brightness = WidgetsBinding.instance.platformDispatcher.platformBrightness;
        return brightness == Brightness.light;
      }
      return themeController.value == ThemeMode.light;
    } catch (_) {
      try {
        final context = Common.navigatorKey.currentContext;
        if (context == null) return false;
        final brightness = MediaQuery.of(context).platformBrightness;
        return brightness == Brightness.light;
      } catch (_) {
        return false;
      }
    }
  }
}
