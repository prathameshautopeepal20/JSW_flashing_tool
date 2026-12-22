import 'package:get/get.dart';

import '../modules/login/login_controller.dart';
import '../modules/splash/splash_view.dart';
import '../modules/login/login_view.dart';
import '../modules/main/main_controller.dart';
import '../modules/main/main_view.dart';

class AppRoutes {
  AppRoutes._();
    static const String splash = '/splash';
  static const String login = '/login';
  static const String main = '/main';
}

class AppPages {
  AppPages._();

  static final List<GetPage> pages = [
     GetPage(name: AppRoutes.splash, page: () => const SplashView()),

    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
      binding: BindingsBuilder(() => Get.lazyPut(() => LoginController())),
    ),
    GetPage(
      name: AppRoutes.main,
      page: () => const MainView(),
            // permanent: Get.offAllNamed() from the login page must not delete it
      // while the main page is opening. It is deleted on logout instead.
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<MainController>()) {
          Get.put(MainController(), permanent: true);
        }
      }),
    ),
  ];
}
