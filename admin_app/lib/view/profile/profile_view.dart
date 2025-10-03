import 'package:carousel_slider/carousel_options.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_carousel_widget/flutter_carousel_widget.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';
import 'package:nightwatchadmin/utils/extensions.dart';
import 'package:nightwatchadmin/view/admin/add_package.dart';
import 'package:nightwatchadmin/view/admin/all_chat_users.dart';
import 'package:nightwatchadmin/view/admin/all_users.dart';
import 'package:nightwatchadmin/view/admin/alart/alart_view.dart';
import 'package:nightwatchadmin/view/admin/all_admin/all_admin_view.dart';
import 'package:nightwatchadmin/view/admin/block_list.dart';
import 'package:nightwatchadmin/view/admin/send_notices.dart';
import 'package:nightwatchadmin/view/admin/support/support_page.dart';
import 'package:nightwatchadmin/view/auth/login_view.dart';
import 'package:nightwatchadmin/view/profile/notice_view.dart';
import 'package:share_plus/share_plus.dart';

import '../../res/assets/image_assets.dart';
import '../../res/colors/app_color.dart';
import '../../utils/utils.dart';
import '../../view_models/controller/main/main_view_controller.dart';
import '../admin/add_area.dart';
import '../auth/widgets/input_password_widget.dart';
import '../widget/profile_shimmer.dart';
import 'change_password.dart';

