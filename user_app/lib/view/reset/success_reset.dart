
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:nightwatch/res/routes/routes_name.dart';
import 'package:nightwatch/utils/extensions.dart';

import '../../res/assets/image_assets.dart';
import '../../res/colors/app_color.dart';
import '../../utils/utils.dart';
import '../widget/common_button.dart';


class SuccessReset extends StatelessWidget {
  const SuccessReset({super.key});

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
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Utils.height(36.h),
                SvgPicture.asset(ImageAssets.emailIcon),
                Utils.height(30.h),
                // "Link has been sent".apply(fontWeight: FontWeight.w400, color: AppColor.primaryColor, fontSize: 32.sp),
                // Utils.height(18.h),
                "We've sent a link with instructions to your email. Please check your inbox and follow the steps to continue.".apply(
                    fontWeight: FontWeight.w400, color: AppColor.dark7Color, fontSize: 14.sp,textAlign: TextAlign.center),
                Utils.height(35.sp),
                CommonButton(onPressed: () async{
                  // var openAppResult = await LaunchApp.openApp(
                  //   androidPackageName: 'com.google.android.gm',
                  //   iosUrlScheme: 'pulsesecure://',
                  //   appStoreLink:
                  //   'itms-apps://itunes.apple.com/us/app/pulse-secure/id945832041',
                  //   // openStore: false
                  // );
                  // print(
                  //     'openAppResult => $openAppResult ${openAppResult.runtimeType}');

                  Get.toNamed(RouteName.resetPasswordView);


                }, loading: false, btnName: "Open Mail App", btnColor: AppColor.primaryColor, elevation: 10, txtColor: AppColor.whiteColor,),

                Utils.height(150.sp),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
