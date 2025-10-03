import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nightwatchadmin/utils/extensions.dart';
import 'package:nightwatchadmin/view/auth/register_view.dart';
import 'package:nightwatchadmin/view/auth/widgets/input_email_widget.dart';
import 'package:nightwatchadmin/view/auth/widgets/input_password_widget.dart';
import 'package:nightwatchadmin/view/auth/widgets/social_button.dart';
import 'package:nightwatchadmin/view/profile/change_password.dart';
import 'package:nightwatchadmin/view/reset/forget_password.dart';

import '../../../res/assets/image_assets.dart';
import '../../../res/colors/app_color.dart';
import '../../../utils/utils.dart';
import '../../view_models/controller/login/login_view_model.dart';
import '../widget/common_button.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final loginVM=Get.put(LoginViewModel());
  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion(
      value: const SystemUiOverlayStyle(
          statusBarColor: Colors.white,
          statusBarBrightness: Brightness.light,
          systemNavigationBarColor: AppColor.whiteColor,
          statusBarIconBrightness: Brightness.dark
      ),
      child: Scaffold(
        backgroundColor: AppColor.whiteColor,
        appBar: AppBar(
          backgroundColor: AppColor.whiteColor,
          surfaceTintColor: AppColor.whiteColor,
          automaticallyImplyLeading: false,

        ),
        body: Padding(

          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: SingleChildScrollView(
            child: Form(
              key: loginVM.signInFormKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                children: [
                  Utils.height(70.sp),
                  "Login".apply(fontWeight: FontWeight.w400, color: AppColor.primaryColor, fontSize: getDeviceType()=="ipad"?40:28.sp),
                  Utils.height(40.h),
                  Obx(()=>InputEmailWidget(
                    controller: loginVM.emailLoginController,
                    suffixIcon: loginVM.isLoginEmailTyping.isFalse?Icon(Icons.visibility_off,color: Colors.transparent,size: 20,): loginVM.isLoginEmailError.isTrue?SvgPicture.asset(ImageAssets.closeIcon,height: 20,width: 20,):
                    SvgPicture.asset(ImageAssets.checkedIcon,height: 20,width: 20,),
                    onChanged: (val){
                      loginVM.checkLoginErrorEmail(val);
                    },
                    label: "Email ",
                    hint: "Enter your email", textInputType: TextInputType.emailAddress, readOnly: false,
                  )),
                  Utils.height(35.h),
                  Obx(()=>InputPasswordWidget(
                    controller: loginVM.passwordLoginController,
                    suffixIcon: GestureDetector(
                      onTap: (){
                        loginVM.changePasswordVisibility();
                      },
                      child: loginVM.showLoginOrHidePassword.isTrue?SvgPicture.asset(ImageAssets.eyeSlashIcon,height: 20,width: 20,):SvgPicture.asset(ImageAssets.eyeIcon,height: 20,width: 20,),
                    ),
                    onChanged: (val){

                    },
                    label: "Password",
                    hint: "Enter your password",
                    obscure: loginVM.showLoginOrHidePassword.value,
                  )),

                  Utils.height(15.h),
                  Align(alignment: Alignment.centerRight,child: InkWell(
                    onTap: (){
                      Get.to(ChangePassword());
                    },
                    child: "Forgot your password?".apply(
                        fontWeight: FontWeight.w500, color: AppColor.primaryColor, fontSize: getDeviceType()=="ipad"?18:11.sp),
                  )),
                  Utils.height(62.h),


                  GetBuilder<LoginViewModel>(
                    builder: (control) {
                      return CommonButton(onPressed:control.enableLogin.isTrue? (){
                        control.loginApi();
                      }:null, loading: loginVM.loadingLogin.value, btnName: "Sign in", btnColor: AppColor.primaryColor, elevation: 10, txtColor: AppColor.whiteColor,);
                    }
                  ),


                  Utils.height(20.h),
                  Text.rich(TextSpan(text: "", children: [
                    TextSpan(
                        text: "Don't have an account? ",
                        style: GoogleFonts.roboto(textStyle:TextStyle(
                            fontSize: getDeviceType()=="ipad"?20:13.sp,
                            color: Color(0xFF061c33)) )),
                    TextSpan(
                        text: "Sign Up ",
                        style: GoogleFonts.roboto(textStyle:TextStyle(
                            fontSize: getDeviceType()=="ipad"?20:13.sp,
                            color: Color(0xFF0143e5)) ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () => Get.off(RegisterView(),transition: Transition.fade)
                    ),
                    TextSpan(text: "Now!",style: GoogleFonts.roboto(textStyle:TextStyle(
                        fontSize: getDeviceType()=="ipad"?20:13.sp,
                        color: Color(0xFF061c33)) )),

                  ])),



                  Utils.width(20.w),
                  Utils.height(30.h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
