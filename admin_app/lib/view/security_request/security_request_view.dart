import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nightwatchadmin/utils/utils.dart';
import 'package:nightwatchadmin/view/security_request/widget/canceled_tabbar.dart';
import 'package:nightwatchadmin/view/security_request/widget/completed_tabbar.dart';
import 'package:nightwatchadmin/view/security_request/widget/pending_tabbar.dart';

import '../../res/colors/app_color.dart';

class SecurityRequestView extends StatefulWidget {
  const SecurityRequestView({super.key});

  @override
  State<SecurityRequestView> createState() => _SecurityRequestViewState();
}

class _SecurityRequestViewState extends State<SecurityRequestView> with SingleTickerProviderStateMixin{
  late TabController tabController;

  @override
  void initState() {
    tabController=TabController(length: 3, vsync: this);
    super.initState();
  }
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
            child: TabBar(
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
                controller: tabController,
                tabs: [
                  Tab(text: "Pending",),
                  Tab(text: "Completed",),
                  Tab(text: "Canceled",),
                ]),
          ),
          Utils.height(15),
          Expanded(
            child: TabBarView(
                controller: tabController,
                children: [
                  SecurityPendingTabBar(),
                  SecurityCompletedTabBar(),
                  SecurityCanceledTabBar(),
                ]
            ),
          )


        ],
      ),
    );
  }
}
