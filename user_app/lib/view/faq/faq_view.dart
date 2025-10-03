
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nightwatch/utils/extensions.dart';

import '../../data/response/status.dart';
import '../../res/assets/image_assets.dart';
import '../../res/colors/app_color.dart';
import '../../res/components/general_exception.dart';
import '../../res/components/internet_exceptions_widget.dart';
import '../../res/routes/routes_name.dart';
import '../../utils/utils.dart';
import '../../view_models/controller/main/main_view_controller.dart';

class FAQView extends StatefulWidget {
  const FAQView({super.key});

  @override
  State<FAQView> createState() => _FAQViewState();
}

class _FAQViewState extends State<FAQView> {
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
          title: " FAQs".apply(fontWeight: FontWeight.w400, color: AppColor.primaryColor, fontSize: 22.sp),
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
            child: GetBuilder<MainViewController>(
              builder: (control) {

                return Column(
                  children: List.generate(5, (index){
                    return Column(
                      children: [
                        Container(
                          padding: EdgeInsets.only(left: 15,right: 5),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(15),
                              color: AppColor.whiteColor,
                              border: Border.all(width: 0.5,color: AppColor.dark3Color),
                              boxShadow:control.faqList[index].expanded? [
                                BoxShadow(
                                    color: Color(0xFF010022).withOpacity(0.06),
                                    offset: Offset(10,10),
                                    blurRadius: 20
                                )
                              ]:null
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  "${control.faqList[index].title}".apply(
                                      fontWeight: FontWeight.w600, color: AppColor.primaryColor, fontSize: 14.sp),
                                  IconButton(
                                      onPressed: (){
                                        setState(() {
                                          control.faqList[index].expanded=!control.faqList[index].expanded;
                                        });
                                      },
                                      icon: SvgPicture.asset(control.faqList[index].expanded?ImageAssets.minusIcon:ImageAssets.addIcon,height: 20.h,width: 20.h)),

                                ],
                              ),
                              AnimatedContainer(
                                height: control.faqList[index].expanded?null:0,
                                margin: EdgeInsets.only(top: control.faqList[index].expanded?10.h:0,bottom: control.faqList[index].expanded?10:0),
                                duration: Duration(milliseconds: 300),
                                child: "${control.faqList[index].description}".apply(
                                    fontWeight: FontWeight.w400, color: AppColor.dark5Color, fontSize: 12.sp),
                              )
                            ],
                          ),
                        ),
                        Utils.height(20.h),
                      ],
                    );
                  }),
                );

              }
            ),
          ),
        ),
      ),

    );
  }
}




