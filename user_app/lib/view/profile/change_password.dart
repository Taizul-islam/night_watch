
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nightwatch/utils/extensions.dart';
import '../../res/assets/image_assets.dart';
import '../../res/colors/app_color.dart';
import '../../res/routes/routes_name.dart';
import '../../utils/utils.dart';
import '../../view_models/controller/reset/reset_view_model.dart';
import '../auth/widgets/input_email_widget.dart';
import '../widget/common_button.dart';

class ChangePassword extends StatefulWidget {
  const ChangePassword({super.key});

  @override
  State<ChangePassword> createState() => _ChangePasswordState();
}

class _ChangePasswordState extends State<ChangePassword> {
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
              Utils.height(70.h),
              "Change password".apply(fontWeight: FontWeight.w400, color: AppColor.primaryColor, fontSize: getDeviceType()=="ipad"?50:28.sp),
              Utils.height(15.sp),
              "Please enter your email address to reset your password instruction".apply(
                  fontWeight: FontWeight.w400, color: AppColor.dark7Color, fontSize: getDeviceType()=="ipad"?30:13.sp,textAlign: TextAlign.center),
              Utils.height(40.sp),

              Obx(()=>InputEmailWidget(
                controller: controller.emailController,
                suffixIcon: controller.isEmailTyping.isFalse?Icon(Icons.visibility_off,color: Colors.transparent,size: 20,): controller.isEmailError.isTrue?SvgPicture.asset(ImageAssets.closeIcon,height: 20,width: 20,):
                SvgPicture.asset(ImageAssets.checkedIcon,height: 20,width: 20,),
                onChanged: (val){
                  controller.checkErrorEmail(val);
                },
                label: "Email ",
                hint: "Enter your email", textInputType: TextInputType.emailAddress,
              )),
              Utils.height(28.sp),
              Obx(()=>CommonButton(onPressed:controller.enableSendEmail.isTrue? (){
                controller.loadingSendEmail(true);
                controller.enableSendEmail(false);
                controller.sendEmailApi().then((onValue){
                  controller.loadingSendEmail(false);
                  controller.enableSendEmail(true);
                  Utils.snackBar("Message", "Password reset link sent successfully.");
                  Navigator.of(context).pop();
                });
               /// Get.offNamed(RouteName.successResetView);
              }:null, loading: controller.loadingSendEmail.value, btnName: "Send Email", btnColor: AppColor.primaryColor, elevation: 10, txtColor: AppColor.whiteColor,),),
            ],
          ),
        ),
      ),
    );
  }
}
