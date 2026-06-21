import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_dropdown_alert/dropdown_alert.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:focus_shield/theme/theme.dart';
import 'package:focus_shield/theme/theme_controller.dart';
import 'package:focus_shield/tool/common.dart';

class AppWidget extends StatefulWidget {
  const AppWidget({super.key});

  @override
  State<AppWidget> createState() => _AppWidgetState();
}

class _AppWidgetState extends State<AppWidget> {
  @override
  Widget build(BuildContext context) {
    final themeController = Modular.get<ThemeController>();

    return ListenableBuilder(
      listenable: themeController,
      builder: (context, _) {
        return MaterialApp.router(
          key: Common.navigatorKey,
          debugShowCheckedModeBanner: false,
          title: 'Focus Shield',
          theme: lightThemeData(context),
          darkTheme: darkThemeData(context),
          themeMode: themeController.value,
          builder: (context, child) => SafeArea(
            child: Stack(
              alignment: Alignment.center,
              children: [
                child!,
                const DropdownAlert(),
              ],
            ),
          ),
          routerDelegate: Modular.routerDelegate,
          routeInformationParser: Modular.routeInformationParser,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            FormBuilderLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('id'),
            Locale('en'),
          ],
        );
      },
    );
  }
}
