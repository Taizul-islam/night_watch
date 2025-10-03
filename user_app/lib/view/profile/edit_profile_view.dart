import 'dart:developer';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nightwatch/utils/extensions.dart';
import 'package:shimmer/shimmer.dart';
import '../../custom_package/intl_phone_field/intl_phone_field.dart';
import '../../res/assets/image_assets.dart';
import '../../res/colors/app_color.dart';
import '../../utils/utils.dart';
import '../../view_models/controller/main/main_view_controller.dart';
import '../auth/widgets/input_email_widget.dart';
import '../widget/common_button.dart';

class EditProfileView extends StatefulWidget {
  const EditProfileView({super.key});

  @override
  State<EditProfileView> createState() => _EditProfileViewState();
}

class _EditProfileViewState extends State<EditProfileView> {

  final controller=Get.put(MainViewController());

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion(
      value: const SystemUiOverlayStyle(
          statusBarColor: Colors.white,
          statusBarBrightness: Brightness.light,
          systemNavigationBarColor: AppColor.whiteColor,
          systemNavigationBarIconBrightness: Brightness.light,
          statusBarIconBrightness: Brightness.dark),
      child: Scaffold(
        backgroundColor: AppColor.whiteColor,
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          elevation: 0,
          foregroundColor: Colors.white,
          shadowColor: Colors.transparent,

          actions: [
            SizedBox(
              height: 30,
              width:30,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                    shape: CircleBorder(),
                    minimumSize: Size(30, 30),
                    padding: EdgeInsets.zero,
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.white,
                    elevation: 0
                ),

                onPressed: (){
                  Get.back();
                },
                child: SvgPicture.asset(ImageAssets.closeIcon,color: Colors.black,),
              ),
            ),

            Utils.width(19.w)
          ],
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding:  EdgeInsets.only(left: 24.w,right: 24.w,top: 10.h),
            child: Column(
              children: [
                GetBuilder<MainViewController>(builder: (control){
                  if(control.file.value.path.isNotEmpty){
                    return CircleAvatar(
                      backgroundImage: FileImage(control.file.value,),
                      radius: 40.r,
                    );
                  }else{
                    return CachedNetworkImage(
                      height: 80,
                      width: 80,
                      fit: BoxFit.cover,
                      imageUrl:  "${controller.image.value}",
                      placeholder: (context, url) => Shimmer.fromColors(baseColor: Color(0xFFF0F0F0).withOpacity(0.5),
                          highlightColor: Colors.grey[500]!, child: Container(
                            height: 80,
                            width: 80,
                            decoration: BoxDecoration(
                                color: Color(0xFFF0F0F0).withOpacity(0.5),
                                shape: BoxShape.circle
                            ),
                          )
                      ),
                      errorWidget: (context, url, error) =>
                          Image.asset("assets/images/avater.png"),
                      imageBuilder: (context, imageProvider) => Container(
                        height: 80,
                        width: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          image: DecorationImage(
                              image: imageProvider,
                              fit: BoxFit.cover),
                        ),
                      ),
                    );
                  }

                }),
                GetBuilder<MainViewController>(
                  builder: (control) {
                    return TextButton(
                      style: TextButton.styleFrom(
                        minimumSize: Size(ScreenUtil().screenWidth*0.3, 20)
                      ),
                        onPressed: (){
                          controller.checkPermission();
                        }, child: control.uploadImage.isTrue?SizedBox(height: 30,width: 30,child: CircularProgressIndicator(),):"Change".apply(
                        fontWeight: FontWeight.w400, color: AppColor.primaryColor, fontSize: getDeviceType()=="ipad"?20:12.sp));
                  }
                ),
                Utils.height(30.h),
                InputEmailWidget(
                  controller: controller.nameController,
                  suffixIcon: Icon(Icons.visibility_off,color: Colors.transparent,size: 20,),
                  onChanged: (val){
                  },
                  label: "Name",
                  hint: "Enter your name", textInputType: TextInputType.name,
                ),
                Utils.height(25.h),
                InputEmailWidget(
                  enabled: false,
                  controller: controller.emailController,
                  suffixIcon: Icon(Icons.visibility_off,color: Colors.transparent,size: 20,),
                  onChanged: (val){
                  },
                  label: "Email ",
                  hint: "Enter your email", textInputType: TextInputType.emailAddress,
                ),
                Utils.height(25.h),
                InputEmailWidget(
                  enabled: true,
                  controller: controller.numberController,

                  suffixIcon: Icon(Icons.visibility_off,color: Colors.transparent,size: 20,),
                  onChanged: (val){
                  },
                  label: "Number ",
                  hint: "Enter your number", textInputType: TextInputType.phone,
                ),
                Utils.height(50.h),

                GetBuilder<MainViewController>(
                  builder: (control) {
                    return CommonButton(onPressed:control.enabledSaveButton.isTrue? (){
                             control.updateProfile();
                    }:null, loading: control.loadingUpdateProfile.value, btnName: "Save", btnColor: AppColor.primaryColor, elevation: 10, txtColor: AppColor.whiteColor,);
                  }
                ),
                Utils.height(20.h)

              ],
            ),
          ),
        ),
      ),

    );
  }
}




