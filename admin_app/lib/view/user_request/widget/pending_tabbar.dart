
import 'dart:convert';
import 'dart:io';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:http/http.dart' as http;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:nightwatchadmin/utils/extensions.dart';
import 'package:shimmer/shimmer.dart';

import '../../../res/colors/app_color.dart';
import '../../../utils/access_token_firebase.dart';
import '../../../utils/utils.dart';
import '../../widget/common_button.dart';

class SubPendingTabBar extends StatelessWidget {
  const SubPendingTabBar({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection("subscription").where("status",isEqualTo: "Pending").snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Text('Error: ${snapshot.error}');
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return  const Center(child: CircularProgressIndicator());
          }
          if(snapshot.hasData&&snapshot.data!.docs.isEmpty){
            return  Center(child: Text("No Pending Payment Request",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?20:18),));
          }
          return
            getDeviceType() == "ipad"
                ? StaggeredGridView.countBuilder(
                crossAxisCount: 12,
                itemCount: snapshot.data!.docs.length,
                padding: EdgeInsets.symmetric(horizontal: 24,vertical: 20),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Container(
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          color: Color(0xFFf7f7f7)
                      ),
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          Row(
                            children: [
                              CachedNetworkImage(
                                height: 50,
                                width: 50,
                                fit: BoxFit.fill,
                                imageUrl:  "${snapshot.data!.docs[index]['image']}",
                                placeholder: (context, url) => Shimmer.fromColors(baseColor: Color(0xFFF0F0F0).withOpacity(0.5),
                                    highlightColor: Colors.grey[500]!, child: Container(
                                      height: 50,
                                      width: 50,
                                      decoration: BoxDecoration(
                                          color: Color(0xFFF0F0F0).withOpacity(0.5),
                                          shape: BoxShape.circle
                                      ),
                                    )
                                ),
                                errorWidget: (context, url, error) =>
                                    Image.asset("assets/images/avater.png"),
                                imageBuilder: (context, imageProvider) => Container(
                                  height: 50,
                                  width: 50,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    image: DecorationImage(
                                        image: imageProvider,
                                        fit: BoxFit.fill),
                                  ),
                                ),
                              ),

                              const SizedBox(width: 20,),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text("${snapshot.data!.docs[index]['name']==null?"Anonymous Apple User":"${snapshot.data!.docs[index]['name']}"}",style:  TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?20:18),),
                                    Text("${snapshot.data!.docs[index]['email']}",style:  TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?18:18),),
                                  ],
                                ),
                              )

                            ],
                          ),
                          const SizedBox(height: 20,),

                          Text("Payment Status : ${snapshot.data!.docs[index]['status']??""}",style:  TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?18:18),),
                          const SizedBox(height: 10,),
                          Text("Package Type : ${snapshot.data!.docs[index]['type'].toString().toUpperCase()}",style:  TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?18:18),),
                          const SizedBox(height: 10,),
                          Text("Total Paid : \$${snapshot.data!.docs[index]['price'].toString().toUpperCase()}",style:  TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?18:18),),
                          const SizedBox(height: 10,),
                          Text.rich(TextSpan(text: "", children: [
                            TextSpan(
                                text: "Started at :",
                                style: GoogleFonts.roboto(textStyle:TextStyle(
                                    fontWeight: FontWeight.w400,
                                    color: AppColor.primaryColor,
                                    fontSize: getDeviceType()=="ipad"?18:12 ) )),
                            TextSpan(
                              text: "${getStartDate(snapshot.data!.docs[index]['start_time'],snapshot.data!.docs[index]['type'])}",
                              style: GoogleFonts.roboto(textStyle:TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF061c33),
                                  fontSize: getDeviceType()=="ipad"?18:12) ),
                            ),


                          ])),
                          const SizedBox(height: 10,),
                          Text.rich(TextSpan(text: "", children: [
                            TextSpan(
                                text: "Expires on :",
                                style: GoogleFonts.roboto(textStyle:TextStyle(
                                    fontWeight: FontWeight.w400,
                                    color:AppColor.primaryColor,
                                    fontSize: getDeviceType()=="ipad"?18:12 ) )),
                            TextSpan(
                              text: "${getEndDate(snapshot.data!.docs[index]['start_time'],snapshot.data!.docs[index]['type'])}",
                              style: GoogleFonts.roboto(textStyle:TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF061c33),
                                  fontSize: getDeviceType()=="ipad"?18:12) ),
                            ),


                          ])),
                          SizedBox(height: 10,),
                          CommonButton(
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
                                              "Are you sure you want to approve this payment request?"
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
                                                        CollectionReference users = FirebaseFirestore.instance.collection('subscription');
                                                        users.doc(snapshot.data!.docs[index]['uid']).update({
                                                          "status":"Complete",
                                                          "start_time":Timestamp.now().millisecondsSinceEpoch,
                                                        });
                                                        CollectionReference users1 = FirebaseFirestore.instance.collection('user');
                                                        users1.doc(snapshot.data!.docs[index]['uid']).update(
                                                            {"time":Timestamp.now().millisecondsSinceEpoch,"status":3});
                                                        var sec_token=await FirebaseFirestore.instance.collection("user").doc(snapshot.data!.docs[index]['uid']).get();

                                                        AccessTokenFirebase accessTokenFirebase = AccessTokenFirebase();
                                                        String token = await accessTokenFirebase.getAccessToken();
                                                        Map<String, String> headers = {
                                                          HttpHeaders.contentTypeHeader: 'application/json',
                                                          HttpHeaders.authorizationHeader: 'Bearer ${token}'
                                                        };


                                                        var body= {
                                                          "message":{
                                                            "notification": {
                                                              "title": "Congratulations!",
                                                              "body": "Admin has accepted your payment request you have now full access of the app. Please login",
                                                              "image": "",
                                                            },
                                                            "android": {
                                                              "notification": {
                                                                "sound": "default",
                                                                "channel_id": "nightwatch"
                                                              }
                                                            },
                                                            "data":{
                                                              "type":"admin_login",
                                                              "title": "Congratulations!",
                                                              "body": "Admin has accepted your payment request you have now full access of the app. Please login",
                                                              "image": "",
                                                              "securityId":"",
                                                              "securityName":"",
                                                              "securityImage":"",
                                                              "userImage":"",
                                                              "userName":"",
                                                              "userId":"",
                                                              "uid":snapshot.data!.docs[index]['uid']
                                                            },
                                                            "apns": {
                                                              "payload": {
                                                                "aps": {
                                                                  "sound": "default",
                                                                  'badge':1,
                                                                  "alert":{
                                                                    "title": "Congratulations!",
                                                                    "body": "Admin has accepted your payment request you have now full access of the app. Please login",
                                                                    "image": "",
                                                                  }
                                                                }
                                                              },
                                                              "headers": {
                                                                "apns-priority": "5"
                                                              },
                                                            },
                                                            "token": "${sec_token.data()!['token']}"
                                                          }

                                                        };

                                                        http.post(Uri.parse(sendNotificationUrl),headers: headers,body: jsonEncode(body));

                                                        Navigator.pop(context);
                                                        Utils.snackBar("Message", "Approved");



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
                                      );
                                    });


                              },
                              loading: false,
                              btnName: "Approve",
                              btnColor: Colors.green,
                              elevation: 10,
                              txtColor: Colors.white)





                        ],
                      ),
                    ),
                  );
                },
                staggeredTileBuilder: (int index) {
                  return const StaggeredTile.fit(6);
                })
                :
            ListView.builder(
            itemCount: snapshot.data!.docs.length,
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(horizontal: 0),
            itemBuilder: (context, index) {
              return Container(
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    color: const Color(0xFFf7f7f7)
                ),
                padding: const EdgeInsets.all(10),
                margin: const EdgeInsets.only(bottom: 10),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Row(
                      children: [
                        CachedNetworkImage(
                          height: 40,
                          width: 40,
                          fit: BoxFit.fill,
                          imageUrl:  "${snapshot.data!.docs[index]['image']}",
                          placeholder: (context, url) => Shimmer.fromColors(baseColor: Color(0xFFF0F0F0).withOpacity(0.5),
                              highlightColor: Colors.grey[500]!, child: Container(
                                height: 40,
                                width: 40,
                                decoration: BoxDecoration(
                                    color: Color(0xFFF0F0F0).withOpacity(0.5),
                                    shape: BoxShape.circle
                                ),
                              )
                          ),
                          errorWidget: (context, url, error) =>
                              Image.asset("assets/images/avater.png"),
                          imageBuilder: (context, imageProvider) => Container(
                            height: 40,
                            width: 40,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              image: DecorationImage(
                                  image: imageProvider,
                                  fit: BoxFit.fill),
                            ),
                          ),
                        ),

                        const SizedBox(width: 10,),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("${snapshot.data!.docs[index]['name']==null?"Anonymous Apple User":"${snapshot.data!.docs[index]['name']}"}",style:  TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?20:16),),
                              Text("${snapshot.data!.docs[index]['email']}",style:  TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?18:13),),
                            ],
                          ),
                        )

                      ],
                    ),
                    const SizedBox(height: 20,),

                    Text("Payment Status : ${snapshot.data!.docs[index]['status']??""}",style:  TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?18:13),),
                    const SizedBox(height: 10,),
                    Text("Package Type : ${snapshot.data!.docs[index]['type'].toString().toUpperCase()}",style:  TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?18:13),),
                    const SizedBox(height: 10,),
                    Text("Total Paid : \$${snapshot.data!.docs[index]['price'].toString().toUpperCase()}",style:  TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?18:13),),
                    const SizedBox(height: 10,),
                    Text.rich(TextSpan(text: "", children: [
                      TextSpan(
                          text: "Started at :",
                          style: GoogleFonts.roboto(textStyle:TextStyle(
                              fontWeight: FontWeight.w400,
                              color: AppColor.primaryColor,
                              fontSize: getDeviceType()=="ipad"?18:12 ) )),
                      TextSpan(
                        text: "${getStartDate(snapshot.data!.docs[index]['start_time'],snapshot.data!.docs[index]['type'])}",
                        style: GoogleFonts.roboto(textStyle:TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF061c33),
                            fontSize: getDeviceType()=="ipad"?18:12) ),
                      ),


                    ])),
                    const SizedBox(height: 10,),
                    Text.rich(TextSpan(text: "", children: [
                      TextSpan(
                          text: "Expires on :",
                          style: GoogleFonts.roboto(textStyle:TextStyle(
                              fontWeight: FontWeight.w400,
                              color:AppColor.primaryColor,
                              fontSize: getDeviceType()=="ipad"?18:12 ) )),
                      TextSpan(
                        text: "${getEndDate(snapshot.data!.docs[index]['start_time'],snapshot.data!.docs[index]['type'])}",
                        style: GoogleFonts.roboto(textStyle:TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF061c33),
                            fontSize: getDeviceType()=="ipad"?18:12) ),
                      ),


                    ])),
                    SizedBox(height: 10,),
                    CommonButton(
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
                                        "Are you sure you want to approve this payment request?"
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
                                                  CollectionReference users = FirebaseFirestore.instance.collection('subscription');
                                                  users.doc(snapshot.data!.docs[index].id).update({
                                                    "status":"Complete",
                                                    "start_time":Timestamp.now().millisecondsSinceEpoch,
                                                  });
                                                  CollectionReference users1 = FirebaseFirestore.instance.collection('user');
                                                  users1.doc(snapshot.data!.docs[index]['uid']).update(
                                                      {"time":Timestamp.now().millisecondsSinceEpoch,"status":3});
                                                  FirebaseFirestore.instance.collection('homes').where("uid",isEqualTo: snapshot.data!.docs[index]['uid']).where("status",isEqualTo: "Pending").get().then((onValue){
                                                    for (var action in onValue.docs) {
                                                      FirebaseFirestore.instance.collection('homes').doc(action.id).update(
                                                          {
                                                            "status":"Complete",
                                                            "type":snapshot.data!.docs[index]['type'].toString(),
                                                            "start_time":Timestamp.now().millisecondsSinceEpoch,
                                                          });
                                                    }
                                                  });
                                                  var sec_token=await FirebaseFirestore.instance.collection("user").doc(snapshot.data!.docs[index]['uid']).get();
                                                  AccessTokenFirebase accessTokenFirebase = AccessTokenFirebase();
                                                  String token = await accessTokenFirebase.getAccessToken();
                                                  Map<String, String> headers = {
                                                    HttpHeaders.contentTypeHeader: 'application/json',
                                                    HttpHeaders.authorizationHeader: 'Bearer ${token}'
                                                  };
                                                  var body= {
                                                    "message":{
                                                      "notification": {
                                                        "title": "Congratulations!",
                                                        "body": "Your plan has been approved. You now have full access to the Night Watch Services. Please sign in.",
                                                        "image": "",
                                                      },
                                                      "android": {
                                                        "notification": {
                                                          "sound": "default",
                                                          "channel_id": "nightwatch"
                                                        }
                                                      },
                                                      "data":{
                                                        "type":"payment_request",
                                                        "title": "Congratulations!",
                                                        "body": "Your plan has been approved. You now have full access to the Night Watch Services. Please sign in.",
                                                        "image": "",
                                                        "securityId":"",
                                                        "securityName":"",
                                                        "securityImage":"",
                                                        "userImage":"",
                                                        "userName":"",
                                                        "userId":"",
                                                        "uid":snapshot.data!.docs[index]['uid']
                                                      },
                                                      "apns": {
                                                        "payload": {
                                                          "aps": {
                                                            "sound": "default",
                                                            'badge':1,
                                                            "alert":{
                                                              "title": "Congratulations!",
                                                              "body": "Your plan has been approved. You now have full access to the Night Watch Services. Please sign in.",
                                                              "image": "",
                                                            }
                                                          }
                                                        },
                                                        "headers": {
                                                          "apns-priority": "5"
                                                        },
                                                      },
                                                      "token": "${sec_token.data()?['token']}"
                                                    }

                                                  };
                                                  http.post(Uri.parse(sendNotificationUrl),headers: headers,body: jsonEncode(body));
                                                  Navigator.pop(context);
                                                  Utils.snackBar("Message", "Approved");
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
                                );
                              });
                          },
                        loading: false,
                        btnName: "Approve",
                        btnColor: Colors.green,
                        elevation: 10,
                        txtColor: Colors.white)





                  ],
                ),
              );

            },
          );
        }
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

  String formatDateTime(int millisecondsSinceEpoch) {
    DateTime dateTime = DateTime.fromMillisecondsSinceEpoch(millisecondsSinceEpoch);
    DateFormat dateFormatter = DateFormat.yMMMd(); // Example: Jan 1, 2022
    DateFormat timeFormatter = DateFormat.Hm(); // Example: 14:30
    String formattedDate = dateFormatter.format(dateTime);
    String formattedTime = timeFormatter.format(dateTime);
    return '$formattedDate, $formattedTime';
  }
}
