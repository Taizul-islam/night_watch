


import 'dart:developer';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nightwatch/res/routes/routes_name.dart';
import 'package:nightwatch/utils/extensions.dart';
import 'package:nightwatch/utils/utils.dart';
import 'package:nightwatch/view/widget/common_button.dart';
import 'package:nightwatch/view_models/controller/main/main_view_controller.dart';
import 'package:nightwatch/view_models/controller/subscription/subscription.dart';

import '../../res/assets/image_assets.dart';
import '../../res/colors/app_color.dart';
import '../add_home/my_home_view.dart';

class SubscriptionRenewView extends StatefulWidget {
  const SubscriptionRenewView({super.key});

  @override
  State<SubscriptionRenewView> createState() => _SubscriptionRenewViewState();
}

class _SubscriptionRenewViewState extends State<SubscriptionRenewView> {
  final controller=Get.put(SubscriptionController());
  final mController=Get.put(MainViewController());
  var loading=false;
  var enable=true;
  int selectedIndex=1;
  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvoked: (val){
        mController.checkRemainingTime();
      },
      child: AnnotatedRegion(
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
                mController.checkRemainingTime();
              },
              icon: SvgPicture.asset(ImageAssets.arrowBackIcon),
            ),
            centerTitle: true,
            title: "My Plan(s)".apply(fontWeight: FontWeight.bold, color: AppColor.blackColor, fontSize: 18),
          ),
          body: Obx((){
            return RefreshIndicator(



              onRefresh: ()async{
                mController.checkRemainingTime();
              },
              child: ListView.builder(
                  itemCount: mController.subscriptionList.length,
                  itemBuilder: (context,index){
                    return Container(
                      padding: EdgeInsets.all(15),
                      margin: EdgeInsets.symmetric(horizontal: 24,vertical: 5),
                      decoration: BoxDecoration(
                          color: Color(0xFFf7f7f7),
                          borderRadius: BorderRadius.circular(10)
                      ),
                      child: Column(
                        children: [
                          "Status: ${mController.subscriptionList[index].status}".apply(
                              fontWeight: FontWeight.w600,
                              color:Color(0xFF0039c6),
                              fontSize: getDeviceType()=="ipad"?20:12),
                          SizedBox(height: 10,),

                          Column(
                            children: List.generate(mController.subscriptionList[index].name!.split(",").length, (ind){
                              return Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: AppColor.primaryColor,
                                    radius: 3,
                                  ),
                                  SizedBox(width: 5,),
                                  "${mController.subscriptionList[index].name!.split(",")[ind]}".apply(
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF061c33),
                                      fontSize: getDeviceType()=="ipad"?20:14,textAlign: TextAlign.center),
                                ],
                              );
                            }),
                          ),

                          // "My Homes: ${mController.subscriptionList[index].name}".apply(
                          //     fontWeight: FontWeight.w500,
                          //     color: Color(0xFF061c33),
                          //     fontSize: getDeviceType()=="ipad"?20:16,textAlign: TextAlign.center),
                          const SizedBox(height: 10,),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              "${getPerfectText(mController.subscriptionList[index].type)}".apply(
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF061c33),
                                  fontSize: getDeviceType()=="ipad"?20:12),

                            ],
                          ),
                          Utils.height(10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text.rich(TextSpan(text: "", children: [
                                TextSpan(
                                    text: "Started at :",
                                    style: GoogleFonts.roboto(textStyle:TextStyle(
                                        fontWeight: FontWeight.w400,
                                        color: AppColor.primaryColor,
                                        fontSize: getDeviceType()=="ipad"?18:12 ) )),
                                TextSpan(
                                  text: "${mController.subscriptionList[index].startDate}",
                                  style: GoogleFonts.roboto(textStyle:TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF061c33),
                                      fontSize: getDeviceType()=="ipad"?18:12) ),
                                ),


                              ])),
                              Text.rich(TextSpan(text: "", children: [
                                TextSpan(
                                    text: "Expires on :",
                                    style: GoogleFonts.roboto(textStyle:TextStyle(
                                        fontWeight: FontWeight.w400,
                                        color:AppColor.primaryColor,
                                        fontSize: getDeviceType()=="ipad"?18:12 ) )),
                                TextSpan(
                                  text: "${mController.subscriptionList[index].expireDate}",
                                  style: GoogleFonts.roboto(textStyle:TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF061c33),
                                      fontSize: getDeviceType()=="ipad"?18:12) ),
                                ),


                              ])),

                            ],
                          ),
                          Utils.height(20),
                          SliderTheme(
                              data: SliderThemeData(
                                // here
                                trackShape: CustomTrackShape(),
                              ),
                              child: Slider(value: mController.subscriptionList[index].remainingDayValue??0.0, onChanged: (double value) {  },
                                activeColor:AppColor.primaryColor,
                                inactiveColor: Color(0xFF0039c6),
                                max: 1,
                                thumbColor: Color(0xFF0039c6),

                              )),

                          Align(alignment: Alignment.centerRight,child: "${mController.subscriptionList[index].remainingDay} days left".apply(
                              fontWeight: FontWeight.w400,
                              color: AppColor.primaryColor,
                              fontSize: getDeviceType()=="ipad"?18:11 ),),
                        ],
                      ),
                    );
                  }),
            );
          }),
        ),
      ),
    );
  }

  getBtnText(int index) {
    // log("message ${mController.sliderVal.value}");
    // if(mController.remainingDays.value<1){
    //   return "Buy Now";
    // }
    // if(controller.slides[index]['type1']==mController.type.value){
    //   return "Already Using";
    // }else{
    //   return "Choose Plan";
    // }

  }

  getPerfectText(String? type) {
    if(type=="1 month"){
      return "ONE MONTH PLAN";
    }else{
      return "ONE YEAR PLAN";
    }
  }
}

class CustomTrackShape extends RoundedRectSliderTrackShape {
  @override
  Rect getPreferredRect({
    required RenderBox parentBox,
    Offset offset = Offset.zero,
    required SliderThemeData sliderTheme,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    final trackHeight = sliderTheme.trackHeight;
    final trackLeft = offset.dx;
    final trackTop = offset.dy + (parentBox.size.height - trackHeight!) / 2;
    final trackWidth = parentBox.size.width;
    return Rect.fromLTWH(trackLeft, trackTop, trackWidth, trackHeight);
  }
}
