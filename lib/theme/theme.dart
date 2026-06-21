import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:focus_shield/models/theme/theme_data.dart';
import 'package:focus_shield/theme/colors.dart';

class CustomTheme {
  Color colorStatus1;
  Color colorStatus2;

  CustomTheme({required this.colorStatus1, required this.colorStatus2});

  factory CustomTheme.dark() {
    return CustomTheme(colorStatus1: Colors.red, colorStatus2: Colors.blue);
  }

  factory CustomTheme.light() {
    return CustomTheme(
        colorStatus1: AppColors.whiteColor, colorStatus2: Colors.green);
  }

  static CustomTheme? getCusTheme(AppThemeMode themeMode) {
    switch (themeMode) {
      case AppThemeMode.dark:
        return CustomTheme.dark();
      case AppThemeMode.light:
        return CustomTheme.light();
      case AppThemeMode.system:
        return null;
    }
  }
}

ThemeData lightThemeData(BuildContext context) {
  final dmSansTextTheme = GoogleFonts.dmSansTextTheme(
    textTheme(screenHeight: MediaQuery.of(context).size.height),
  );
  
  return ThemeData.light().copyWith(
    brightness: Brightness.light,
    primaryColor: AppColors.primaryColor,
    scaffoldBackgroundColor: AppColors.pageBackgroundLight,
    colorScheme: const ColorScheme.light(
        surface: AppColors.whiteColor, secondary: Colors.redAccent),
    bottomAppBarTheme: const BottomAppBarThemeData(color: AppColors.whiteColor),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.whiteColor,
      surfaceTintColor: AppColors.whiteColor,
      centerTitle: false,
      titleTextStyle: GoogleFonts.dmSans(
        color: AppColors.textPrimaryLight,
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
      iconTheme: IconThemeData(color: AppColors.textPrimaryLight),
    ),
    textTheme: dmSansTextTheme,
    scrollbarTheme: ScrollbarThemeData(
      thumbColor: WidgetStateProperty.all(AppColors.primaryColor),
    ),
  );
}

ThemeData darkThemeData(BuildContext context) {
  final dmSansTextThemeDark = GoogleFonts.dmSansTextTheme(
    textThemeDark(screenHeight: MediaQuery.of(context).size.height),
  );

  return ThemeData.dark().copyWith(
    brightness: Brightness.dark,
    primaryColor: AppColors.primaryColor,
    scaffoldBackgroundColor: AppColors.pageBackgroundDark,
    colorScheme: const ColorScheme.dark(
        surface: AppColors.whiteColor, secondary: Colors.redAccent),
    bottomAppBarTheme: const BottomAppBarThemeData(color: AppColors.whiteColor),
    appBarTheme: AppBarTheme(
      backgroundColor: Color(0xFF312d4b),
      surfaceTintColor: Color(0xFF312d4b),
      titleTextStyle: GoogleFonts.dmSans(
        color: AppColors.textPrimaryDark,
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
      iconTheme: IconThemeData(color: AppColors.textPrimaryDark),
    ),
    textTheme: dmSansTextThemeDark,
    scrollbarTheme: ScrollbarThemeData(
      thumbColor: WidgetStateProperty.all(AppColors.primaryColor),
    ),
  );
}

TextTheme _buildTextTheme({
  required double screenHeight,
  required Color primaryColor,
}) {
  double displayLarge, displayMedium, displaySmall;
  double headlineLarge, headlineMedium, headlineSmall;
  double titleLarge, titleMedium;
  double bodyLarge, bodyMedium, bodySmall;
  double labelLarge, labelMedium, labelSmall;

  if (screenHeight <= 640) {
    displayLarge = 24; displayMedium = 20; displaySmall = 16;
    headlineLarge = 15; headlineMedium = 13; headlineSmall = 11;
    titleLarge = 13; titleMedium = 12;
    bodyLarge = 13; bodyMedium = 11; bodySmall = 10;
    labelLarge = 12; labelMedium = 11; labelSmall = 10;
  } else if (screenHeight <= 732) {
    displayLarge = 26; displayMedium = 22; displaySmall = 18;
    headlineLarge = 16; headlineMedium = 14; headlineSmall = 12;
    titleLarge = 14; titleMedium = 13;
    bodyLarge = 14; bodyMedium = 12; bodySmall = 10;
    labelLarge = 13; labelMedium = 12; labelSmall = 10;
  } else {
    displayLarge = 28; displayMedium = 24; displaySmall = 20;
    headlineLarge = 18; headlineMedium = 16; headlineSmall = 14;
    titleLarge = 15; titleMedium = 14;
    bodyLarge = 14; bodyMedium = 13; bodySmall = 11;
    labelLarge = 13; labelMedium = 12; labelSmall = 10;
  }

  TextStyle t(double size, FontWeight weight, {double? height}) => TextStyle(
    fontSize: size,
    fontWeight: weight,
    color: primaryColor,
    height: height ?? 1.4,
  );

  return TextTheme(
    displayLarge:  t(displayLarge,  FontWeight.w700),
    displayMedium: t(displayMedium, FontWeight.w700),
    displaySmall:  t(displaySmall,  FontWeight.w600),
    headlineLarge:  t(headlineLarge,  FontWeight.w600),
    headlineMedium: t(headlineMedium, FontWeight.w600),
    headlineSmall:  t(headlineSmall,  FontWeight.w600),
    titleLarge:  t(titleLarge,  FontWeight.w600),
    titleMedium: t(titleMedium, FontWeight.w500),
    titleSmall:  t(bodySmall,   FontWeight.w500),
    bodyLarge:  t(bodyLarge,  FontWeight.w400, height: 1.5),
    bodyMedium: t(bodyMedium, FontWeight.w400, height: 1.5),
    bodySmall:  t(bodySmall,  FontWeight.w400),
    labelLarge:  t(labelLarge,  FontWeight.w500),
    labelMedium: t(labelMedium, FontWeight.w500),
    labelSmall:  t(labelSmall,  FontWeight.w500),
  );
}

TextTheme textTheme({required double screenHeight}) => _buildTextTheme(
  screenHeight: screenHeight,
  primaryColor: AppColors.textColorPrimary,
);

TextTheme textThemeDark({required double screenHeight}) => _buildTextTheme(
  screenHeight: screenHeight,
  primaryColor: AppColors.textColorPrimary,
);

