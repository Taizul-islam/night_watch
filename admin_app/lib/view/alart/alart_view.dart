import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nightwatchadmin/utils/utils.dart';
import 'package:nightwatchadmin/view/alart/widget/accepted_tabbar.dart';
import 'package:nightwatchadmin/view/alart/widget/completed_tabbar.dart';
import 'package:nightwatchadmin/view/alart/widget/pending_tabbar.dart';
import 'package:nightwatchadmin/view_models/controller/main/main_view_controller.dart';

import '../../res/colors/app_color.dart';

class AlartView extends StatefulWidget {
  const AlartView({super.key});

  @override
  State<AlartView> createState() => _AlartViewState();
}

class _AlartViewState extends State<AlartView> with SingleTickerProviderStateMixin{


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
                    controller: control.alerTabController,
                    tabs: [
                      Tab(text: "Pending",),
                      Tab(text: "Accepted",),
                      Tab(text: "Completed",),
                    ]);
              }
            ),
          ),
          Utils.height(15),
          Expanded(
            child: GetBuilder<MainViewController>(
              builder: (control) {
                return TabBarView(
                    controller: control.alerTabController,
                    children: [
                      PendingTabBar(),
                      AcceptedTabBar(),
                      CompletedTabBar()
                    ]
                );
              }
            ),
          )


        ],
      ),
    );
  }
}
