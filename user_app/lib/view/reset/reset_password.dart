import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:nightwatch/utils/extensions.dart';

import '../../res/assets/image_assets.dart';
import '../../res/colors/app_color.dart';
import '../../res/routes/routes_name.dart';
import '../../utils/utils.dart';
import '../../view_models/controller/reset/reset_view_model.dart';
import '../auth/widgets/input_password_widget.dart';
import '../widget/common_button.dart';



class ResetPassword extends StatefulWidget {
  const ResetPassword({super.key});

  @override
  State<ResetPassword> createState() => _ResetPasswordState();
}

class _ResetPasswordState extends State<ResetPassword> {
  final controller=Get.put(ResetViewModel());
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
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            children: [
               Utils.height(78.h),
              "Reset Password".apply(fontWeight: FontWeight.w400, color: AppColor.primaryColor, fontSize: 32.sp),
              Utils.height(8.h),
              "Please enter a new password".apply(
                  fontWeight: FontWeight.w400, color: AppColor.dark7Color, fontSize: 14.sp,textAlign: TextAlign.center),
              Utils.height(35.h),
              Obx(()=>InputPasswordWidget(
                controller: controller.passwordController,
                suffixIcon: CircleAvatar(
                  backgroundColor: Colors.white,
                  radius: 15,
                  child: InkWell(
                    onTap: (){
                      controller.changePasswordVisibility();
                    },
                    child: controller.showPassword.isTrue?SvgPicture.asset(ImageAssets.eyeSlashIcon,height: 20,width: 20,):SvgPicture.asset(ImageAssets.eyeIcon,height: 20,width: 20,),
                  ),
                ),
                onChanged: (val){

                },
                label: "Password",
                hint: "Enter your password",
                obscure: controller.showPassword.value,
              )),
              Utils.height(28.sp),
              Obx(()=>InputPasswordWidget(
                controller: controller.passwordConfirmController,
                suffixIcon: CircleAvatar(
                  backgroundColor: Colors.white,
                  radius: 15,
                  child: InkWell(
                    onTap: (){
                      controller.changeConfirmPasswordVisibility();
                    },
                    child: controller.showConfirmPassword.isTrue?SvgPicture.asset(ImageAssets.eyeSlashIcon,height: 20,width: 20,):SvgPicture.asset(ImageAssets.eyeIcon,height: 20,width: 20,),
                  ),
                ),
                onChanged: (val){

                },
                label: "Confirm Password",
                hint: "Enter confirm password",
                obscure: controller.showConfirmPassword.value,
              )),
              Utils.height(25.h),

              Obx(()=>CommonButton(onPressed:controller.enableReset.isTrue? (){
                //controller.resetApi();
                Get.toNamed(RouteName.successPasswordView);
              }:null, loading: controller.loadingReset.value, btnName: "Change password", btnColor: AppColor.primaryColor, elevation: 10, txtColor: AppColor.whiteColor,))
            ],
          ),
        ),
      ),
    );
  }
}
