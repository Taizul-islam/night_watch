
import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nightwatchadmin/utils/extensions.dart';
import 'package:nightwatchadmin/utils/notification_api.dart';
import 'package:nightwatchadmin/view/alart/alart_view.dart';
import 'package:nightwatchadmin/view/community/community_view.dart';
import 'package:nightwatchadmin/view/history/history_view.dart';
import 'package:nightwatchadmin/view/profile/profile_view.dart';
import 'package:nightwatchadmin/view/security_request/security_request_view.dart';
import 'package:nightwatchadmin/view/user_request/user_payment_view.dart';

import '../../res/colors/app_color.dart';
import '../../utils/utils.dart';
import '../../view_models/controller/main/main_view_controller.dart';
import '../home/home_view.dart';

import 'package:badges/badges.dart' as badges;

import '../notification/notification_view.dart';



class MainView extends StatefulWidget {
  final int userType;
  const MainView(
      {super.key,required this.userType});

  @override
  State<MainView> createState() => _MainViewState();
}

class _MainViewState extends State<MainView> {
  final con=Get.put(MainViewController());
  @override
  void initState() {
    con.setUserTypeId(widget.userType);
    NotificationAPI.init();
    NotificationAPI.firebaseMessagingInit();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (val,a){
        con.handleBackPress();
      },
      child: Stack(
        children: [
          GetBuilder<MainViewController>(
            builder: (controller) {
              return PopScope(
                child: AnnotatedRegion<SystemUiOverlayStyle>(
                    value:  SystemUiOverlayStyle(
                        statusBarColor:controller.selectedIndex.value==0?Colors.transparent: AppColor.whiteColor,
                        systemNavigationBarColor: AppColor.whiteColor,
                        systemNavigationBarDividerColor: AppColor.whiteColor,
                        systemNavigationBarIconBrightness: Brightness.light,
                        statusBarBrightness: Brightness.light,
                        statusBarIconBrightness: Brightness.dark),
                    child: Scaffold(
                      backgroundColor: AppColor.whiteColor,
                      appBar: controller.selectedIndex.value!=0?AppBar(
                        backgroundColor:  AppColor.whiteColor,
                        foregroundColor: AppColor.whiteColor,
                        leading: controller.selectedIndex.value==4?SizedBox.shrink():Padding(
                          padding: const EdgeInsets.all(10),
                          child: InkWell(
                            onTap: (){
                              controller.selectTab(controller.pageKeys[4], 4,1);
                            },
                            child: CircleAvatar(
                              backgroundColor: Color(0xFFf7f7f7),
                              backgroundImage: AssetImage("assets/images/sp_logo.png"),
                              radius: 15,
                            ),
                          ),
                        ),
                        centerTitle: true,
                        title: "${controller.selectedIndex.value==0?"Home":
                        controller.selectedIndex.value==1?"${widget.userType==1||widget.userType==3?"Payments":"Request"}":
                        controller.selectedIndex.value==2?"${widget.userType==1||widget.userType==3?"Security Request":"History"}":
                        controller.selectedIndex.value==3?"Community Chat":
                        controller.selectedIndex.value==4?"${widget.userType==1||widget.userType==3?"More":"Profile"}":""}".apply(fontWeight: FontWeight.bold, color: AppColor.blackColor, fontSize: 18),
                        actions: [
                          StreamBuilder(
                              stream: FirebaseFirestore.instance.collection("notification").where("uid",isEqualTo: FirebaseAuth.instance.currentUser?.uid).snapshots(),
                              builder: (_,snapshot){
                                return GestureDetector(
                                  onTap: (){
                                    Get.to(NotificationView());
                                  },
                                  child: badges.Badge(
                                    badgeContent: Text(snapshot.hasData?"${snapshot.data!.docs.length}":"0",style: TextStyle(fontSize: 12,color: Colors.white),),
                                    showBadge: snapshot.hasData&&snapshot.data!.docs.length!=0,
                                    ignorePointer: true,
                                    child: Icon(Icons.notification_important_rounded,color: AppColor.primaryColor,),
                                  ),
                                );
                              }),
                          SizedBox(width: 20,)
                        ],
                      ):null,
                      body: Stack(children: <Widget>[
                        _buildOffstageNavigator("page1",widget.userType),
                        _buildOffstageNavigator("page2",widget.userType),
                        _buildOffstageNavigator("page3",widget.userType),
                        _buildOffstageNavigator("page4",widget.userType),
                        _buildOffstageNavigator("page5",widget.userType),
                        controller.selectedIndex.value==0?SafeArea(
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 10,vertical: 10),
                            margin: EdgeInsets.symmetric(horizontal: 24,vertical: 10),
                            decoration: BoxDecoration(
                              color: Colors.grey.withOpacity(0.5),
                              borderRadius: BorderRadius.circular(30)

                            ),
                            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                InkWell(
                                  onTap: (){
                                    controller.selectTab(controller.pageKeys[4], 4,1);
                                  },
                                  child: CircleAvatar(
                                    backgroundColor: Colors.grey,
                                    backgroundImage: AssetImage("assets/images/sp_logo.png"),
                                    radius: 15,
                                  ),
                                ),
                                "Home".apply(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18),

                                Row(
                                  children: [
                                    StreamBuilder(
                                        stream: FirebaseFirestore.instance.collection("notification").where("uid",isEqualTo: FirebaseAuth.instance.currentUser?.uid).snapshots(),
                                        builder: (_,snapshot){
                                          return GestureDetector(
                                            onTap: (){
                                              Get.to(NotificationView());
                                            },
                                            child: badges.Badge(
                                              badgeContent: Text(snapshot.hasData?"${snapshot.data!.docs.length}":"0",style: TextStyle(fontSize: 12,color: Colors.white),),
                                              showBadge: snapshot.hasData&&snapshot.data!.docs.length!=0,
                                              ignorePointer: true,
                                              child: Icon(Icons.notification_important_rounded,color: AppColor.whiteColor,),
                                            ),
                                          );
                                        }),
                                    SizedBox(width: 10,),
                                    SizedBox(
                                      height: 30,
                                      width: 30,
                                      child: PopupMenuButton<int>(
                                        iconSize: 20,

                                        icon: Icon(Icons.more_vert,color: Colors.white,),
                                        itemBuilder: (context) => [
                                          // popupmenu item 1
                                          PopupMenuItem(
                                              value: 1,
                                              // row has two child icon and text.
                                              child:  Text("None")

                                          ),
                                          // popupmenu item 2
                                          PopupMenuItem(
                                              value: 2,
                                              // row has two child icon and text
                                              child: Text("Normal")
                                          ),
                                          PopupMenuItem(
                                              value: 3,
                                              // row has two child icon and text
                                              child:  Text("Satellite")
                                          ),
                                          PopupMenuItem(
                                              value: 4,
                                              // row has two child icon and text
                                              child: Text("Terrain")
                                          ),
                                          PopupMenuItem(
                                              value: 5,
                                              // row has two child icon and text
                                              child: Text("Hybrid")
                                          ),
                                        ],
                                        offset: Offset(0, 20),
                                        color: Colors.white,
                                        elevation: 4,
                                        onSelected: (val){
                                          if(val==1){
                                            controller.setGoogleMapStyle(MapType.none);

                                          }
                                          if(val==2){
                                            controller.setGoogleMapStyle(MapType.normal);

                                          }
                                          if(val==3){
                                            controller.setGoogleMapStyle(MapType.satellite);

                                          }
                                          if(val==4){
                                            controller.setGoogleMapStyle(MapType.terrain);

                                          }if(val==5){
                                            controller.setGoogleMapStyle(MapType.hybrid);

                                          }




                                        },
                                      ),
                                    ),

                                  ],
                                ),

                              ],
                            ),
                          ),
                        ):SizedBox.shrink()

                      ]),
                      bottomNavigationBar: Obx(()=>BottomNavigationBar(
                        backgroundColor: AppColor.whiteColor,
                        useLegacyColorScheme: false,
                        elevation: 10,
                        currentIndex: controller.selectedIndex.value,
                        selectedItemColor: AppColor.primaryColor,
                        unselectedItemColor: Colors.grey,
                        selectedLabelStyle: GoogleFonts.inter(textStyle: TextStyle(color: AppColor.primaryColor,fontSize: getDeviceType()=="ipad"?20:13)),
                        unselectedLabelStyle: GoogleFonts.inter(textStyle: TextStyle(color: Colors.grey,fontSize: getDeviceType()=="ipad"?18:12)),
                        onTap: (index){
                          controller.selectTab(controller.pageKeys[index], index,1);

                        }, items: [
                        BottomNavigationBarItem(icon: Icon(Icons.home_rounded,color: controller.selectedIndex.value==0?AppColor.primaryColor:Colors.grey,size: getDeviceType()=="ipad"?30:20,),label: "Home",
                            backgroundColor: AppColor.whiteColor),
                        BottomNavigationBarItem(icon: widget.userType==2?Image.asset("assets/images/warning.png",height:  getDeviceType()=="ipad"?20:20,width:  getDeviceType()=="ipad"?30:20,color: controller.selectedIndex.value==1?AppColor.primaryColor:Colors.grey,):Icon(Icons.supervised_user_circle_outlined,color: controller.selectedIndex.value==1?AppColor.primaryColor:Colors.grey,size: getDeviceType()=="ipad"?30:20,),label: widget.userType==1||widget.userType==3?"Payments":"Request",backgroundColor: AppColor.whiteColor),
                        BottomNavigationBarItem(icon: Icon(widget.userType==1||widget.userType==3?Icons.security:Icons.history,color: controller.selectedIndex.value==2?AppColor.primaryColor:Colors.grey,size: getDeviceType()=="ipad"?30:20,),label: "${widget.userType==1||widget.userType==3?"Security":"History"}",
                            backgroundColor: AppColor.whiteColor),
                        BottomNavigationBarItem(icon: Icon(Icons.group,color: controller.selectedIndex.value==3?AppColor.primaryColor:Colors.grey,size: getDeviceType()=="ipad"?30:20,),label: "Community",
                            backgroundColor: AppColor.whiteColor),
                        BottomNavigationBarItem(icon: Icon(widget.userType==1||widget.userType==3?Icons.more:Icons.person,color: controller.selectedIndex.value==4?AppColor.primaryColor:Colors.grey,size: getDeviceType()=="ipad"?30:20,),label: "${widget.userType==1||widget.userType==3?"More":"Profile"}",
                            backgroundColor: AppColor.whiteColor),
                      ],
                        showUnselectedLabels: true,
                        showSelectedLabels: true,
                      )),





                    )
                ),
              );
            }
          ),
          // GetBuilder<MainViewController>(
          //     builder: (controller) {
          //       return Visibility(
          //           visible: controller.locationEnabled.isFalse,
          //           child: BlurryEffect(0, 2, Color(0xFF0F0F0F).withOpacity(0.4)));
          //     }
          // ),
          // GetBuilder<MainViewController>(
          //     builder: (controller) {
          //       return Visibility(
          //           visible: controller.locationLoading.isTrue,
          //           child: Center(
          //             child: CircularProgressIndicator(color: Colors.white,),
          //           ));
          //     }
          // )

        ],
      ),
    );
  }

  Widget _buildOffstageNavigator(String tabItem,int userType) {
    return GetBuilder<MainViewController>(
      builder: (controller) {
        return Offstage(
          offstage: controller.currentPage.value != tabItem,
          child: TabNavigator(
            navigatorKey: controller.navigatorKeys[tabItem]!,
            tabItem: tabItem, userType: userType,
          ),
        );
      }
    );
  }

}

class TabNavigator extends StatelessWidget {
  TabNavigator({super.key, required this.navigatorKey, required this.tabItem,required this.userType});

  final GlobalKey<NavigatorState> navigatorKey;
  final String tabItem;
  late Widget child;
  int userType;

  @override
  Widget build(BuildContext context) {
    if (tabItem == "page1") {
      child =  HomeView();
    } else if (tabItem == "page2"&&userType==2) {
      child = const AlartView();
    }
    else if (tabItem == "page2"&&(userType==1||userType==3)) {
      child = const UserPaymentView();
    }
    else if (tabItem == "page3"&&userType==2) {
      child = const HistoryView();
    }
    else if (tabItem == "page3"&&(userType==1||userType==3)) {
      child = const SecurityRequestView();
    }
    else if (tabItem == "page4") {
      child =  CommunityView(userType: userType,);
    }
    else if (tabItem == "page5") {
      child =  ProfileView(userType: userType,);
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
