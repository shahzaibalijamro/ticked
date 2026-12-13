import 'package:get/get.dart';
import 'package:ticked/bindings/main_binding.dart';
import 'package:ticked/constants/routes.dart';
import 'package:ticked/views/auth/forgot_password_page.dart';
import 'package:ticked/views/auth/login_page.dart';
import 'package:ticked/views/auth/signup_page.dart';
import 'package:ticked/views/auth/splash_screen.dart';
import 'package:ticked/views/main_page.dart';

class AppPages {
  AppPages._();

  static const String initial = AppRoutes.splash;

  static final List<GetPage> routes = [
    GetPage(name: AppRoutes.login, page: () => const LoginScreen()),
    GetPage(name: AppRoutes.splash, page: () => const SplashScreen()),
    GetPage(name: AppRoutes.register, page: () => const SignUpScreen()),
    GetPage(
      name: AppRoutes.forgotPass,
      page: () => const ForgotPasswordScreen(),
    ),
    GetPage(
      name: AppRoutes.main,
      page: () => const MainScreen(),
      binding: MainBinding(),
      transition: Transition.fade,
      transitionDuration: const Duration(milliseconds: 400),
    ),
  ];
}
