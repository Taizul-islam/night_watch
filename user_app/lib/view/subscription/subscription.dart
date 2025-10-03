
import 'package:carousel_slider/carousel_slider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:nightwatch/res/routes/routes_name.dart';
import 'package:nightwatch/utils/extensions.dart';
import 'package:nightwatch/utils/utils.dart';
import 'package:nightwatch/view/subscription/subscription_checkout.dart';
import 'package:nightwatch/view/widget/common_button.dart';
import 'package:nightwatch/view_models/controller/subscription/subscription.dart';

import '../../res/assets/image_assets.dart';
import '../../res/colors/app_color.dart';

class SubscriptionView extends StatefulWidget {
  final int count;
  final int from;
  const SubscriptionView({super.key,required this.count,required this.from});

  @override
  State<SubscriptionView> createState() => _SubscriptionViewState();
}

class _SubscriptionViewState extends State<SubscriptionView> {
  final controller=Get.put(SubscriptionController());
  var loading=false;
  var enable=true;
  int selectedIndex=1;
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
          centerTitle: true,
          title: "Service Plan".apply(fontWeight: FontWeight.bold, color: AppColor.blackColor, fontSize: 18),
        ),
        body: Column(
          children: [
            Expanded(child:
            CarouselSlider(
                items: List.generate(controller.slides.length, (index){
                  return Container(
                    decoration: index==1?BoxDecoration(
                        color: AppColor.primaryColor.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(20)
                    ):null,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [

                        index==1?Padding(padding: EdgeInsets.all(20),
                        child: "MOST POPULAR".apply(fontWeight: FontWeight.bold, color: AppColor.whiteColor, fontSize: getDeviceType()=="ipad"?20:13),):SizedBox.shrink(),
                        
                        Expanded(
                          child: Container(
                            padding: EdgeInsets.all(25),
                            decoration: BoxDecoration(
                              color: AppColor.primaryColor,
                              borderRadius: BorderRadius.circular(20)
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    "${controller.slides[index]['type']}".apply(fontWeight: FontWeight.bold, color: AppColor.whiteColor, fontSize: 18),
                                    Utils.height(10),
                                    "${controller.slides[index]['price']} + ${controller.slides[index]['tax']} Tax".apply(fontWeight: FontWeight.bold, color: AppColor.whiteColor, fontSize: 16),
                                    Utils.height(30),
                                    Visibility(
                                      visible: true,
                                        child: Column(
                                      children: [
                                        // Row(
                                        //   mainAxisAlignment: MainAxisAlignment.start,
                                        //   crossAxisAlignment: CrossAxisAlignment.start,
                                        //   children: [
                                        //     SvgPicture.asset(ImageAssets.checkedWhiteIcon,height: 22,),
                                        //     Utils.width(10),
                                        //     Expanded(
                                        //       child: "Discounted Rates".apply(fontWeight: FontWeight.bold, color: AppColor.whiteColor, fontSize: getDeviceType()=="ipad"?18:15),
                                        //     )
                                        //   ],
                                        // ),
                                        // Utils.height(20),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            SvgPicture.asset(ImageAssets.checkedWhiteIcon,height: 22,),
                                            Utils.width(10),
                                            Expanded(
                                              child: "Priority Support".apply(fontWeight: FontWeight.bold, color: AppColor.whiteColor, fontSize: getDeviceType()=="ipad"?18:15),
                                            )
                                          ],
                                        ),
                                        Utils.height(20),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            SvgPicture.asset(ImageAssets.checkedWhiteIcon,height: 22,),
                                            Utils.width(10),
                                            Expanded(
                                              child: "Comprehensive Coverage".apply(fontWeight: FontWeight.bold, color: AppColor.whiteColor, fontSize: getDeviceType()=="ipad"?18:15),
                                            )
                                          ],
                                        ),
                                        Utils.height(20),
                                      ],
                                    )),
                                     Row(
                                       mainAxisAlignment: MainAxisAlignment.start,
                                       crossAxisAlignment: CrossAxisAlignment.start,
                                       children: [
                                         SvgPicture.asset(ImageAssets.checkedWhiteIcon,height: 22,),
                                         Utils.width(10),
                                         Expanded(
                                           child: "24/7 Admin Support".apply(fontWeight: FontWeight.bold, color: AppColor.whiteColor, fontSize: getDeviceType()=="ipad"?18:15),
                                         )
                                       ],
                                     ),
                                    Utils.height(20),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.start,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        SvgPicture.asset(ImageAssets.checkedWhiteIcon,height: 22,),
                                        Utils.width(10),
                                        Expanded(
                                          child: "Emergency Alerts".apply(fontWeight: FontWeight.bold, color: AppColor.whiteColor, fontSize: getDeviceType()=="ipad"?18:15),
                                        )
                                      ],
                                    ),
                                    Utils.height(20),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.start,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        SvgPicture.asset(ImageAssets.checkedWhiteIcon,height: 22,),
                                        Utils.width(10),
                                        Expanded(
                                          child: "Real-time Assistance".apply(fontWeight: FontWeight.bold, color: AppColor.whiteColor, fontSize: getDeviceType()=="ipad"?18:15),
                                        )
                                      ],
                                    ),






                                  ],
                                ),
                                CommonButton(
                                    onPressed: () async{
                                      Get.to(SubscriptionCheckout(index: index, from: widget.from,));
                                      },
                                    loading: selectedIndex==index&&loading,
                                    btnName: "Choose Plan",
                                    btnColor: Colors.grey,
                                    elevation: 10,
                                    txtColor: AppColor.whiteColor),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                options: CarouselOptions(
                  height: ScreenUtil().screenHeight*0.8,
                  aspectRatio: 16/9,
                  viewportFraction: 0.8,
                  initialPage: 0,
                  enableInfiniteScroll: false,
                  reverse: false,
                  autoPlay: false,
                  autoPlayInterval: const Duration(seconds: 3),
                  autoPlayAnimationDuration: const Duration(milliseconds: 800),
                  autoPlayCurve: Curves.fastOutSlowIn,
                  enlargeCenterPage: true,
                  enlargeFactor: 0.3,
                  onPageChanged: (val,v){

                  },
                  scrollDirection: Axis.horizontal,
                )
            ))
          ],
        ),
      ),
    );
  }
}
