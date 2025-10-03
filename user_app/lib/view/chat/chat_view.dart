import 'dart:developer';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:nightwatch/utils/extensions.dart';
import 'package:nightwatch/view/chat/chat_with_admin_view.dart';
import 'package:nightwatch/view/widget/common_button.dart';

import '../../res/colors/app_color.dart';
import 'package:badges/badges.dart' as badges;

import '../../utils/utils.dart';
import 'chat_screen.dart';

class ChatView extends StatefulWidget {
  const ChatView({super.key});

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  Stream<QuerySnapshot<Map<String, dynamic>>> getAllUsers(
      List<String> userIds) {
    log("message my users ${userIds}");
    return FirebaseFirestore.instance
        .collection("security")
        .where('uid', whereIn: userIds.isEmpty ? [''] : userIds)
        .snapshots();
  }

  Future<void> deleteChats(String collectionPath) async {
    log("message total path ${collectionPath}");
    final CollectionReference collectionReference =
        FirebaseFirestore.instance.collection(collectionPath);

    final QuerySnapshot snapshot = await collectionReference.get();

    for (DocumentSnapshot doc in snapshot.docs) {
      await doc.reference.delete();
    }

    // Delete the collection
    await collectionReference.parent!.delete(); // Deletes the parent collection
  }

  String getConversationID(String user, String security) =>
      security.hashCode <= user.hashCode
          ? '${security}_$user'
          : '${user}_${security}';

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24,vertical: 20),
          child: CommonButton(onPressed:(){
             Get.to(ChatWithAdminView(),transition: Transition.rightToLeft);
          }, loading: false, btnName: "Chat with Assistant", btnColor: AppColor.primaryColor, elevation: 10, txtColor: Colors.white),
        ),
        Expanded(
          child: StreamBuilder(
            stream: FirebaseFirestore.instance
                .collection("user")
                .doc(FirebaseAuth.instance.currentUser?.uid)
                .collection("my_user")
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Text('Error: ${snapshot.error}');
              } else if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasData && snapshot.data!.docs.isEmpty) {
                return  Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                      child: Text(
                    "No Security Available in Your Chat\n After sending your emergency the accepted security will be available in the page.",
                    style:
                        TextStyle(color: Colors.black, fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?20:13),
                    textAlign: TextAlign.center,
                  )),
                );
              } else {
                return StreamBuilder(
                  stream: getAllUsers(
                      snapshot.data?.docs.map((e) => e.id).toList() ?? []),
                  builder: (context, snapshot1) {
                    if (snapshot1.hasError) {
                      return Text('Error: ${snapshot1.error}');
                    } else if (snapshot1.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (snapshot1.hasData && snapshot1.data!.docs.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(
                            child: Text(
                          "No Security Available in Your Chat\n After sending your emergency the accepted security will be available in the page.",
                          style: TextStyle(
                              color: Colors.black, fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        )),
                      );
                    } else {
                      return ListView.builder(
                          shrinkWrap: true,
                          itemCount: snapshot1.data!.docs.length,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 20),
                          physics: const BouncingScrollPhysics(),
                          itemBuilder: (context, index) {
                            return Slidable(
                              endActionPane: ActionPane(
                                extentRatio: 0.3,
                                motion: BehindMotion(),
                                children: [
                                  SlidableAction(
                                    flex: 2,
                                    onPressed: (c) async {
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
                                                            fontSize:  getDeviceType()=="ipad"?20:14),
                                                        Utils.height(15.h),
                                                        "Are you sure you want to delete this security person from your chat?"
                                                            .apply(
                                                                fontWeight:
                                                                    FontWeight.w400,
                                                                color: Colors.black,
                                                                textAlign:
                                                                    TextAlign.center,
                                                                fontSize:  getDeviceType()=="ipad"?18:12),
                                                        Utils.height(20.h),
                                                        Row(
                                                          children: [
                                                            Expanded(
                                                                child: FilledButton(
                                                              onPressed: () async {
                                                                await FirebaseFirestore
                                                                    .instance
                                                                    .collection("user")
                                                                    .doc(FirebaseAuth
                                                                        .instance
                                                                        .currentUser!
                                                                        .uid)
                                                                    .collection(
                                                                        'my_user')
                                                                    .doc(snapshot1.data!
                                                                        .docs[index].id)
                                                                    .delete();
                                                                Navigator.pop(context);
                                                              },
                                                              child: "Yes".apply(
                                                                  fontWeight:
                                                                      FontWeight.w500,
                                                                  color: Colors.white,
                                                                  fontSize: 18),
                                                              style: FilledButton.styleFrom(
                                                                  backgroundColor:
                                                                      AppColor
                                                                          .primaryColor),
                                                            )),
                                                            Utils.width(20.w),
                                                            Expanded(
                                                                child: FilledButton(
                                                              onPressed: () {
                                                                Navigator.pop(context);
                                                              },
                                                              child: "No".apply(
                                                                  fontWeight:
                                                                      FontWeight.w500,
                                                                  color: Colors.black,
                                                                  fontSize: 18),
                                                              style: FilledButton
                                                                  .styleFrom(
                                                                      backgroundColor:
                                                                          Colors.grey),
                                                            )),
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
                                    backgroundColor: Colors.red,
                                    foregroundColor: Colors.white,
                                    icon: Icons.delete_forever,
                                    label: 'Delete',
                                  ),
                                ],
                              ),
                              child: Container(
                                padding: EdgeInsets.all(10),
                                margin: EdgeInsets.only(bottom: 10),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  color: Color(0xFFE1ECEF),
                                ),
                                child: ListTile(
                                  onTap: () {
                                    Get.to(() => ChatScreen(
                                          call: 'user',
                                          securityId:
                                              '${snapshot1.data!.docs[index]['uid']}',
                                          securityImage:
                                              '${snapshot1.data!.docs[index]['image']}',
                                          securityName:
                                              '${snapshot1.data!.docs[index]['name']}',
                                        ));
                                  },
                                  contentPadding: EdgeInsets.zero,
                                  leading: CachedNetworkImage(
                                    imageUrl: snapshot1.data!.docs[index]['image'],
                                    height: 50,
                                    width: 50,
                                    imageBuilder: (context, imageProvider) {
                                      return Container(
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          image: DecorationImage(
                                              image: imageProvider,
                                              fit: BoxFit.cover),
                                        ),
                                      );
                                    },
                                    errorWidget: (e, a, c) {
                                      return Image.asset("assets/images/avater.png");
                                    },
                                  ),
                                  title: Text(
                                    "${snapshot1.data!.docs[index]['name']}",
                                    style: TextStyle(
                                        color: AppColor.primaryColor,
                                        fontWeight: FontWeight.w700,
                                        fontSize:  getDeviceType()=="ipad"?20:16),
                                  ),
                                  trailing: Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    color: AppColor.primaryColor,
                                  ),
                                ),
                              ),
                            );
                          });
                    }
                  },
                );
              }
            },
          ),
        ),
      ],
    );
  }
}
