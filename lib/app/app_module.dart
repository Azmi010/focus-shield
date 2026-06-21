import 'package:flutter_modular/flutter_modular.dart';
import 'package:focus_shield/app/modules/home/home_module.dart';
import 'package:focus_shield/app/pages/splash/splash_screen.dart';
import 'package:focus_shield/theme/theme_controller.dart';

class AppModule extends Module {
  @override
  List<Module> get imports => [
    HomeModule(),
  ];

  @override
  void binds(Injector i) {
    i.addSingleton<ThemeController>(ThemeController.new);
  }

  @override
  void routes(RouteManager r) {
    r.child(Modular.initialRoute, child: (context) => const SplashScreen());
    r.module('/home', module: HomeModule());
  }
}
