import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_carousel_widget/flutter_carousel_widget.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nightwatch/utils/extensions.dart';
import 'package:nightwatch/view/add_home/my_home_view.dart';
import 'package:nightwatch/view/auth/terms_page.dart';
import 'package:nightwatch/view/subscription/subscription_renew.dart';
import 'package:nightwatch/view/support/support_page.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shimmer/shimmer.dart';

import '../../res/assets/image_assets.dart';
import '../../res/colors/app_color.dart';
import '../../res/routes/routes_name.dart';
import '../../utils/utils.dart';
import '../../view_models/controller/main/main_view_controller.dart';
import '../auth/privacy_page.dart';
import '../auth/widgets/input_password_widget.dart';
import '../widget/profile_shimmer.dart';
import 'change_password.dart';
import 'notice_view.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  final controller=Get.put(MainViewController());
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance.collection("notice").where("for",isEqualTo: "user").snapshots(),
                    builder: (context, snapshot) {
                      if(snapshot.connectionState==ConnectionState.waiting){
                        return SizedBox();
                      }
                      if(snapshot.hasError){
                        return SizedBox();
                      }
                      if(snapshot.data==null){
                        return SizedBox();
                      }
                      if(snapshot.hasData&&snapshot.data!.docs.isEmpty){
                        return SizedBox();
                      }
                      return Column(
                        children: [
                          SizedBox(height: 10,),
                          FlutterCarousel(
                            options: FlutterCarouselOptions(
                              height: 150.h,
                              disableCenter: true,
                              showIndicator: true,
                              autoPlay: false,
                              enableInfiniteScroll: true,
                              reverse: false,
                              aspectRatio: 16 / 9,
                              enlargeCenterPage: false,
                              autoPlayInterval: const Duration(seconds: 5),
                            ),
                            items: snapshot.data!.docs.map((e) => Stack(
                              children: [
                                Container(

                                  decoration: BoxDecoration(
                                      color: Color(0xFFf7f7f7),
                                      borderRadius: BorderRadius.circular(10)
                                  ),
                                  alignment: Alignment.center,
                                  margin: EdgeInsets.symmetric(horizontal: 5),
                                  width: ScreenUtil().screenWidth,
                                  padding: EdgeInsets.all(15),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      "${e['title']}".apply(
                                          fontWeight: FontWeight.w500, color: AppColor.dark7Color, fontSize: getDeviceType() == "ipad"?20:14,textAlign: TextAlign.center),
                                      SizedBox(height: 5,),
                                      "${e['body']}".apply(
                                          fontWeight: FontWeight.w500, color: AppColor.dark7Color, fontSize: getDeviceType() == "ipad"?18:12,textOverflow: TextOverflow.ellipsis,maxLine: 3,textAlign: TextAlign.center),
                                    ],
                                  ),
                                ),
                                Positioned(child: Image.asset("assets/icons/pin_notice.png",height: 20,),
                                  top: 3,
                                  left: 20,right: 20,),
                                Positioned(child: GestureDetector(

                                  child: Icon(Icons.arrow_right_alt),
                                  onTap: (){
                                    Get.to(NoticeView(queryDocumentSnapshot: e),transition: Transition.rightToLeft);
                                  },),
                                  bottom: 5,
                                  right: 20,)
                              ],
                            ))
                                .toList(),
                          ),
                        ],
                      );
                    }
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24,),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 20,),
                      GetBuilder<MainViewController>(
                          builder: (control) {
                            if(control.loadingUserInfo.isTrue){
                              return const ProfileShimmer();
                            }
                            return Row(
                              children: [
                                InkWell(
                                  onTap:(){
                                    Get.toNamed(RouteName.editProfileView)!.then((onValue){});
                                  },
                                  child: Stack(
                                    children: [
                                      CachedNetworkImage(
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
                                      ),
                                      Positioned(

                                        child: Image.asset("assets/icons/edit.png",height: 20.h,width: 20.h,),
                                        bottom: 5,
                                        right: 5,)
                                    ],
                                  ),),
                                Utils.width(15),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      (control.name.value.isEmpty?"Anonymous Name":control.name.value).apply(
                                          fontWeight: FontWeight.w600, color: AppColor.primaryColor, fontSize:  getDeviceType()=="ipad"?22:18.sp),
                                      Utils.height(0.h),
                                      "${control.email.value}".apply(
                                          fontWeight: FontWeight.w400, color: AppColor.dark5Color, fontSize:  getDeviceType()=="ipad"?18:12.sp),

                                    ],
                                  ),
                                )
                              ],
                            );
                          }
                      ),
                      Utils.height(20.h),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: SvgPicture.asset(ImageAssets.paymentMethodIcon,height: 24,width: 24,),
                        title: "My Plan".apply(
                            fontWeight: FontWeight.w500, color: AppColor.dark7Color, fontSize:  getDeviceType()=="ipad"?22:14.sp),
                        trailing: SvgPicture.asset(ImageAssets.miniArrowIcon,height: 24.h,width: 24.h,),
                        onTap: (){
                          Get.to(const SubscriptionRenewView())!.then((onValue){
                          });
                        },

                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(Icons.add_home,size: 24,),
                        title: "My Home".apply(
                            fontWeight: FontWeight.w500, color: AppColor.dark7Color, fontSize:  getDeviceType()=="ipad"?22:14.sp),
                        trailing: SvgPicture.asset(ImageAssets.miniArrowIcon,height: 24.h,width: 24.h,),
                        onTap: (){
                          Get.to( MyHomeView(from: 2,))!.then((onValue){
                          });
                        },

                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: SvgPicture.asset(ImageAssets.lockIcon,height: 24,width: 24,),
                        title: "Change Password".apply(
                            fontWeight: FontWeight.w500, color: AppColor.dark7Color, fontSize:  getDeviceType()=="ipad"?22:14.sp),
                        trailing: SvgPicture.asset(ImageAssets.miniArrowIcon,height: 24.h,width: 24.h,),
                        onTap: (){
                          Get.to(const ChangePassword())!.then((onValue){
                          });
                        },

                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: SvgPicture.asset(ImageAssets.invitedFriendsIcon,height: 24,width: 24,),
                        title: "Invites Friends".apply(
                            fontWeight: FontWeight.w500, color: AppColor.dark7Color, fontSize:  getDeviceType()=="ipad"?22:14.sp),
                        trailing: SvgPicture.asset(ImageAssets.miniArrowIcon,height: 24.h,width: 24.h,),
                        onTap: () async{
                          final box = context.findRenderObject() as RenderBox?;
                          if(Platform.isIOS){
                            final result = await Share.share('check out my app https://apps.apple.com/us/app/night-watch-responders/id6544792216',sharePositionOrigin: box!.localToGlobal(Offset.zero) & box.size,);
                            if (result.status == ShareResultStatus.success) {
                              print('Thank you for sharing my app!');
                            }
                          }else{
                            final result = await Share.share('check out my app https://play.google.com/store/apps/details?id=com.nightwatch.nightwatch',sharePositionOrigin: box!.localToGlobal(Offset.zero) & box.size,);
                            if (result.status == ShareResultStatus.success) {
                              print('Thank you for sharing my app!');
                            }
                          }

                        },

                      ),
                      // ListTile(
                      //   contentPadding: EdgeInsets.zero,
                      //   leading: Icon(Icons.support,color: Colors.black.withOpacity(0.7),size: 24,),
                      //   title: "Tech Support".apply(
                      //       fontWeight: FontWeight.w500, color: AppColor.dark7Color, fontSize:  getDeviceType()=="ipad"?22:14.sp),
                      //   trailing: SvgPicture.asset(ImageAssets.miniArrowIcon,height: 24.h,width: 24.h,),
                      //   onTap: (){
                      //     Get.to(SupportPage(),transition: Transition.rightToLeft);
                      //   },
                      //
                      // ),



                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(Icons.delete,color: Colors.grey,),
                        title: "Delete Account".apply(
                            fontWeight: FontWeight.w500, color: AppColor.dark7Color, fontSize:  getDeviceType()=="ipad"?22:14.sp),
                        onTap: (){
                          showDialog(
                              context: context,

                              builder: (context) {
                                return Dialog(
                                  backgroundColor: Colors.transparent,
                                  child: Container(
                                    padding: const EdgeInsets.all(15.0),

                                    decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(20)
                                    ),
                                    margin: EdgeInsets.symmetric(horizontal: getDeviceType()=="ipad"?ScreenUtil().screenWidth*0.3:0),
                                    child: SingleChildScrollView(
                                      child: Padding(
                                        padding: const EdgeInsets.all(15),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                          children: [
                                            "Alert!".apply(
                                                fontWeight: FontWeight.w500,
                                                color: Colors.black,
                                                fontSize: getDeviceType()=="ipad"?20:14),
                                            Utils.height(15.h),
                                            "Are you sure you want to delete this account?"
                                                .apply(
                                                fontWeight: FontWeight.w400,
                                                color:  Colors.black,
                                                textAlign: TextAlign.center,
                                                fontSize: getDeviceType()=="ipad"?18:12),
                                            Utils.height(20.h),
                                            Row(
                                              children: [
                                                Expanded(
                                                    child: FilledButton(onPressed: () {
                                                      Get.back();

                                                    }, child: "No".apply(fontWeight: FontWeight.w500, color: Colors.black, fontSize: 18),

                                                      style: FilledButton.styleFrom(
                                                          backgroundColor: Colors.grey
                                                      ),

                                                    )
                                                ),
                                                Utils.width(20.w),
                                                Expanded(
                                                    child: FilledButton(onPressed: () async{
                                                      Utils.snackBar("Message", "Please wait");

                                                      FirebaseFirestore.instance.collection("user").doc(FirebaseAuth.instance.currentUser!.uid).delete();
                                                      FirebaseFirestore.instance.collection("subscription").doc(FirebaseAuth.instance.currentUser!.uid).delete();
                                                      FirebaseFirestore.instance.collection("notification").where("uid",isEqualTo: FirebaseAuth.instance.currentUser!.uid).get().then((onValue){
                                                        for(var d in onValue.docs){
                                                          FirebaseFirestore.instance.collection("notification").doc(d.id).delete();
                                                        }
                                                      });
                                                      FirebaseFirestore.instance.collection("homes").where("uid",isEqualTo: FirebaseAuth.instance.currentUser!.uid).get().then((onValue){
                                                        for(var d in onValue.docs){
                                                          FirebaseFirestore.instance.collection("homes").doc(d.id).delete();
                                                        }
                                                      });

                                                      FirebaseFirestore.instance.collection("alert").where("user_uid",isEqualTo: FirebaseAuth.instance.currentUser!.uid).get().then((onValue){
                                                        for(var d in onValue.docs){
                                                          FirebaseFirestore.instance.collection("alert").doc(d.id).delete();
                                                        }
                                                      });
                                                      FirebaseAuth.instance.currentUser!.delete();
                                                      Get.offAllNamed(RouteName.loginView,);

                                                    }, child: "Yes".apply(fontWeight: FontWeight.w500, color: Colors.white, fontSize: 18),
                                                      style: FilledButton.styleFrom(
                                                          backgroundColor: AppColor.primaryColor
                                                      ),
                                                    )
                                                ),
                                              ],
                                            )
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              });
                        },

                      ),

                    ],
                  ),
                )
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: AppColor.whiteColor,
                      shadowColor: Colors.transparent,
                      minimumSize: Size(ScreenUtil().screenWidth, 49),
                      shape: RoundedRectangleBorder(
                        side: BorderSide(color: AppColor.primaryColor,width: 0.5),
                        borderRadius: BorderRadius.circular(15),

                      )
                  ),
                  onPressed: () async {
                    showDialog(
                        context: context,

                        builder: (context) {
                          return Dialog(
                            backgroundColor: Colors.transparent,
                            child: Container(
                              padding: const EdgeInsets.all(15.0),

                              decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20)
                              ),
                              margin: EdgeInsets.symmetric(horizontal: getDeviceType()=="ipad"?ScreenUtil().screenWidth*0.3:0),
                              child: SingleChildScrollView(
                                child: Padding(
                                  padding: const EdgeInsets.all(15),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                    CrossAxisAlignment.center,
                                    children: [
                                      "Alert!".apply(
                                          fontWeight: FontWeight.w500,
                                          color: Colors.black,
                                          fontSize: getDeviceType()=="ipad"?20:14),
                                      Utils.height(15.h),
                                      "Are you sure you want to logout this account?"
                                          .apply(
                                          fontWeight: FontWeight.w400,
                                          color:  Colors.black,
                                          textAlign: TextAlign.center,
                                          fontSize: getDeviceType()=="ipad"?18:12),
                                      Utils.height(20.h),

                                      Row(
                                        children: [
                                          Expanded(
                                              child: FilledButton(onPressed: () {
                                                Get.back();

                                              }, child: "No".apply(fontWeight: FontWeight.w500, color: Colors.black, fontSize: 18),

                                                style: FilledButton.styleFrom(
                                                    backgroundColor: Colors.grey
                                                ),

                                              )
                                          ),
                                          Utils.width(20.w),
                                          Expanded(
                                              child: FilledButton(onPressed: () async{
                                                FirebaseAuth.instance.signOut();
                                                Get.offAllNamed(RouteName.introView);

                                              }, child: "Yes".apply(fontWeight: FontWeight.w500, color: Colors.white, fontSize: 18),
                                                style: FilledButton.styleFrom(
                                                    backgroundColor: AppColor.primaryColor
                                                ),
                                              )
                                          ),
                                        ],
                                      )
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        });

                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      "Logout".apply(
                          fontWeight: FontWeight.w600,
                          color: AppColor.primaryColor,
                          fontSize:  getDeviceType()=="ipad"?22:14.sp
                      ),
                      Utils.width(6.w),
                      SvgPicture.asset(ImageAssets.solidTickIcon,height: 18.h,width: 18.h,),



                    ],
                  )),
              SizedBox(height: 10,),
              Text.rich(
                  textAlign: TextAlign.start,
                  TextSpan(text: "", children: [
                    TextSpan(
                        text: "Privacy Policy",
                        style: GoogleFonts.plusJakartaSans(
                            textStyle: TextStyle(
                                fontSize: 14,
                                decoration: TextDecoration.underline,
                                fontWeight: FontWeight.w400,
                                color: AppColor.primaryColor)),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () {

                            Get.to(PrivacyPage(url: "https://nightwatch268.online/privacy-policy/"));



                          }),
                    TextSpan(
                      text: " and ",
                      style: GoogleFonts.plusJakartaSans(
                          textStyle: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: AppColor.primaryColor)),
                    ),
                    TextSpan(
                        text: "Terms & Conditions.",
                        style: GoogleFonts.plusJakartaSans(
                            textStyle: const TextStyle(
                                fontSize: 14,
                                decoration: TextDecoration.underline,
                                fontWeight: FontWeight.w400,
                                color: AppColor.primaryColor)),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () {
                            Get.to(const TermsPage(url: "https://nightwatch268.online/privacy-policy/"));
                        }),

                  ]))
            ],
          ),
        ),
        Utils.height(20.h)

      ],
    );
  }
}
