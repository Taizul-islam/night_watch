
import 'dart:developer';
import 'dart:io';
import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nightwatch/utils/extensions.dart';
import 'package:nightwatch/utils/notification_api.dart';
import 'package:nightwatch/utils/utils.dart';
import 'package:nightwatch/view/alart/alart_view.dart';
import 'package:nightwatch/view/chat/chat_view.dart';
import 'package:nightwatch/view/community/community_view.dart';
import 'package:nightwatch/view/notification/notification_view.dart';
import 'package:nightwatch/view/profile/profile_view.dart';
import 'package:shimmer/shimmer.dart';

import '../../res/colors/app_color.dart';
import '../../view_models/controller/main/main_view_controller.dart';
import '../home/home_view.dart';

import 'package:badges/badges.dart' as badges;



class MainView extends StatefulWidget {
  const MainView(
      {super.key, });

  @override
  State<MainView> createState() => _MainViewState();
}

class _MainViewState extends State<MainView> {
  final con=Get.put(MainViewController());
  @override
  void initState() {
    NotificationAPI.init();
    NotificationAPI.firebaseMessagingInit();
    super.initState();
  }



  @override
  Widget build(BuildContext context) {

    return PopScope(
      canPop: false,
      onPopInvoked: (val){
        con.handleBackPress();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: const SystemUiOverlayStyle(
              statusBarColor: AppColor.whiteColor,
              systemNavigationBarColor: AppColor.whiteColor,
              systemNavigationBarDividerColor: AppColor.whiteColor,
              systemNavigationBarIconBrightness: Brightness.light,
              statusBarBrightness: Brightness.light,
              statusBarIconBrightness: Brightness.dark),
          child: GetBuilder<MainViewController>(
              builder: (controller) {
                return Scaffold(
                  backgroundColor: AppColor.whiteColor,
                  appBar: AppBar(
                    backgroundColor: AppColor.whiteColor,
                    foregroundColor: AppColor.whiteColor,
                    leading: controller.selectedIndex.value==4?SizedBox.shrink():Padding(
                      padding: const EdgeInsets.all(10),
                      child: InkWell(
                        onTap: (){
                          controller.selectTab(controller.pageKeys[4], 4,1,0);
                        },
                        child:CachedNetworkImage(
                          height: getDeviceType()=="ipad"?40:30,
                          width: getDeviceType()=="ipad"?40:30,
                          fit: BoxFit.cover,
                          imageUrl:  "${controller.image.value}",
                          placeholder: (context, url) => Shimmer.fromColors(baseColor: Color(0xFFF0F0F0).withOpacity(0.5),
                              highlightColor: Colors.grey[500]!, child: Container(
                                height: getDeviceType()=="ipad"?40:30,
                                width: getDeviceType()=="ipad"?40:30,
                                decoration: BoxDecoration(
                                    color: Color(0xFFF0F0F0).withOpacity(0.5),
                                    shape: BoxShape.circle
                                ),
                              )
                          ),
                          errorWidget: (context, url, error) =>
                              Image.asset("assets/images/avater.png"),
                          imageBuilder: (context, imageProvider) => Container(
                            height: getDeviceType()=="ipad"?40:30,
                            width: getDeviceType()=="ipad"?40:30,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              image: DecorationImage(
                                  image: imageProvider,
                                  fit: BoxFit.cover),
                            ),
                          ),
                        ),
                      ),
                    ),
                    centerTitle: true,
                    title: "${controller.selectedIndex.value==0?"Home":
                    controller.selectedIndex.value==1?"Chat":
                    controller.selectedIndex.value==2?"Alert":
                    controller.selectedIndex.value==3?"Community Chat":
                    controller.selectedIndex.value==4?"Profile":""}".apply(fontWeight: FontWeight.bold, color: AppColor.blackColor, fontSize: 18),
                    actions: [
                      StreamBuilder(
                          stream: FirebaseFirestore.instance.collection("notification").where("uid",isEqualTo: FirebaseAuth.instance.currentUser?.uid).snapshots(),
                          builder: (_,snapshot){
                            return GestureDetector(
                              onTap: (){
                                Get.to(NotificationView());
                              },
                              child: badges.Badge(
                                badgeContent: Text(snapshot.hasData?"${snapshot.data!.docs.length}":"0",style: TextStyle(fontSize: 10,color: Colors.white),),
                                showBadge: snapshot.hasData&&snapshot.data!.docs.length!=0,
                                child: Icon(Icons.notification_important_rounded,color: AppColor.primaryColor,),
                              ),
                            );
                          }),
                      SizedBox(width: 20,)
                    ],
                  ),
                  body: Stack(children: <Widget>[
                    _buildOffstageNavigator("page1"),
                    _buildOffstageNavigator("page2"),
                    _buildOffstageNavigator("page3"),
                    _buildOffstageNavigator("page4"),
                    _buildOffstageNavigator("page5"),
                  ]),
                  bottomNavigationBar: BottomNavigationBar(
                    backgroundColor: AppColor.whiteColor,
                    useLegacyColorScheme: false,
                    elevation: 10,
                    currentIndex: controller.selectedIndex.value,
                    selectedItemColor: AppColor.primaryColor,
                    unselectedItemColor: Colors.grey,
                    selectedLabelStyle: GoogleFonts.inter(textStyle: TextStyle(color: AppColor.primaryColor,fontSize: getDeviceType()=="ipad"?20:15)),
                    unselectedLabelStyle: GoogleFonts.inter(textStyle: TextStyle(color: Colors.grey,fontSize: getDeviceType()=="ipad"?18:13)),
                    onTap: (index){
                      controller.selectTab(controller.pageKeys[index], index,1,0);

                    }, items: [
                      BottomNavigationBarItem(icon: Icon(Icons.home_rounded,color: controller.selectedIndex.value==0?AppColor.primaryColor:Colors.grey,size: getDeviceType()=="ipad"?30:20,),label: "Home",
                      backgroundColor: AppColor.whiteColor),
                      BottomNavigationBarItem(icon: Icon(Icons.chat,color: controller.selectedIndex.value==1?AppColor.primaryColor:Colors.grey,size: getDeviceType()=="ipad"?30:20,),label: "Chat",backgroundColor: AppColor.whiteColor),
                      BottomNavigationBarItem(icon: Icon(Icons.add_alert_outlined,color: controller.selectedIndex.value==2?AppColor.primaryColor:Colors.grey,size: getDeviceType()=="ipad"?30:20,),label: "Alert",
                      backgroundColor: AppColor.whiteColor),
                      BottomNavigationBarItem(icon: Icon(Icons.group,color: controller.selectedIndex.value==3?AppColor.primaryColor:Colors.grey,size: getDeviceType()=="ipad"?30:20,),label: "Community",
                      backgroundColor: AppColor.whiteColor),
                      BottomNavigationBarItem(icon: Icon(Icons.person,color: controller.selectedIndex.value==4?AppColor.primaryColor:Colors.grey,size: getDeviceType()=="ipad"?30:20,),label: "Profile",
                      backgroundColor: AppColor.whiteColor),
                  ],
                    showUnselectedLabels: true,
                    showSelectedLabels: true,
                  ),






                );
              }
          )
      ),
    );
  }

  Widget _buildOffstageNavigator(String tabItem) {
    return GetBuilder<MainViewController>(
      builder: (controller) {
        return Offstage(
          offstage: controller.currentPage.value != tabItem,
          child: TabNavigator(
            navigatorKey: controller.navigatorKeys[tabItem]!,
            tabItem: tabItem,
          ),
        );
      }
    );
  }
}

class TabNavigator extends StatelessWidget {
  TabNavigator({super.key, required this.navigatorKey, required this.tabItem});

  final GlobalKey<NavigatorState> navigatorKey;
  final String tabItem;
  late Widget child;

  @override
  Widget build(BuildContext context) {
    if (tabItem == "page1") {
      child = const HomeView();
    } else if (tabItem == "page2") {
      child = const ChatView();
    } else if (tabItem == "page3") {
      child = const AlartView();
    }
    else if (tabItem == "page4") {
      child = const CommunityView();
    }
    else if (tabItem == "page5") {
      child = const ProfileView();
    }

    return Navigator(
      key: navigatorKey,
      onGenerateRoute: (routeSettings) {
        return MaterialPageRoute(builder: (context) => child);
      },
    );
  }
}

class BlurryEffect extends StatelessWidget {
  final double opacity;
  final double blurry;
  final Color shade;

  BlurryEffect(this.opacity, this.blurry, this.shade);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
      ),
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurry, sigmaY: blurry),
          child: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
                color: shade.withOpacity(opacity),
                borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ),
    );
  }
}
