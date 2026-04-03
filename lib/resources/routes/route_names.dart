
import 'package:cetms_scanner/resources/routes/routes.dart';
import 'package:get/get_navigation/src/routes/get_route.dart';
import 'package:get/get_navigation/src/routes/transitions_type.dart';

import '../../views/dashboard.dart';
import '../../views/login_page.dart';
import '../../views/splash_screen.dart';

class AppRoutes {
  static appRoutes() => [
    GetPage(
        name: RouteNames.splashScreen,
        page: () => const ScreenSplash(),
        transitionDuration: const Duration(milliseconds: 250),
        transition: Transition.leftToRight),
    GetPage(
      name: RouteNames.loginView,
      page: () =>  ScreenLogin(),
      // transitionDuration: const Duration(milliseconds: 250),
      // transition: Transition.leftToRight
    ),
    GetPage(
        name: RouteNames.dashboardView,
        page: () => const ScreenDashboard(),
        transitionDuration: const Duration(milliseconds: 250),
        transition: Transition.leftToRight),

  ];
}
