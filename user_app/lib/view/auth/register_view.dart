import 'dart:developer';
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nightwatch/utils/extensions.dart';
import 'package:nightwatch/view/auth/privacy_page.dart';
import 'package:nightwatch/view/auth/terms_page.dart';
import 'package:nightwatch/view/auth/widgets/input_email_widget.dart';
import 'package:nightwatch/view/auth/widgets/input_password_widget.dart';
import 'package:nightwatch/view/auth/widgets/social_button.dart';
import '../../../res/assets/image_assets.dart';
import '../../../res/colors/app_color.dart';
import '../../../utils/utils.dart';
import '../../view_models/controller/login/login_view_model.dart';
import '../widget/common_button.dart';


class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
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
        body: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: getDeviceType()=="ipad"?ScreenUtil().screenWidth*0.31:24),
            child: Form(
              key: loginVM.signUpFormKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                children: [
                  Utils.height(10.h),
                  Center(child: "Register".apply(fontWeight: FontWeight.w400, color: AppColor.primaryColor, fontSize: 28),),
                  Utils.height(20.h),
                  GetBuilder<LoginViewModel>(
                      builder: (control) {
                        return SizedBox(
                          height: 100,
                          width: 100,
                          child: Stack(
                            children: [
                              Container(
                                height: 100,width: 100,
                                decoration:BoxDecoration(
                                    shape: BoxShape.circle,
                                    image:control.profileImage.path.isEmpty?const DecorationImage(image: AssetImage("assets/images/avater.png")):
                                    DecorationImage(image: FileImage(control.profileImage),fit: BoxFit.cover)
          
                                ),
                              ),
                              Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: GestureDetector(
                                      onTap: () async{
                                        control.checkPermission(1);
                                      },
                                      child: Image.asset("assets/images/camera.png",height: 30,width: 30,)
                                  )
                              )
                            ],
                          ),
                        );
                      }
                  ),
                  Utils.height(30.h),
                  Obx(()=>InputEmailWidget(
                    controller: loginVM.nameController,
                    suffixIcon: loginVM.isNameTyping.isFalse?Icon(Icons.visibility_off,color: Colors.transparent,size: 20,)
                        : loginVM.isNameError.isTrue?SvgPicture.asset(ImageAssets.closeIcon,height: 20,width: 20,):
                    SvgPicture.asset(ImageAssets.checkedIcon,height: 20,width: 20,),
                    onChanged: (val){
                      loginVM.checkNameError(val);
                    },
                    label: "Name ",
                    hint: "Enter your name", textInputType: TextInputType.name,
                  )),


                  Utils.height(37.h),

                  Obx(()=>InputEmailWidget(
                    controller: loginVM.emailSignUpController,
                    suffixIcon: loginVM.isSignUpEmailTyping.isFalse?Icon(Icons.visibility_off,color: Colors.transparent,size: 20,)
                        : loginVM.isSignUpEmailError.isTrue?SvgPicture.asset(ImageAssets.closeIcon,height: 20,width: 20,):
                    SvgPicture.asset(ImageAssets.checkedIcon,height: 20,width: 20,),
                    onChanged: (val){
                      loginVM.checkSignUpErrorEmail(val);
                    },
                    label: "Email ",
                    hint: "Enter your email", textInputType: TextInputType.emailAddress,
                  )),

                  Utils.height(37.h),
          
                  Obx(()=>InputPasswordWidget(
                    controller: loginVM.passwordSignUpController,
                    suffixIcon: GestureDetector(
                      onTap: (){
                        loginVM.changeSignUpPasswordVisibility();
                      },
                      child: loginVM.showSignUpOrHidePassword.isTrue?SvgPicture.asset(ImageAssets.eyeSlashIcon,height: 20,width: 20,):SvgPicture.asset(ImageAssets.eyeIcon,height: 20,width: 20,),
                    ),
                    onChanged: (val){
          
                    },
                    label: "Password",
                    hint: "Enter your password",
                    obscure: loginVM.showSignUpOrHidePassword.value,
                  )),
                  Utils.height(18.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 25,
                        width: 25,
                        child: Obx((){
                          return Checkbox(
                              value: loginVM.checked.value,
                              side: BorderSide.none,
                              activeColor: Colors.white,
                              fillColor: MaterialStatePropertyAll<Color>(
                                  loginVM.checked.value
                                      ? Colors.black
                                      : const Color(0xFFd9d9d9)),
                              onChanged: (val) {
                                loginVM.setSelectedCheckBox(val);
                              });
                        }),
                      ),
                      SizedBox(width: 10,),
                      Expanded(
                        child: Text.rich(
                            textAlign: TextAlign.start,
                            TextSpan(text: "", children: [
                              TextSpan(
                                  text: "I agree to the following ",
                                  style: GoogleFonts.plusJakartaSans(
                                      textStyle: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w400,
                                          color: AppColor.dark7Color))),
                              TextSpan(
                                  text: "Privacy Policy",
                                  style: GoogleFonts.plusJakartaSans(
                                      textStyle: TextStyle(
                                          fontSize: 14,
                                          decoration: TextDecoration.underline,
                                          fontWeight: FontWeight.w400,
                                          color: AppColor.primaryColor)),
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = () {
                        
                                      Get.to(PrivacyPage(url: "https://nightwatch268.online/privacy-policy/"));
                        
                        
                        
                                    }),
                              TextSpan(
                                text: " and ",
                                style: GoogleFonts.plusJakartaSans(
                                    textStyle: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w400,
                                        color: AppColor.primaryColor)),
                              ),
                              TextSpan(
                                  text: "Terms & Conditions.",
                                  style: GoogleFonts.plusJakartaSans(
                                      textStyle: TextStyle(
                                          fontSize: 14,
                                          decoration: TextDecoration.underline,
                                          fontWeight: FontWeight.w400,
                                          color: AppColor.primaryColor)),
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = () {
                                      Get.to(TermsPage(url: "https://nightwatch268.online/privacy-policy/"));
                        
                        
                                    }),

                            ])),
                      ),
                    ],
                  ),
                  Utils.height(35.h),
          
                  Obx(()=>CommonButton(onPressed:loginVM.enableSignUp.isTrue? (){
                    loginVM.registerApi(context);
                  }:null, loading: loginVM.loadingSignUp.value, btnName: "Sign up", btnColor: AppColor.primaryColor, elevation: 10, txtColor: AppColor.whiteColor,),),
          
                  Utils.height(33.h),
          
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
                  // Platform.isAndroid?Utils.height(30.h):SizedBox(),

                  // Platform.isAndroid?GetBuilder<LoginViewModel>(
                  //     builder: (control) {
                  //       return InkWell(
                  //           onTap: control.enabledGoogle.isTrue?(){
                  //             loginVM.signInWithGoogle(context);
                  //           }:null,
                  //           child:  SocialButton(name: "Google", iconName: ImageAssets.googleIcon, loading: control.loadingGoogle.value,));
                  //     }
                  // ):SizedBox(),
                  //Utils.height(15.h),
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
                  Utils.height(MediaQuery.of(context).viewInsets.bottom),
          
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