class ProfileView extends StatelessWidget {
  final int userType;
  const ProfileView({super.key,required this.userType});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        userType==2?StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection("notice").where("for",isEqualTo: "security").snapshots(),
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
            return FlutterCarousel(
              options: FlutterCarouselOptions(
                height: 150.h,
                disableCenter: true,
                showIndicator: true,
                autoPlay: true,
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
                            fontWeight: FontWeight.w500, color: AppColor.dark7Color, fontSize: getDeviceType() == "ipad"?20:16),
                        SizedBox(height: 5,),
                        "${e['body']}".apply(
                            fontWeight: FontWeight.w500, color: AppColor.dark7Color, fontSize: getDeviceType() == "ipad"?18:14,textOverflow: TextOverflow.ellipsis,maxLine: 3,textAlign: TextAlign.center),
                      ],
                    ),
                  ),
                  Positioned(child: Image.asset("assets/icons/pin_notice.png",height: 20,),
                    top: 5,
                    left: 20,),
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
            );
          }
        ):SizedBox(),
        Expanded(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24,vertical: 10),
              child: Column(
                children: [
                  Visibility(
                    visible: userType==2,
                    child: Column(
                      children: [

                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: SvgPicture.asset(ImageAssets.lockIcon,height: getDeviceType() == "ipad"?24:24.h,width: getDeviceType() == "ipad"?24:24.h,),
                          title: "Change Password".apply(
                              fontWeight: FontWeight.w500, color: AppColor.dark7Color, fontSize: getDeviceType() == "ipad"?20:14.sp),
                          trailing: SvgPicture.asset(ImageAssets.miniArrowIcon,height: 24.h,width: 24.h,),
                          onTap: (){
                            Get.to(const ChangePassword())!.then((onValue){
                            });
                          },

                        ),
                        // ListTile(
                        //   contentPadding: EdgeInsets.zero,
                        //   leading: SvgPicture.asset(ImageAssets.invitedFriendsIcon,height: 24.h,width: 24.h,),
                        //   title: "Invites User App".apply(
                        //       fontWeight: FontWeight.w500, color: AppColor.dark7Color, fontSize: 14.sp),
                        //   trailing: SvgPicture.asset(ImageAssets.miniArrowIcon,height: 24.h,width: 24.h,),
                        //   onTap: () async{
                        //     final box = context.findRenderObject() as RenderBox?;
                        //     final result = await Share.share('check out my app https://apps.apple.com/app/id6523429159',sharePositionOrigin: box!.localToGlobal(Offset.zero) & box.size,);
                        //     if (result.status == ShareResultStatus.success) {
                        //       print('Thank you for sharing my app!');
                        //     }
                        //   },
                        //
                        // ),
                        // ListTile(
                        //   contentPadding: EdgeInsets.zero,
                        //   leading: SvgPicture.asset(ImageAssets.faqIcon,height: 24.h,width: 24.h,),
                        //   title: "FAQs".apply(
                        //       fontWeight: FontWeight.w500, color: AppColor.dark7Color, fontSize: 14.sp),
                        //   trailing: SvgPicture.asset(ImageAssets.miniArrowIcon,height: 24.h,width: 24.h,),
                        //   onTap: (){
                        //     Get.toNamed(RouteName.faqView)!.then((onValue){
                        //     });
                        //   },
                        //
                        // ),

                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.delete,color: Colors.grey,size: getDeviceType() == "ipad"?24:24,),
                          title: "Delete Account".apply(
                              fontWeight: FontWeight.w500, color: AppColor.dark7Color, fontSize: getDeviceType() == "ipad"?20:14.sp),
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
                                                  fontSize: getDeviceType() == "ipad"?20:14),
                                              Utils.height(15.h),
                                              "Are you sure you want to delete this account?"
                                                  .apply(
                                                  fontWeight: FontWeight.w400,
                                                  color:  Colors.black,
                                                  textAlign: TextAlign.center,
                                                  fontSize: getDeviceType() == "ipad"?18:12),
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
                                                        FirebaseFirestore.instance.collection("security").doc(FirebaseAuth.instance.currentUser!.uid).delete();
                                                        await FirebaseAuth.instance.currentUser?.delete();
                                                        FirebaseFirestore.instance.collection("notification").where("uid",isEqualTo: FirebaseAuth.instance.currentUser!.uid).get().then((onValue){
                                                          for(var d in onValue.docs){
                                                            FirebaseFirestore.instance.collection("notification").doc(d.id).delete();
                                                          }
                                                        });

                                                        FirebaseAuth.instance.currentUser!.delete();
                                                        Get.offAll(LoginView(),transition: Transition.fade);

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
                  ),
                  Visibility(
                    visible: userType==1||userType==3,
                    child: Column(
                      children: [
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.gif_box,size: 24,),
                          title: "Add Packages".apply(
                              fontWeight: FontWeight.w500, color: AppColor.dark7Color, fontSize:getDeviceType() == "ipad"?20:14.sp),
                          trailing: SvgPicture.asset(ImageAssets.miniArrowIcon,height: 24.h,width: 24.h,),
                          onTap: (){
                            Get.to(const AdminAddPackages())!.then((onValue){
                            });
                          },

                        ),

                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.person,size: 24,),
                          title: "All Users".apply(
                              fontWeight: FontWeight.w500, color: AppColor.dark7Color, fontSize:getDeviceType() == "ipad"?20: 14.sp),
                          trailing: SvgPicture.asset(ImageAssets.miniArrowIcon,height: 24.h,width: 24.h,),
                          onTap: () async{
                            Get.to(const AdminAllUsers())!.then((onValue){
                            });
                          },

                        ),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.chat,size: 24,),
                          title: "Chat Assistant".apply(
                              fontWeight: FontWeight.w500, color: AppColor.dark7Color, fontSize:getDeviceType() == "ipad"?20: 14.sp),
                          trailing: SvgPicture.asset(ImageAssets.miniArrowIcon,height: 24.h,width: 24.h,),
                          onTap: () async{
                            Get.to(const AllChatUsers())!.then((onValue){
                            });
                          },

                        ),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.notifications_active,size: 24,),
                          title: "Send Notice".apply(
                              fontWeight: FontWeight.w500, color: AppColor.dark7Color, fontSize: getDeviceType() == "ipad"?20:14.sp),
                          trailing: SvgPicture.asset(ImageAssets.miniArrowIcon,height: 24.h,width: 24.h,),
                          onTap: () async{
                            Get.to(const SendNotices())!.then((onValue){
                            });
                          },

                        ),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.crisis_alert,size: 24,),
                          title: "All Alerts".apply(
                              fontWeight: FontWeight.w500, color: AppColor.dark7Color, fontSize: getDeviceType() == "ipad"?20:14.sp),
                          trailing: SvgPicture.asset(ImageAssets.miniArrowIcon,height: 24.h,width: 24.h,),
                          onTap: () async{
                            Get.to(const AdminAlartView())!.then((onValue){
                            });
                          },

                        ),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.block,size: 24,),
                          title: "Block List".apply(
                              fontWeight: FontWeight.w500, color: AppColor.dark7Color, fontSize: getDeviceType() == "ipad"?20:14.sp),
                          trailing: SvgPicture.asset(ImageAssets.miniArrowIcon,height: 24.h,width: 24.h,),
                          onTap: () async{
                            Get.to(const BlockList())!.then((onValue){
                            });
                          },

                        ),
                        Visibility(
                          visible: userType==3,
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(Icons.add_moderator,size: 24,),
                            title: "All Admins".apply(
                                fontWeight: FontWeight.w500, color: AppColor.dark7Color, fontSize: getDeviceType()=="ipad"?20:14.sp),
                            trailing: SvgPicture.asset(ImageAssets.miniArrowIcon,height: 24.h,width: 24.h,),
                            onTap: () async{
                              Get.to(const AllAdminView())!.then((onValue){
                              });
                            },

                          ),
                        ),
                        // Visibility(
                        //   visible: userType==3,
                        //   child: ListTile(
                        //     contentPadding: EdgeInsets.zero,
                        //     leading: Icon(Icons.support,size: 24,),
                        //     title: "Tech Support".apply(
                        //         fontWeight: FontWeight.w500, color: AppColor.dark7Color, fontSize: getDeviceType()=="ipad"?20:14.sp),
                        //     trailing: SvgPicture.asset(ImageAssets.miniArrowIcon,height: 24.h,width: 24.h,),
                        //     onTap: () async{
                        //       Get.to(const AllFeedbackPage())!.then((onValue){
                        //       });
                        //     },
                        //
                        //   ),
                        // ),

                        // Visibility(
                        //   visible: userType==3,
                        //   child: ListTile(
                        //     contentPadding: EdgeInsets.zero,
                        //     leading: Icon(Icons.add_location,size: 24,),
                        //     title: "Add Area".apply(
                        //         fontWeight: FontWeight.w500, color: AppColor.dark7Color, fontSize: getDeviceType()=="ipad"?20:14.sp),
                        //     trailing: SvgPicture.asset(ImageAssets.miniArrowIcon,height: 24.h,width: 24.h,),
                        //     onTap: () async{
                        //       Get.to( MapInteractivePoints())!.then((onValue){
                        //       });
                        //     },
                        //
                        //   ),
                        // ),



                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24,vertical: 10),
          child: ElevatedButton(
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
                FirebaseAuth.instance.signOut();
                Get.offAll(LoginView());
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  "Logout".apply(
                      fontWeight: FontWeight.w600,
                      color: AppColor.primaryColor,
                      fontSize: getDeviceType() == "ipad"?20:14.sp
                  ),
                  Utils.width(6.w),
                  SvgPicture.asset(ImageAssets.solidTickIcon,height: 18.h,width: 18.h,),



                ],
              )),
        ),
        Utils.height(30.h)

      ],
    );
  }
}
