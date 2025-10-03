import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nightwatchadmin/utils/utils.dart';
import 'package:nightwatchadmin/view/alart/widget/accepted_tabbar.dart';
import 'package:nightwatchadmin/view/alart/widget/completed_tabbar.dart';
import 'package:nightwatchadmin/view/alart/widget/pending_tabbar.dart';
import 'package:nightwatchadmin/view/security_request/widget/canceled_tabbar.dart';
import 'package:nightwatchadmin/view/user_request/widget/completed_tabbar.dart';
import 'package:nightwatchadmin/view/user_request/widget/pending_tabbar.dart';
import 'package:nightwatchadmin/view_models/controller/main/main_view_controller.dart';
import 'package:shimmer/shimmer.dart';

import '../../res/colors/app_color.dart';

class UserPaymentView extends StatefulWidget {
  const UserPaymentView({super.key});

  @override
  State<UserPaymentView> createState() => _UserPaymentViewState();
}

class _UserPaymentViewState extends State<UserPaymentView> with SingleTickerProviderStateMixin{

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Utils.height(15),
          Container(
            height: 45.h,
            padding: EdgeInsets.all(3.h),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Color(0xFFAFAFAF),width: 0.5)
            ),
            child: GetBuilder<MainViewController>(
              builder: (control) {
                return TabBar(
                    dividerColor: Colors.transparent,
                    unselectedLabelColor: Color(0xFF949494),
                    labelColor: Colors.white,
                    labelStyle: GoogleFonts.plusJakartaSans(textStyle: TextStyle(
                      color: AppColor.whiteColor,
                      fontWeight: FontWeight.w600,
                      fontSize: getDeviceType()=="ipad"?20:14.sp,
                    ),),
                    unselectedLabelStyle: GoogleFonts.plusJakartaSans(textStyle: TextStyle(
                      color: AppColor.whiteColor,
                      fontWeight: FontWeight.w400,
                      fontSize: getDeviceType()=="ipad"?20:14.sp,
                    ),),
                    indicatorSize: TabBarIndicatorSize.tab,
                    indicatorColor: Colors.transparent,
                    indicator: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: AppColor.primaryColor),
                    controller: control.paymentTabController,
                    tabs: const [
                      Tab(text: "Pending",),
                      Tab(text: "Approved",),
                    ]);
              }
            ),
          ),
          Utils.height(15),
          Expanded(
            child: GetBuilder<MainViewController>(
              builder: (control) {
                return TabBarView(
                    controller: control.paymentTabController,
                    children: [
                      SubPendingTabBar(),
                      SubCompletedTabBar(),
                    ]
                );
              }
            ),
          )


        ],
      ),
    );
  }

  getStartDate(time, doc2) {
    if(doc2=="1 month"){
      DateTime tempDate1 = Timestamp.fromMillisecondsSinceEpoch(time).toDate().add(const Duration(days: 30));
      DateTime tempDate = Timestamp.fromMillisecondsSinceEpoch(time).toDate();
      DateTime now=Timestamp.now().toDate();
      var diff=now.difference(tempDate).inDays.abs();

      return "${tempDate.day}/${tempDate.month}/${tempDate.year}";

    }
    else if(doc2=="6 month"){
      DateTime tempDate1 = Timestamp.fromMillisecondsSinceEpoch(time).toDate().add(const Duration(days: 30*6));
      DateTime tempDate = Timestamp.fromMillisecondsSinceEpoch(time).toDate();
      // DateTime now=Timestamp.now().toDate().add(const Duration(days: 30*6));
      DateTime now=Timestamp.now().toDate();

      return "${tempDate.day}/${tempDate.month}/${tempDate.year}";
    }
    else if(doc2=="12 month"){
      DateTime tempDate1 = Timestamp.fromMillisecondsSinceEpoch(time).toDate().add(const Duration(days: 30*12));
      DateTime tempDate = Timestamp.fromMillisecondsSinceEpoch(time).toDate();
      DateTime now=Timestamp.now().toDate();
      var diff=now.difference(tempDate).inDays.abs();
      var diff1=now.difference(tempDate1).inDays.abs();
      var diffa=tempDate1.difference(now).inDays;

      return "${tempDate.day}/${tempDate.month}/${tempDate.year}";

    }

  }

  getEndDate(time, doc2) {
    if(doc2=="1 month"){
      DateTime tempDate1 = Timestamp.fromMillisecondsSinceEpoch(time).toDate().add(const Duration(days: 30));
      DateTime tempDate = Timestamp.fromMillisecondsSinceEpoch(time).toDate();
      DateTime now=Timestamp.now().toDate();
      var diff=now.difference(tempDate).inDays.abs();

      return "${tempDate1.day}/${tempDate1.month}/${tempDate1.year}";

    }
    else if(doc2=="6 month"){
      DateTime tempDate1 = Timestamp.fromMillisecondsSinceEpoch(time).toDate().add(const Duration(days: 30*6));
      DateTime tempDate = Timestamp.fromMillisecondsSinceEpoch(time).toDate();
      // DateTime now=Timestamp.now().toDate().add(const Duration(days: 30*6));
      DateTime now=Timestamp.now().toDate();

      return "${tempDate1.day}/${tempDate1.month}/${tempDate1.year}";
    }
    else if(doc2=="12 month"){
      DateTime tempDate1 = Timestamp.fromMillisecondsSinceEpoch(time).toDate().add(const Duration(days: 30*12));
      DateTime tempDate = Timestamp.fromMillisecondsSinceEpoch(time).toDate();
      DateTime now=Timestamp.now().toDate();
      var diff=now.difference(tempDate).inDays.abs();
      var diff1=now.difference(tempDate1).inDays.abs();
      var diffa=tempDate1.difference(now).inDays;

      return "${tempDate1.day}/${tempDate1.month}/${tempDate1.year}";

    }
  }
}
