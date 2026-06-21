import 'package:flutter_modular/flutter_modular.dart';
import 'package:focus_shield/app/modules/home/presentation/pages/home_page.dart';

class HomeModule extends Module {
  @override
  void binds(Injector i) {}

  @override
  void routes(RouteManager r) {
    r.child(Modular.initialRoute, child: (context) => const HomePage());
  }
}

