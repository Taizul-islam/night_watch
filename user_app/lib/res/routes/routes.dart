

import 'package:get/get.dart';
import 'package:nightwatch/res/routes/routes_name.dart';
import 'package:nightwatch/view/auth/register_view.dart';
import 'package:nightwatch/view/intro/intro_view.dart';
import 'package:nightwatch/view/main/main_view.dart';
import 'package:nightwatch/view/subscription/subscription.dart';

import '../../view/auth/login_view.dart';
import '../../view/faq/faq_view.dart';
import '../../view/home/home_view.dart';
import '../../view/profile/edit_profile_view.dart';
import '../../view/reset/forget_password.dart';
import '../../view/reset/reset_password.dart';
import '../../view/reset/success_password.dart';
import '../../view/reset/success_reset.dart';
import '../../view/splash_screen.dart';

class AppRoutes {

  static appRoutes() => [
    GetPage(
      name: RouteName.splashScreen,
      page: () => SplashScreen() ,
      transitionDuration: Duration(milliseconds: 250),
      transition: Transition.leftToRightWithFade ,
    ) ,
    GetPage(
      name: RouteName.loginView,
      page: () => LoginView() ,
      transitionDuration: Duration(milliseconds: 300),
      transition: Transition.rightToLeft ,
    ) ,
    GetPage(
      name: RouteName.homeView,
      page: () => HomeView() ,
      transitionDuration: Duration(milliseconds: 250),
      transition: Transition.leftToRightWithFade ,
    ) ,
    GetPage(
      name: RouteName.introView,
      page: () => IntroView() ,
      transitionDuration: Duration(milliseconds: 250),
      transition: Transition.fadeIn,
    ) ,
    GetPage(
      name: RouteName.forgetPasswordView,
      page: () => ForgetPassword() ,
      transitionDuration: Duration(milliseconds: 250),
      transition: Transition.rightToLeft ,
    ) ,
    GetPage(
      name: RouteName.registerView,
      page: () => RegisterView() ,
      transitionDuration: Duration(milliseconds: 300),
      transition: Transition.rightToLeft ,
    ) ,
    GetPage(
      name: RouteName.successResetView,
      page: () => SuccessReset() ,
      transitionDuration: Duration(milliseconds: 250),
      transition: Transition.rightToLeft ,
    ) ,
    GetPage(
      name: RouteName.resetPasswordView,
      page: () => ResetPassword() ,
      transitionDuration: Duration(milliseconds: 250),
      transition: Transition.rightToLeft ,
    ) ,
    GetPage(
      name: RouteName.successPasswordView,
      page: () => SuccessPassword() ,
      transitionDuration: Duration(milliseconds: 250),
      transition: Transition.rightToLeft ,
    ) ,
    GetPage(
      name: RouteName.mainView,
      page: () => MainView() ,
      transitionDuration: Duration(milliseconds: 250),
      transition: Transition.fadeIn ,
    ) ,
    GetPage(
      name: RouteName.editProfileView,
      page: () => EditProfileView() ,
      transitionDuration: Duration(milliseconds: 250),
      transition: Transition.rightToLeft ,
    ) ,
    GetPage(
      name: RouteName.faqView,
      page: () => FAQView() ,
      transitionDuration: Duration(milliseconds: 250),
      transition: Transition.rightToLeft ,
    ) ,
  ];

}