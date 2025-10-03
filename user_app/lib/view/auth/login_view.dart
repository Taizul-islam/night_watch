import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:nightwatch/utils/extensions.dart';
import 'package:nightwatch/view/auth/widgets/input_email_widget.dart';
import 'package:nightwatch/view/auth/widgets/input_password_widget.dart';
import 'package:nightwatch/view/auth/widgets/social_button.dart';


import '../../../res/assets/image_assets.dart';
import '../../../res/colors/app_color.dart';
import '../../../res/routes/routes_name.dart';
import '../../../utils/utils.dart';
import '../../view_models/controller/login/login_view_model.dart';
import '../profile/change_password.dart';
import '../widget/common_button.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final loginVM=Get.put(LoginViewModel());
  @override
  void dispose() {
    Get.delete<LoginViewModel>();
    super.dispose();
  }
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
          leading: IconButton(
            onPressed: (){
              Navigator.pop(context);
            },
            icon: SvgPicture.asset(ImageAssets.arrowBackIcon),
          ),

        ),
        body: Padding(

          padding: EdgeInsets.symmetric(horizontal: getDeviceType()=="ipad"?ScreenUtil().screenWidth*0.31:24.w),
          child: SingleChildScrollView(
            child: Form(
              key: loginVM.signInFormKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                children: [
                  Utils.height(70.sp),
                  "Login".apply(fontWeight: FontWeight.w400, color: AppColor.primaryColor, fontSize: 28),
                  Utils.height(40.h),
                  Obx(()=>InputEmailWidget(
                    controller: loginVM.emailLoginController,
                    suffixIcon: loginVM.isLoginEmailTyping.isFalse?Icon(Icons.visibility_off,color: Colors.transparent,size: 20,): loginVM.isLoginEmailError.isTrue?SvgPicture.asset(ImageAssets.closeIcon,height: 20,width: 20,):
                    SvgPicture.asset(ImageAssets.checkedIcon,height: 20,width: 20,),
                    onChanged: (val){
                      loginVM.checkLoginErrorEmail(val);
                    },
                    label: "Email ",
                    hint: "Enter your email", textInputType: TextInputType.emailAddress,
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
                        fontWeight: FontWeight.w500, color: AppColor.primaryColor, fontSize:  getDeviceType()=="ipad"?16:11),
                  )),
                  Utils.height(62.h),


                  Obx(()=>CommonButton(onPressed:loginVM.enableLogin.isTrue? (){
                    loginVM.loginApi(context);
                    //Get.toNamed(RouteName.subscriptionView);
                  }:null, loading: loginVM.loadingLogin.value, btnName: "Sign in", btnColor: AppColor.primaryColor, elevation: 10, txtColor: AppColor.whiteColor,),),


                  Utils.height(33.h),
                  //
                  // Row(
                  //   children: [
                  //     Expanded(child: Divider(
                  //       height: 0.5,
                  //       color: AppColor.dark5Color,
                  //     )),
                  //     Utils.width(11.w),
                  //     "Or Continue with".apply(
                  //         fontWeight: FontWeight.w400, color: AppColor.dark5Color, fontSize: 12),
                  //     Utils.width(11.w),
                  //     Expanded(child: Divider(
                  //       height: 0.5,
                  //       color: AppColor.dark5Color,
                  //     )),
                  //   ],
                  // ),
                  // Utils.height(30.h),

                  // Platform.isAndroid?GetBuilder<LoginViewModel>(
                  //   builder: (control) {
                  //     return InkWell(
                  //       onTap: control.enabledGoogle.isTrue?(){
                  //         loginVM.signInWithGoogle(context);
                  //       }:null,
                  //         child:  SocialButton(name: "Google", iconName: ImageAssets.googleIcon, loading: control.loadingGoogle.value,));
                  //   }
                  // ):SizedBox(),
                  // Utils.height(15.h),
                  // Platform.isIOS?GetBuilder<LoginViewModel>(builder: (control){
                  //   if(control.loadingGoogle.value){
                  //     return Center(child: CircularProgressIndicator(),);
                  //   }else{
                  //     return apple.AppleSignInButton(
                  //         type: apple.ButtonType.signIn,
                  //         style: apple.ButtonStyle.black,
                  //         onPressed: (){
                  //           loginVM.signInWithApple(context);
                  //         });
                  //   }
                  // }):SizedBox(),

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
