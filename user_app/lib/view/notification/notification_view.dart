import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:nightwatch/utils/extensions.dart';
import 'package:nightwatch/view/chat/chat_screen.dart';
import 'package:nightwatch/view/intro/intro_view.dart';
import 'package:nightwatch/view_models/controller/main/main_view_controller.dart';
import '../../res/assets/image_assets.dart';
import '../../res/colors/app_color.dart';
import '../../utils/utils.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../chat/chat_with_admin_view.dart';
import '../main/main_view.dart';
import '../map/directional_map.dart';

class NotificationView extends StatefulWidget {
  const NotificationView({super.key});

  @override
  State<NotificationView> createState() => _NotificationViewState();
}

class _NotificationViewState extends State<NotificationView> {
  final controller = Get.put(MainViewController());

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion(
      value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: AppColor.whiteColor,
          systemNavigationBarDividerColor: AppColor.whiteColor,
          systemNavigationBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
          statusBarIconBrightness: Brightness.dark),
      child: Scaffold(
          backgroundColor: AppColor.whiteColor,
          appBar: AppBar(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            elevation: 0,
            foregroundColor: Colors.white,
            shadowColor: Colors.transparent,
            automaticallyImplyLeading: false,
            title: "Notifications".apply(
                fontWeight: FontWeight.w400,
                color: AppColor.primaryColor,
                fontSize: 22),
            actions: [
              InkWell(
                onTap: () {
                  Get.back();
                },
                child: SvgPicture.asset(
                  ImageAssets.closeIcon,
                  height: 20.h,
                  width: 20.h,
                  color: Colors.black,
                ),
              ),
              Utils.width(24)
            ],
          ),
          body: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("notification")
                  .where("uid",
                      isEqualTo: FirebaseAuth.instance.currentUser?.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Text('Error: ${snapshot.error}');
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasData && snapshot.data!.docs.isEmpty) {
                  return const Center(
                      child: Text(
                    "No Notification",
                    style: TextStyle(
                        color: Colors.black, fontWeight: FontWeight.bold),
                  ));
                }
                return Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextButton(
                        onPressed: () async {
                          final batch = FirebaseFirestore.instance.batch();
                          var pushNotificiations = await FirebaseFirestore
                              .instance
                              .collection("notification")
                              .where("uid",
                                  isEqualTo:
                                      FirebaseAuth.instance.currentUser?.uid)
                              .get();
                          for (var doc in pushNotificiations.docs) {
                            batch.delete(doc.reference);
                          }
                          batch.commit();
                        },
                        child: "   Mark all as read".apply(
                            fontWeight: FontWeight.w400,
                            color: AppColor.primaryColor,
                            fontSize: getDeviceType() == "ipad" ? 20 : 12)),
                    Utils.height(10.h),
                    Expanded(
                      child: Column(
                        children: [
                          Expanded(
                            child: ListView.separated(
                                padding: EdgeInsets.only(
                                    left: 24, right: 24, top: 0, bottom: 20.h),
                                itemBuilder: (context, index) {
                                  return GestureDetector(
                                    onTap: () async {
                                      if (snapshot.data!.docs[index]['type'] ==
                                          "admin") {
                                        Utils.snackBar("Message",
                                            "This message was from admin to you");
                                      } else if (snapshot.data!.docs[index]
                                              ['type'] ==
                                          "community") {
                                        Navigator.pop(context);
                                        controller.selectTab("page4", 3, 1, 0);
                                      } else if (snapshot.data!.docs[index]
                                              ['type'] ==
                                          "admin_login") {
                                        await FirebaseAuth.instance.signOut();
                                        Get.offAll(IntroView(),
                                            transition: Transition.fade);
                                      } else if (snapshot.data!.docs[index]
                                              ['type'] ==
                                          "notice") {
                                        Navigator.pop(context);
                                        controller.selectTab("page5", 4, 1, 0);
                                      } else if (snapshot.data!.docs[index]
                                              ['type'] ==
                                          "complete") {
                                        Navigator.pop(context);
                                        controller.selectTab("page3", 2, 2, 2);
                                      } else if (snapshot.data!.docs[index]
                                              ['type'] ==
                                          "chat") {
                                        Get.to(ChatScreen(
                                            securityId: snapshot.data!
                                                .docs[index]['securityId'],
                                            call: "user",
                                            securityImage: snapshot.data!
                                                .docs[index]['securityImage'],
                                            securityName: snapshot.data!
                                                .docs[index]['securityName']));
                                      } else if (snapshot.data!.docs[index]
                                              ['type'] ==
                                          "alert_accept") {
                                        Navigator.pop(context);
                                        controller.selectTab("page3", 2, 2, 1);
                                        Get.to(DirectionalMap(
                                            userImage: "",
                                            userName: "",
                                            docID: ""));
                                      } else if (snapshot.data!.docs[index]
                                              ['type'] ==
                                          "payment_request") {
                                        await FirebaseAuth.instance.signOut();
                                        Get.offAll(IntroView(),
                                            transition: Transition.fade);
                                      } else if (snapshot.data!.docs[index]
                                              ['type'] ==
                                          "chat_assistant") {
                                        Get.to(ChatWithAdminView(),
                                            transition: Transition.rightToLeft);
                                      } else if (snapshot.data!.docs[index]
                                              ['type'] ==
                                          "alert") {
                                        Navigator.pop(context);
                                        controller.selectTab("page3", 2, 2, 1);
                                      }
                                      else if (snapshot.data!.docs[index]
                                      ['type'] ==
                                          "back_deleted_home") {
                                        Get.to(MainView(),transition: Transition.fade);
                                      }

                                      FirebaseFirestore.instance
                                          .collection("notification")
                                          .doc(snapshot.data!.docs[index].id)
                                          .delete();
                                    },
                                    child: Dismissible(
                                      key: Key(snapshot.data!.docs[index].id),
                                      confirmDismiss: (val) async {
                                        FirebaseFirestore.instance
                                            .collection("notification")
                                            .doc(snapshot.data!.docs[index].id)
                                            .delete();
                                        return true;
                                      },
                                      child: Container(
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            CircleAvatar(
                                              backgroundColor:
                                                  Colors.grey.withOpacity(0.4),
                                              radius: 25.r,
                                              child: Icon(
                                                Icons.notifications_active,
                                                size: 40,
                                              ),
                                            ),
                                            Utils.width(15.w),
                                            Expanded(
                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                        child: "${snapshot.data!.docs[index]['title']}".apply(
                                                            fontWeight:
                                                                FontWeight.w400,
                                                            color: AppColor
                                                                .primaryColor,
                                                            fontSize:
                                                                getDeviceType() ==
                                                                        "ipad"
                                                                    ? 20
                                                                    : 12),
                                                      ),
                                                      "${getAgoTimeFCM(snapshot.data!.docs[index]['time'])}"
                                                          .apply(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                              color: AppColor
                                                                  .dark5Color,
                                                              fontSize:
                                                                  getDeviceType() ==
                                                                          "ipad"
                                                                      ? 18
                                                                      : 12),
                                                    ],
                                                  ),
                                                  Utils.height(4.h),
                                                  "${snapshot.data!.docs[index]['body']}"
                                                      .apply(
                                                          fontWeight:
                                                              FontWeight.w400,
                                                          color: AppColor
                                                              .primaryColor,
                                                          fontSize:
                                                              getDeviceType() ==
                                                                      "ipad"
                                                                  ? 18
                                                                  : 12),
                                                ],
                                              ),
                                            )
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                                separatorBuilder: (context, index) {
                                  return Padding(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 5),
                                    child: Divider(),
                                  );
                                },
                                itemCount: snapshot.data!.docs.length),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              })),
    );
  }

  getAgoTime(String? createdAt) {
    DateTime tempDate = DateFormat("yyyy-MM-ddThh:mm:ss")
        .parse(createdAt ?? "0000-00-00T00:00:00", true)
        .toLocal();
    return timeago.format(tempDate);
  }
}
