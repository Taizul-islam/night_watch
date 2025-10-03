
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nightwatchadmin/utils/extensions.dart';

import '../../data/response/status.dart';
import '../../res/assets/image_assets.dart';
import '../../res/colors/app_color.dart';

import '../../utils/utils.dart';
import '../../view_models/controller/main/main_view_controller.dart';

class NoticeView extends StatefulWidget {
  final QueryDocumentSnapshot queryDocumentSnapshot;
  const NoticeView({super.key,required this.queryDocumentSnapshot});

  @override
  State<NoticeView> createState() => _NoticeViewState();
}

class _NoticeViewState extends State<NoticeView> {
  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion(
      value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: AppColor.whiteColor,
          systemNavigationBarDividerColor: AppColor.whiteColor,
          systemNavigationBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
          statusBarIconBrightness: Brightness.dark),
      child: Scaffold(
        backgroundColor: AppColor.whiteColor,
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          elevation: 0,
          foregroundColor: Colors.white,
          shadowColor: Colors.transparent,
          automaticallyImplyLeading: false,
          title: "Notice".apply(fontWeight: FontWeight.w400, color: AppColor.primaryColor, fontSize: 22.sp),
          actions: [
            InkWell(
              onTap: (){
                Get.back();
              },
              child: SvgPicture.asset(ImageAssets.closeIcon,height: 20.h,width: 20.h,color: Colors.black,),
            ),

            Utils.width(24.w)
          ],
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding:  EdgeInsets.only(left: 24.w,right: 24.w,top: 20.h),
            child: SizedBox(
              width: ScreenUtil().screenWidth,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  "${widget.queryDocumentSnapshot['title']}".apply(
                      fontWeight: FontWeight.w500, color: AppColor.dark7Color, fontSize: getDeviceType() == "ipad"?20:16.sp),
                  SizedBox(height: 5,),
                  "${widget.queryDocumentSnapshot['body']}".apply(
                      fontWeight: FontWeight.w500, color: AppColor.dark7Color, fontSize: getDeviceType() == "ipad"?18:14.sp),
                ],
              ),
            ),
          ),
        ),
      ),

    );
  }
}




