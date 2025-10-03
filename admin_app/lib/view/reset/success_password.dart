
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nightwatchadmin/utils/extensions.dart';
import 'package:nightwatchadmin/view/auth/login_view.dart';

import '../../res/assets/image_assets.dart';
import '../../res/colors/app_color.dart';
import '../../utils/utils.dart';
import '../widget/common_button.dart';

class SuccessPassword extends StatelessWidget {
  const SuccessPassword({super.key});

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
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Utils.height(20.h),
              SvgPicture.asset(ImageAssets.checkTickIcon),
              Utils.height(20.h),
              "Password Reset".apply(fontWeight: FontWeight.w400, color: AppColor.primaryColor, fontSize: 32.sp),
              Utils.height(10.h),
              "Your password has been reset successfully".apply(
                  fontWeight: FontWeight.w400, color: AppColor.dark7Color, fontSize: 13.sp,textAlign: TextAlign.center),
              Utils.height(75.h),
              CommonButton(onPressed: (){
                Get.offAll(LoginView());
              }, loading: false, btnName: "Sign in", btnColor: AppColor.primaryColor, elevation: 10, txtColor: AppColor.whiteColor,),
              Utils.height(170.h),
            ],
          ),
        ),
      ),
    );
  }
}
