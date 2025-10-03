import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nightwatchadmin/utils/utils.dart';
import 'package:nightwatchadmin/view/admin/alart/widget/accepted_tabbar.dart';
import 'package:nightwatchadmin/view/admin/alart/widget/completed_tabbar.dart';
import 'package:nightwatchadmin/view/admin/alart/widget/pending_tabbar.dart';
import 'package:nightwatchadmin/view/admin/all_admin/widget/accepted_tabbar.dart';
import 'package:nightwatchadmin/view/admin/all_admin/widget/canceled_tabbar.dart';
import 'package:nightwatchadmin/view/admin/all_admin/widget/pending_tabbar.dart';
import 'package:nightwatchadmin/view/alart/widget/accepted_tabbar.dart';
import 'package:nightwatchadmin/view/alart/widget/completed_tabbar.dart';
import 'package:nightwatchadmin/view/alart/widget/pending_tabbar.dart';

import '../../../res/assets/image_assets.dart';
import '../../../res/colors/app_color.dart';


class AllAdminView extends StatefulWidget {
  const AllAdminView({super.key});

  @override
  State<AllAdminView> createState() => _AllAdminViewState();
}

class _AllAdminViewState extends State<AllAdminView> with SingleTickerProviderStateMixin{
  late TabController tabController;

  @override
  void initState() {
    tabController=TabController(length: 3, vsync: this);
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion(
      value: const SystemUiOverlayStyle(
          statusBarColor: AppColor.whiteColor,
          systemNavigationBarColor: AppColor.whiteColor,
          systemNavigationBarDividerColor: AppColor.whiteColor,
          systemNavigationBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.light,
          statusBarIconBrightness: Brightness.dark),
      child: Scaffold(
        backgroundColor: AppColor.whiteColor,
        appBar: AppBar(
          backgroundColor: AppColor.whiteColor,
          foregroundColor: AppColor.whiteColor,
          centerTitle: true,
          title: const Text("All Admins",style: TextStyle(color: AppColor.primaryColor,fontWeight: FontWeight.bold,fontSize: 18),),
          leading: IconButton(
            onPressed: (){
              Navigator.pop(context);
            },
            icon: SvgPicture.asset(ImageAssets.arrowBackIcon),
          ),
        ),
        body: Padding(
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
                      Tab(text: "Accepted",),
                      Tab(text: "Cancelled",),
                    ]),
              ),
              Utils.height(15),
              Expanded(
                child: TabBarView(
                    controller: tabController,
                    children: [
                      AllAdminPendingTabBar(),
                      AllAdminAcceptedTabBar(),
                      AllAdminCanceledTabBar()
                    ]
                ),
              )


            ],
          ),
        ),
      ),
    );
  }
}
