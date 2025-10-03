import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nightwatchadmin/utils/extensions.dart';
import 'package:nightwatchadmin/view/auth/login_view.dart';
import 'package:nightwatchadmin/view/auth/widgets/input_email_widget.dart';
import 'package:nightwatchadmin/view/auth/widgets/input_password_widget.dart';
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
        body: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Form(
              key: loginVM.signUpFormKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                children: [
                  Utils.height(20.h),
                  Center(child: "Create Account".apply(fontWeight: FontWeight.w400, color: AppColor.primaryColor, fontSize: getDeviceType()=="ipad"?40:28.sp),),
                  Utils.height(40.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [

                      Row(
                        children: [
                          GetBuilder<LoginViewModel>(
                            builder: (control) {
                              return Checkbox(
                                value: control.forWhat.value==2,
                                onChanged: (value) {
                                  control.setForWhat(2);
                                },
                              );
                            }
                          ),
                          const Text("Security",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold),),
                        ],
                      ),


                      Row(
                        children: [
                          GetBuilder<LoginViewModel>(
                              builder: (control) {
                                return Checkbox(
                                  value: control.forWhat.value==1,
                                  onChanged: (value) {
                                    control.setForWhat(1);
                                  },
                                );
                              }
                          ),
                          const Text("Admin",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold),),

                        ],
                      ),

                    ],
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
                    hint: "Enter your name", textInputType: TextInputType.name, readOnly: false,
                  )),
                  Utils.height(15.h),
                  Obx(()=>InputEmailWidget(
                    controller: loginVM.emailSignUpController,
                    suffixIcon: loginVM.isSignUpEmailTyping.isFalse?Icon(Icons.visibility_off,color: Colors.transparent,size: 20,)
                        : loginVM.isSignUpEmailError.isTrue?SvgPicture.asset(ImageAssets.closeIcon,height: 20,width: 20,):
                    SvgPicture.asset(ImageAssets.checkedIcon,height: 20,width: 20,),
                    onChanged: (val){
                      loginVM.checkSignUpErrorEmail(val);
                    },
                    label: "Email ",
                    hint: "Enter your email", textInputType: TextInputType.emailAddress, readOnly: false,
                  )),
                  Utils.height(15.h),
          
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
                  Utils.height(15.h),

                  Obx(()=>InputEmailWidget(
                    controller: loginVM.phoneController,
                    suffixIcon: loginVM.isPhoneTyping.isFalse?Icon(Icons.visibility_off,color: Colors.transparent,size: 20,)
                        : loginVM.isPhoneError.isTrue?SvgPicture.asset(ImageAssets.closeIcon,height: 20,width: 20,):
                    SvgPicture.asset(ImageAssets.checkedIcon,height: 20,width: 20,),
                    onChanged: (val){
                      loginVM.checkPhoneError(val);
                    },
                    label: "Phone ",
                    hint: "Enter your phone number", textInputType: TextInputType.phone, readOnly: false,
                  )),
                  Utils.height(15.h),

                  const SizedBox(height: 40,),
                  GetBuilder<LoginViewModel>(
                    builder: (control) {
                      return CommonButton(onPressed:control.enableSignUp.isTrue ?(){
                        loginVM.registerApi(context);
                      }:null, loading: loginVM.loadingSignUp.value, btnName: "Sign up", btnColor: AppColor.primaryColor, elevation: 10, txtColor: AppColor.whiteColor,);
                    }
                  ),

                  Utils.height(20.h),
                  Text.rich(TextSpan(text: "", children: [
                    TextSpan(
                        text: "Already have an account? ",
                        style: GoogleFonts.roboto(textStyle:TextStyle(
                            fontSize: getDeviceType()=="ipad"?20:13.sp,
                            color: Color(0xFF061c33)) )),
                    TextSpan(
                        text: "Sign in ",
                        style: GoogleFonts.roboto(textStyle:TextStyle(
                            fontSize: getDeviceType()=="ipad"?20:13.sp,
                            color: Color(0xFF0143e5)) ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () => Get.off(LoginView(),transition: Transition.fade)
                    ),
                    TextSpan(text: "Now!",style: GoogleFonts.roboto(textStyle:TextStyle(
                        fontSize: getDeviceType()=="ipad"?20:13.sp,
                        color: Color(0xFF061c33)) )),

                  ])),







                  Utils.height(33.h),
          
          
                  Text.rich(
                      textAlign: TextAlign.center,
                      TextSpan(text: "", children: [
                        TextSpan(
                            text: "By continuing Sign up you agree to the following",
                            style: GoogleFonts.plusJakartaSans(
                                textStyle: TextStyle(
                                    fontSize: getDeviceType()=="ipad"?20:11.sp,
                                    fontWeight: FontWeight.w400,
                                    color: AppColor.dark7Color))),
                        TextSpan(
                            text: " Terms & Conditions ",
                            style: GoogleFonts.plusJakartaSans(
                                textStyle: TextStyle(
                                    fontSize: getDeviceType()=="ipad"?20:11.sp,
                                    fontWeight: FontWeight.w400,
                                    color: AppColor.primaryColor)),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () {
          
          
          
                              }),
                        TextSpan(
                          text: "without reservation",
                          style: GoogleFonts.plusJakartaSans(
                              textStyle: TextStyle(
                                  fontSize: getDeviceType()=="ipad"?20:11.sp,
                                  fontWeight: FontWeight.w400,
                                  color: AppColor.dark7Color)),
                        ),
                      ])),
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
