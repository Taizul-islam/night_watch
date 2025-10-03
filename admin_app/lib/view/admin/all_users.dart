import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:nightwatchadmin/utils/utils.dart';
import 'package:http/http.dart' as http;
import 'package:nightwatchadmin/view_models/controller/main/main_view_controller.dart';
import 'package:shimmer/shimmer.dart';
import '../../res/assets/image_assets.dart';
import '../../res/colors/app_color.dart';
import '../../utils/access_token_firebase.dart';

class AdminAllUsers extends StatefulWidget {
  const AdminAllUsers({super.key});

  @override
  State<AdminAllUsers> createState() => _AdminAllUsersState();
}

class _AdminAllUsersState extends State<AdminAllUsers> {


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
          title: const Text("All Users",style: TextStyle(color: AppColor.primaryColor,fontWeight: FontWeight.bold,fontSize: 18),),
          leading: IconButton(
            onPressed: (){
              Navigator.pop(context);
            },
            icon: SvgPicture.asset(ImageAssets.arrowBackIcon),
          ),
        ),


        body: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection("user").snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Text('Error: ${snapshot.error}');
            }
            if (snapshot.connectionState == ConnectionState.waiting) {
              return  const Center(child: CircularProgressIndicator());
            }
            if(snapshot.hasData&&snapshot.data!.docs.isEmpty){
              return  Center(child: Text("No User Available",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?20:18),));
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
                                const SizedBox(width: 10,),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(snapshot.data!.docs[index]['name']==null?"Anonymous Apple User":"${snapshot.data!.docs[index]['name']}",style: const TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: 20),),
                                      Text("${snapshot.data!.docs[index]['email']}",style: const TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: 18),),
                                    ],
                                  ),
                                )

                              ],
                            ),
                            const SizedBox(height: 20,),

                            Text("Payment Status : ${getPaymentStatus(snapshot.data!.docs[index]['status'])}",style: const TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: 18),),
                            const SizedBox(height: 10,),
                            Text("Package Type : ${getPackageType(snapshot.data!.docs[index]['status'])}",style: const TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: 18),),
                            const SizedBox(height: 10,),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text.rich(TextSpan(text: "", children: [
                                  TextSpan(
                                      text: "Started at :",
                                      style: GoogleFonts.roboto(textStyle:TextStyle(
                                          fontWeight: FontWeight.w400,
                                          color: AppColor.primaryColor,
                                          fontSize: 18 ) )),
                                  TextSpan(
                                    text: "${getStartDate(snapshot.data!.docs[index]['time'],snapshot.data!.docs[index]['status'])}",
                                    style: GoogleFonts.roboto(textStyle:TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF061c33),
                                        fontSize: 18) ),
                                  ),


                                ])),
                                Text.rich(TextSpan(text: "", children: [
                                  TextSpan(
                                      text: "Expires on :",
                                      style: GoogleFonts.roboto(textStyle:TextStyle(
                                          fontWeight: FontWeight.w400,
                                          color:AppColor.primaryColor,
                                          fontSize: 18 ) )),
                                  TextSpan(
                                    text: "${getEndDate(snapshot.data!.docs[index]['time'],snapshot.data!.docs[index]['status'])}",
                                    style: GoogleFonts.roboto(textStyle:TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF061c33),
                                        fontSize: 18) ),
                                  ),


                                ])),

                              ],
                            ),
                            const SizedBox(height: 20,),

                            Visibility(
                              visible: snapshot.data!.docs[index]['is_freeze']==0,
                              child: Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton(
                                        onPressed: () async {
                                          FirebaseFirestore.instance.collection("user").doc(snapshot.data!.docs[index].id).update(
                                              {"is_freeze":1,});
                                          Utils.snackBar("Message", "User Account Frozen Successfully.");
                                          Map<String,dynamic> map={
                                            "type":"admin",
                                            "title": "Night watch admin",
                                            "body": "Your account has been placed on a temporary hold. Please contact support.",
                                            "image": "",
                                            "time":Timestamp.now().millisecondsSinceEpoch,
                                            "securityId":"",
                                            "securityName":"",
                                            "securityImage":"",
                                            "userImage":"",
                                            "userName":"",
                                            "userId":"",
                                            "uid":snapshot.data!.docs[index]['uid']
                                          };
                                          FirebaseFirestore.instance.collection('notification').add(map);

                                          AccessTokenFirebase accessTokenFirebase = AccessTokenFirebase();
                                          String token = await accessTokenFirebase.getAccessToken();
                                          Map<String, String> headers = {
                                            HttpHeaders.contentTypeHeader: 'application/json',
                                            HttpHeaders.authorizationHeader: 'Bearer ${token}'
                                          };


                                          var body= {
                                            "message":{
                                              "notification": {
                                                "title": "Night watch admin",
                                                "body": "Your account has been placed on a temporary hold. Please contact support.",
                                                "image": "",
                                              },
                                              "android": {
                                                "notification": {
                                                  "sound": "default",
                                                  "channel_id": "nightwatch"
                                                }
                                              },
                                              "data":{
                                                "type":"admin",
                                                "title": "Night watch admin",
                                                "body": "Your account has been placed on a temporary hold. Please contact support.",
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
                                                      "title": "Night watch admin",
                                                      "body": "Your account has been placed on a temporary hold. Please contact support.",
                                                      "image": "",
                                                    }
                                                  }
                                                },
                                                "headers": {
                                                  "apns-priority": "5"
                                                },
                                              },
                                              "token": "${snapshot.data!.docs[index]['token']}"
                                            }

                                          };
                                          log("message ${body}");
                                           http.post(Uri.parse(sendNotificationUrl),headers: headers,body: jsonEncode(body));

                                        },
                                        style:  ElevatedButton.styleFrom(
                                            backgroundColor: Colors.red,
                                            minimumSize: Size(ScreenUtil().screenWidth, 40)
                                        ),
                                        child: const Text("Freeze",style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold,fontSize: 18),)
                                    ),
                                  ),
                                  GetBuilder<MainViewController>(
                                      builder: (control) {
                                        return Visibility(
                                            visible: control.userTypeId.value==3,
                                            child: SizedBox(width: 10,));
                                      }
                                  ),
                                  GetBuilder<MainViewController>(
                                      builder: (control) {
                                        return Visibility(
                                          visible: control.userTypeId.value==3,
                                          child: Expanded(
                                            child: ElevatedButton(
                                                onPressed: () async {
                                                  FirebaseFirestore.instance.collection("user").doc(snapshot.data!.docs[index]['uid']).delete();
                                                  FirebaseFirestore.instance.collection("subscription").doc(snapshot.data!.docs[index]['uid']).delete();
                                                  FirebaseFirestore.instance.collection("notification").where("uid",isEqualTo: snapshot.data!.docs[index]['uid']).get().then((onValue){
                                                    for(var d in onValue.docs){
                                                      FirebaseFirestore.instance.collection("notification").doc(d.id).delete();
                                                    }
                                                  });
                                                  FirebaseFirestore.instance.collection("homes").where("uid",isEqualTo: snapshot.data!.docs[index]['uid']).get().then((onValue){
                                                    for(var d in onValue.docs){
                                                      FirebaseFirestore.instance.collection("homes").doc(d.id).delete();
                                                    }
                                                  });

                                                  FirebaseFirestore.instance.collection("alert").where("user_uid",isEqualTo: snapshot.data!.docs[index]['uid']).get().then((onValue){
                                                    for(var d in onValue.docs){
                                                      FirebaseFirestore.instance.collection("alert").doc(d.id).delete();
                                                    }
                                                  });
                                                  Utils.snackBar("Message", "User Deleted!");

                                                },
                                                style:  ElevatedButton.styleFrom(
                                                    backgroundColor: Colors.red,
                                                    minimumSize: Size(ScreenUtil().screenWidth, 40)
                                                ),
                                                child: const Text("Delete",style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold,fontSize: 18),)
                                            ),
                                          ),
                                        );
                                      }
                                  )
                                ],
                              ),
                            ),

                            Visibility(
                              visible: snapshot.data!.docs[index]['is_freeze']==1,
                              child: Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton(
                                        onPressed: () async {
                                          FirebaseFirestore.instance.collection("user").doc(snapshot.data!.docs[index].id).update(
                                              {"is_freeze":0,});
                                          Utils.snackBar("Message", "User account has been successfully unfrozen.");
                                          Map<String,dynamic> map={
                                            "type":"admin",
                                            "title": "Night watch admin",
                                            "body": "The temporary hold has been removed from your account.",
                                            "image": "",
                                            "time":Timestamp.now().millisecondsSinceEpoch,
                                            "securityId":"",
                                            "securityName":"",
                                            "securityImage":"",
                                            "userImage":"",
                                            "userName":"",
                                            "userId":"",
                                            "uid":snapshot.data!.docs[index]['uid']
                                          };
                                          FirebaseFirestore.instance.collection('notification').add(map);

                                          AccessTokenFirebase accessTokenFirebase = AccessTokenFirebase();
                                          String token = await accessTokenFirebase.getAccessToken();
                                          Map<String, String> headers = {
                                            HttpHeaders.contentTypeHeader: 'application/json',
                                            HttpHeaders.authorizationHeader: 'Bearer ${token}'
                                          };


                                          var body= {
                                            "message":{
                                              "notification": {
                                                "title": "Night watch admin",
                                                "body": "The temporary hold has been removed from your account.",
                                                "image": "",
                                              },
                                              "android": {
                                                "notification": {
                                                  "sound": "default",
                                                  "channel_id": "nightwatch"
                                                }
                                              },
                                              "data":{
                                                "type":"admin",
                                                "title": "Night watch admin",
                                                "body": "The temporary hold has been removed from your account.",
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
                                                      "title": "Night watch admin",
                                                      "body": "The temporary hold has been removed from your account.",
                                                      "image": "",
                                                    }
                                                  }
                                                },
                                                "headers": {
                                                  "apns-priority": "5"
                                                },
                                              },
                                              "token": "${snapshot.data!.docs[index]['token']}"
                                            }

                                          };
                                          log("message ${body}");
                                          http.post(Uri.parse(sendNotificationUrl),headers: headers,body: jsonEncode(body));
                                        },
                                        style:ElevatedButton.styleFrom(
                                            backgroundColor: Colors.green,
                                            minimumSize: Size(ScreenUtil().screenWidth, 40)
                                        ),
                                        child: const Text("UnFreeze",style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold,fontSize: 18),)
                                    ),
                                  ),
                                  GetBuilder<MainViewController>(
                                      builder: (control) {
                                        return Visibility(
                                            visible: control.userTypeId.value==3,
                                            child: SizedBox(width: 10,));
                                      }
                                  ),
                                  GetBuilder<MainViewController>(
                                      builder: (control) {
                                        return Visibility(
                                          visible: control.userTypeId.value==3,
                                          child: Expanded(
                                            child: ElevatedButton(
                                                onPressed: () async {
                                                  FirebaseFirestore.instance.collection("user").doc(snapshot.data!.docs[index]['uid']).delete();
                                                  FirebaseFirestore.instance.collection("subscription").doc(snapshot.data!.docs[index]['uid']).delete();
                                                  FirebaseFirestore.instance.collection("notification").where("uid",isEqualTo: snapshot.data!.docs[index]['uid']).get().then((onValue){
                                                    for(var d in onValue.docs){
                                                      FirebaseFirestore.instance.collection("notification").doc(d.id).delete();
                                                    }
                                                  });
                                                  FirebaseFirestore.instance.collection("homes").where("uid",isEqualTo: snapshot.data!.docs[index]['uid']).get().then((onValue){
                                                    for(var d in onValue.docs){
                                                      FirebaseFirestore.instance.collection("homes").doc(d.id).delete();
                                                    }
                                                  });

                                                  FirebaseFirestore.instance.collection("alert").where("user_uid",isEqualTo: snapshot.data!.docs[index]['uid']).get().then((onValue){
                                                    for(var d in onValue.docs){
                                                      FirebaseFirestore.instance.collection("alert").doc(d.id).delete();
                                                    }
                                                  });
                                                  Utils.snackBar("Message", "User Deleted!");

                                                },
                                                style:  ElevatedButton.styleFrom(
                                                    backgroundColor: Colors.red,
                                                    minimumSize: Size(ScreenUtil().screenWidth, 40)
                                                ),
                                                child: const Text("Delete",style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold,fontSize: 18),)
                                            ),
                                          ),
                                        );
                                      }
                                  )
                                ],
                              ),
                            ),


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
              padding: EdgeInsets.symmetric(horizontal: 24),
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
                            const SizedBox(width: 5,),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(snapshot.data!.docs[index]['name']==null?"Anonymous Apple User":"${snapshot.data!.docs[index]['name']}",style: const TextStyle(color: Colors.black,fontWeight: FontWeight.bold),),
                                  Text("${snapshot.data!.docs[index]['email']}",style: const TextStyle(color: Colors.black,fontWeight: FontWeight.bold),),
                                ],
                              ),
                            )

                          ],
                        ),
                        const SizedBox(height: 10,),

                        Text("Payment Status : ${getPaymentStatus(snapshot.data!.docs[index]['status'])}",style: const TextStyle(color: Colors.black,fontWeight: FontWeight.bold),),
                        const SizedBox(height: 5,),
                        Text("Package Type : ${getPackageType(snapshot.data!.docs[index]['status'])}",style: const TextStyle(color: Colors.black,fontWeight: FontWeight.bold),),
                        const SizedBox(height: 5,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text.rich(TextSpan(text: "", children: [
                              TextSpan(
                                  text: "Started at :",
                                  style: GoogleFonts.roboto(textStyle:TextStyle(
                                      fontWeight: FontWeight.w400,
                                      color: AppColor.primaryColor,
                                      fontSize: 12 ) )),
                              TextSpan(
                                text: "${getStartDate(snapshot.data!.docs[index]['time'],snapshot.data!.docs[index]['status'])}",
                                style: GoogleFonts.roboto(textStyle:TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF061c33),
                                    fontSize: 12) ),
                              ),


                            ])),
                            Text.rich(TextSpan(text: "", children: [
                              TextSpan(
                                  text: "Expires on :",
                                  style: GoogleFonts.roboto(textStyle:TextStyle(
                                      fontWeight: FontWeight.w400,
                                      color:AppColor.primaryColor,
                                      fontSize: 12 ) )),
                              TextSpan(
                                text: "${getEndDate(snapshot.data!.docs[index]['time'],snapshot.data!.docs[index]['status'])}",
                                style: GoogleFonts.roboto(textStyle:TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF061c33),
                                    fontSize: 12) ),
                              ),


                            ])),

                          ],
                        ),
                        const SizedBox(height: 10,),

                        Visibility(
                          visible: snapshot.data!.docs[index]['is_freeze']==0,
                          child: Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                    onPressed: () async {
                                      FirebaseFirestore.instance.collection("user").doc(snapshot.data!.docs[index].id).update(
                                          {"is_freeze":1,});
                                      Utils.snackBar("Message", "User Account Frozen Successfully.");
                                      Map<String,dynamic> map={
                                        "type":"admin",
                                        "title": "Night watch admin",
                                        "body": "Your account has been placed on a temporary hold. Please contact support.",
                                        "image": "",
                                        "time":Timestamp.now().millisecondsSinceEpoch,
                                        "securityId":"",
                                        "securityName":"",
                                        "securityImage":"",
                                        "userImage":"",
                                        "userName":"",
                                        "userId":"",
                                        "uid":snapshot.data!.docs[index]['uid']
                                      };
                                      FirebaseFirestore.instance.collection('notification').add(map);
                                                                
                                      AccessTokenFirebase accessTokenFirebase = AccessTokenFirebase();
                                      String token = await accessTokenFirebase.getAccessToken();
                                      Map<String, String> headers = {
                                        HttpHeaders.contentTypeHeader: 'application/json',
                                        HttpHeaders.authorizationHeader: 'Bearer ${token}'
                                      };
                                                                
                                                                
                                      var body= {
                                        "message":{
                                          "notification": {
                                            "title": "Night watch admin",
                                            "body": "Your account has been placed on a temporary hold. Please contact support.",
                                            "image": "",
                                          },
                                          "android": {
                                            "notification": {
                                              "sound": "default",
                                              "channel_id": "nightwatch"
                                            }
                                          },
                                          "data":{
                                            "type":"admin",
                                            "title": "Night watch admin",
                                            "body": "Your account has been placed on a temporary hold. Please contact support.",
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
                                                  "title": "Night watch admin",
                                                  "body": "Your account has been placed on a temporary hold. Please contact support.",
                                                  "image": "",
                                                }
                                              }
                                            },
                                            "headers": {
                                              "apns-priority": "5"
                                            },
                                          },
                                          "token": "${snapshot.data!.docs[index]['token']}"
                                        }
                                                                
                                      };
                                      log("message ${body}");
                                      http.post(Uri.parse(sendNotificationUrl),headers: headers,body: jsonEncode(body));
                                                                
                                    },
                                    style:  ElevatedButton.styleFrom(
                                        backgroundColor: Colors.red,
                                      minimumSize: Size(ScreenUtil().screenWidth, 40)
                                    ),
                                    child: const Text("Freeze",style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold),)
                                ),
                              ),
                              GetBuilder<MainViewController>(
                                builder: (control) {
                                  return Visibility(
                                    visible: control.userTypeId.value==3,
                                      child: SizedBox(width: 10,));
                                }
                              ),
                              GetBuilder<MainViewController>(
                                builder: (control) {
                                  return Visibility(
                                    visible: control.userTypeId.value==3,
                                    child: Expanded(
                                      child: ElevatedButton(
                                          onPressed: () async {
                                            AccessTokenFirebase accessTokenFirebase = AccessTokenFirebase();
                                            String token = await accessTokenFirebase.getAccessToken();
                                            Map<String, String> headers = {
                                              HttpHeaders.contentTypeHeader: 'application/json',
                                              HttpHeaders.authorizationHeader: 'Bearer ${token}'
                                            };


                                            var body= {
                                              "message":{
                                                "notification": {
                                                  "title": "Night watch admin",
                                                  "body": "Your account has been deleted. Please create a new account or contact support.",
                                                  "image": "",
                                                },
                                                "android": {
                                                  "notification": {
                                                    "sound": "default",
                                                    "channel_id": "nightwatch"
                                                  }
                                                },
                                                "data":{
                                                  "type":"admin",
                                                  "title": "Night watch admin",
                                                  "body": "Your account has been deleted. Please create a new account or contact support.",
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
                                                        "title": "Night watch admin",
                                                        "body": "Your account has been deleted. Please create a new account or contact support.",
                                                        "image": "",
                                                      }
                                                    }
                                                  },
                                                  "headers": {
                                                    "apns-priority": "5"
                                                  },
                                                },
                                                "token": "${snapshot.data!.docs[index]['token']}"
                                              }

                                            };
                                            log("message ${body}");
                                            http.post(Uri.parse(sendNotificationUrl),headers: headers,body: jsonEncode(body));
                                            FirebaseFirestore.instance.collection("user").doc(snapshot.data!.docs[index]['uid']).delete();
                                            FirebaseFirestore.instance.collection("subscription").doc(snapshot.data!.docs[index]['uid']).delete();
                                            FirebaseFirestore.instance.collection("notification").where("uid",isEqualTo: snapshot.data!.docs[index]['uid']).get().then((onValue){
                                              for(var d in onValue.docs){
                                                FirebaseFirestore.instance.collection("notification").doc(d.id).delete();
                                              }
                                            });
                                            FirebaseFirestore.instance.collection("homes").where("uid",isEqualTo: snapshot.data!.docs[index]['uid']).get().then((onValue){
                                              for(var d in onValue.docs){
                                                FirebaseFirestore.instance.collection("homes").doc(d.id).delete();
                                              }
                                            });

                                            FirebaseFirestore.instance.collection("alert").where("user_uid",isEqualTo: snapshot.data!.docs[index]['uid']).get().then((onValue){
                                              for(var d in onValue.docs){
                                                FirebaseFirestore.instance.collection("alert").doc(d.id).delete();
                                              }
                                            });
                                            Utils.snackBar("Message", "User Deleted!");

                                          },
                                          style:  ElevatedButton.styleFrom(
                                              backgroundColor: Colors.red,
                                              minimumSize: Size(ScreenUtil().screenWidth, 40)
                                          ),
                                          child: const Text("Delete",style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold),)
                                      ),
                                    ),
                                  );
                                }
                              )
                            ],
                          ),
                        ),

                        Visibility(
                          visible: snapshot.data!.docs[index]['is_freeze']==1,
                          child: Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                    onPressed: () async {
                                      FirebaseFirestore.instance.collection("user").doc(snapshot.data!.docs[index].id).update(
                                          {"is_freeze":0,});
                                      Utils.snackBar("Message", "User account has been successfully unfrozen.");
                                      Map<String,dynamic> map={
                                        "type":"admin",
                                        "title": "Night watch admin",
                                        "body": "The temporary hold has been removed from your account.",
                                        "image": "",
                                        "time":Timestamp.now().millisecondsSinceEpoch,
                                        "securityId":"",
                                        "securityName":"",
                                        "securityImage":"",
                                        "userImage":"",
                                        "userName":"",
                                        "userId":"",
                                        "uid":snapshot.data!.docs[index]['uid']
                                      };
                                      FirebaseFirestore.instance.collection('notification').add(map);
                                
                                      AccessTokenFirebase accessTokenFirebase = AccessTokenFirebase();
                                      String token = await accessTokenFirebase.getAccessToken();
                                      Map<String, String> headers = {
                                        HttpHeaders.contentTypeHeader: 'application/json',
                                        HttpHeaders.authorizationHeader: 'Bearer ${token}'
                                      };
                                
                                
                                      var body= {
                                        "message":{
                                          "notification": {
                                            "title": "Night watch admin",
                                            "body": "The temporary hold has been removed from your account.",
                                            "image": "",
                                          },
                                          "android": {
                                            "notification": {
                                              "sound": "default",
                                              "channel_id": "nightwatch"
                                            }
                                          },
                                          "data":{
                                            "type":"admin",
                                            "title": "Night watch admin",
                                            "body": "The temporary hold has been removed from your account.",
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
                                                  "title": "Night watch admin",
                                                  "body": "The temporary hold has been removed from your account.",
                                                  "image": "",
                                                }
                                              }
                                            },
                                            "headers": {
                                              "apns-priority": "5"
                                            },
                                          },
                                          "token": "${snapshot.data!.docs[index]['token']}"
                                        }
                                
                                      };
                                      log("message ${body}");
                                    http.post(Uri.parse(sendNotificationUrl),headers: headers,body: jsonEncode(body));

                                    },
                                    style:ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green,
                                        minimumSize: Size(ScreenUtil().screenWidth, 40)
                                    ),
                                    child: const Text("UnFreeze",style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold),)
                                ),
                              ),
                              GetBuilder<MainViewController>(
                                  builder: (control) {
                                    return Visibility(
                                        visible: control.userTypeId.value==3,
                                        child: SizedBox(width: 10,));
                                  }
                              ),
                              GetBuilder<MainViewController>(
                                  builder: (control) {
                                    return Visibility(
                                      visible: control.userTypeId.value==3,
                                      child: Expanded(
                                        child: ElevatedButton(
                                            onPressed: () async {
                                              AccessTokenFirebase accessTokenFirebase = AccessTokenFirebase();
                                              String token = await accessTokenFirebase.getAccessToken();
                                              Map<String, String> headers = {
                                                HttpHeaders.contentTypeHeader: 'application/json',
                                                HttpHeaders.authorizationHeader: 'Bearer ${token}'
                                              };


                                              var body= {
                                                "message":{
                                                  "notification": {
                                                    "title": "Night watch admin",
                                                    "body": "Your account has been deleted. Please create a new account or contact support.",
                                                    "image": "",
                                                  },
                                                  "android": {
                                                    "notification": {
                                                      "sound": "default",
                                                      "channel_id": "nightwatch"
                                                    }
                                                  },
                                                  "data":{
                                                    "type":"admin",
                                                    "title": "Night watch admin",
                                                    "body": "Your account has been deleted. Please create a new account or contact support.",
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
                                                          "title": "Night watch admin",
                                                          "body": "Your account has been deleted. Please create a new account or contact support.",
                                                          "image": "",
                                                        }
                                                      }
                                                    },
                                                    "headers": {
                                                      "apns-priority": "5"
                                                    },
                                                  },
                                                  "token": "${snapshot.data!.docs[index]['token']}"
                                                }

                                              };
                                              log("message ${body}");
                                              http.post(Uri.parse(sendNotificationUrl),headers: headers,body: jsonEncode(body));
                                              FirebaseFirestore.instance.collection("user").doc(snapshot.data!.docs[index]['uid']).delete();
                                              FirebaseFirestore.instance.collection("subscription").doc(snapshot.data!.docs[index]['uid']).delete();
                                              FirebaseFirestore.instance.collection("notification").where("uid",isEqualTo: snapshot.data!.docs[index]['uid']).get().then((onValue){
                                                for(var d in onValue.docs){
                                                  FirebaseFirestore.instance.collection("notification").doc(d.id).delete();
                                                }
                                              });
                                              FirebaseFirestore.instance.collection("homes").where("uid",isEqualTo: snapshot.data!.docs[index]['uid']).get().then((onValue){
                                                for(var d in onValue.docs){
                                                  FirebaseFirestore.instance.collection("homes").doc(d.id).delete();
                                                }
                                              });

                                              FirebaseFirestore.instance.collection("alert").where("user_uid",isEqualTo: snapshot.data!.docs[index]['uid']).get().then((onValue){
                                                for(var d in onValue.docs){
                                                  FirebaseFirestore.instance.collection("alert").doc(d.id).delete();
                                                }
                                              });
                                              Utils.snackBar("Message", "User Deleted!");

                                            },
                                            style:  ElevatedButton.styleFrom(
                                                backgroundColor: Colors.red,
                                                minimumSize: Size(ScreenUtil().screenWidth, 40)
                                            ),
                                            child: const Text("Delete",style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold),)
                                        ),
                                      ),
                                    );
                                  }
                              )
                            ],
                          ),
                        ),


                      ],
                    ),
                  ),
                );

              },
            );
          }
        ),



      ),
    );
  }
  getStartDate(time, doc2) {
    if(doc2==0){
      return "_____";
    }
    if(doc2==1){
      DateTime tempDate1 = Timestamp.fromMillisecondsSinceEpoch(time).toDate().add(const Duration(days: 30));
      DateTime tempDate = Timestamp.fromMillisecondsSinceEpoch(time).toDate();
      DateTime now=Timestamp.now().toDate();
      var diff=now.difference(tempDate).inDays.abs();

      return "${tempDate.day}/${tempDate.month}/${tempDate.year}";

    }
    else if(doc2==2){
      DateTime tempDate1 = Timestamp.fromMillisecondsSinceEpoch(time).toDate().add(const Duration(days: 30*6));
      DateTime tempDate = Timestamp.fromMillisecondsSinceEpoch(time).toDate();
      // DateTime now=Timestamp.now().toDate().add(const Duration(days: 30*6));
      DateTime now=Timestamp.now().toDate();

      return "${tempDate.day}/${tempDate.month}/${tempDate.year}";
    }
    else if(doc2==3){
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
    if(doc2==0){
      return "_____";
    }
    if(doc2==1){
      DateTime tempDate1 = Timestamp.fromMillisecondsSinceEpoch(time).toDate().add(const Duration(days: 30));
      DateTime tempDate = Timestamp.fromMillisecondsSinceEpoch(time).toDate();
      DateTime now=Timestamp.now().toDate();
      var diff=now.difference(tempDate).inDays.abs();

      return "${tempDate1.day}/${tempDate1.month}/${tempDate1.year}";

    }
    else if(doc2==2){
      DateTime tempDate1 = Timestamp.fromMillisecondsSinceEpoch(time).toDate().add(const Duration(days: 30*6));
      DateTime tempDate = Timestamp.fromMillisecondsSinceEpoch(time).toDate();
      // DateTime now=Timestamp.now().toDate().add(const Duration(days: 30*6));
      DateTime now=Timestamp.now().toDate();

      return "${tempDate1.day}/${tempDate1.month}/${tempDate1.year}";
    }
    else if(doc2==3){
      DateTime tempDate1 = Timestamp.fromMillisecondsSinceEpoch(time).toDate().add(const Duration(days: 30*12));
      DateTime tempDate = Timestamp.fromMillisecondsSinceEpoch(time).toDate();
      DateTime now=Timestamp.now().toDate();
      var diff=now.difference(tempDate).inDays.abs();
      var diff1=now.difference(tempDate1).inDays.abs();
      var diffa=tempDate1.difference(now).inDays;

      return "${tempDate1.day}/${tempDate1.month}/${tempDate1.year}";

    }
  }

  getPaymentStatus(doc) {
    if(doc==0){
      return "Unpaid";
    }
    else if(doc==4){
      return "Freeze";
    }else{
      return "Paid";
    }
  }

  getPackageType(doc) {
    if(doc==0){
      return "Unknown";
    }
    else if(doc==1){
      return "1 Month";
    }
    else if(doc==2){
      return "6 Months";
    }
    else if(doc==3){
      return "12 Months";
    }else{
      return "Unknown";
    }
  }
}
