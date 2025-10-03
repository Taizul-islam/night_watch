import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:nightwatch/utils/extensions.dart';
import 'package:nightwatch/view/intro/intro_view.dart';
import 'package:nightwatch/view/widget/common_button.dart';
import 'package:http/http.dart' as http;
import '../../res/assets/image_assets.dart';
import '../../res/colors/app_color.dart';
import '../../res/routes/routes_name.dart';
import '../../utils/access_token_firebase.dart';
import '../../utils/utils.dart';
import '../../view_models/controller/subscription/subscription.dart';

class SubscriptionCheckout extends StatefulWidget {
  final int index;
  final int from;
  const SubscriptionCheckout({super.key,required this.index,required this.from});

  @override
  State<SubscriptionCheckout> createState() => _SubscriptionCheckoutState();
}

class _SubscriptionCheckoutState extends State<SubscriptionCheckout> {

  final controller=Get.put(SubscriptionController());
  List dk=[];
  bool loading=false;
  var load=false;
  var enable=true;
  @override
  void initState() {
    getTotalCount();
    super.initState();
  }
  getTotalCount() async{
    loading=true;
    setState(() {

    });
    FirebaseFirestore.instance.collection('homes')
        .where("uid",isEqualTo: FirebaseAuth.instance.currentUser?.uid).where("status",isEqualTo: "Pending").get().then((onValue){
         for (var action in onValue.docs) {
           var g=action.data();
           dk.add(g);
         }
         setState(() {
           loading=false;
         });
    });
  }
  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion(
      value: const SystemUiOverlayStyle(
          statusBarColor: Colors.white,
          statusBarBrightness: Brightness.light,
          systemNavigationBarColor: AppColor.whiteColor,
          statusBarIconBrightness: Brightness.dark
      ),
      child: Scaffold(
        backgroundColor: AppColor.whiteColor,
        appBar: AppBar(
          backgroundColor: AppColor.whiteColor,
          surfaceTintColor: AppColor.whiteColor,
          leading: IconButton(
            onPressed: (){
              Navigator.pop(context);
            },
            icon: SvgPicture.asset(ImageAssets.arrowBackIcon),
          ),
          centerTitle: true,
          title: "Checkout".apply(fontWeight: FontWeight.bold, color: AppColor.blackColor, fontSize: 18),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(padding: EdgeInsets.symmetric(horizontal: 24,vertical: 20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      loading?SizedBox():Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Home (${dk.length})",style: TextStyle(fontSize: getDeviceType()=="ipad"?20:12,fontWeight: FontWeight.w600),),
                          SizedBox(height: 20,),
                          ListView.builder(

                            itemBuilder: (context,index){
                              return Container(
                                margin: const EdgeInsets.only(bottom: 5),
                                child: ListTile(

                                  leading: CircleAvatar(
                                      radius: getDeviceType()=="ipad"?30:30,
                                      child: Icon(Icons.home,size: 30,)),
                                  title: "${dk[index]['name'].toString().trim()}".apply(fontWeight: FontWeight.normal, color: Colors.black, fontSize: getDeviceType()=="ipad"?20:12),
                                  subtitle: "${dk[index]['address'].toString().trim()}".apply(fontWeight: FontWeight.normal, color: Colors.black, fontSize: getDeviceType()=="ipad"?20:12),
                                  contentPadding: EdgeInsets.zero,
                                ),
                              );
                            },itemCount: dk.length,
                            shrinkWrap: true,),
                        ],
                      ),
                      Divider(),
                      SizedBox(height: 10,),
                      Text("Package",style: TextStyle(fontSize: getDeviceType()=="ipad"?20:12,fontWeight: FontWeight.w600),),
                      SizedBox(height: 10,),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          "${controller.slides[widget.index]['type']}".apply(fontWeight: FontWeight.w500, color: Colors.black87, fontSize: 15),
                          Utils.height(10),
                          "${controller.slides[widget.index]['price']} + ${controller.slides[widget.index]['tax']} Tax".apply(fontWeight: FontWeight.w500, color: Colors.black, fontSize: 15),
                          Utils.height(30),
                          Visibility(
                              visible: true,
                              child: Column(
                                children: [
                                  // Row(
                                  //   mainAxisAlignment: MainAxisAlignment.start,
                                  //   crossAxisAlignment: CrossAxisAlignment.start,
                                  //   children: [
                                  //     SvgPicture.asset(ImageAssets.checkedWhiteIcon,height: 17,color: Colors.black,),
                                  //     Utils.width(10),
                                  //     Expanded(
                                  //       child: "Discounted Rates".apply(fontWeight: FontWeight.w400, color: Colors.black, fontSize: getDeviceType()=="ipad"?18:15),
                                  //     )
                                  //   ],
                                  // ),
                                  // Utils.height(20),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      SvgPicture.asset(ImageAssets.checkedWhiteIcon,height: 17,color: Colors.black,),
                                      Utils.width(10),
                                      Expanded(
                                        child: "Priority Support".apply(fontWeight: FontWeight.w400, color: Colors.black, fontSize: getDeviceType()=="ipad"?18:15),
                                      )
                                    ],
                                  ),
                                  Utils.height(20),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      SvgPicture.asset(ImageAssets.checkedWhiteIcon,height: 17,color: Colors.black,),
                                      Utils.width(10),
                                      Expanded(
                                        child: "Comprehensive Coverage".apply(fontWeight: FontWeight.w400, color: Colors.black, fontSize: getDeviceType()=="ipad"?18:15),
                                      )
                                    ],
                                  ),
                                  Utils.height(20),
                                ],
                              )),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SvgPicture.asset(ImageAssets.checkedWhiteIcon,height: 17,color: Colors.black,),
                              Utils.width(10),
                              Expanded(
                                child: "24/7 Admin Support".apply(fontWeight: FontWeight.w400, color: Colors.black, fontSize: getDeviceType()=="ipad"?18:15),
                              )
                            ],
                          ),
                          Utils.height(20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SvgPicture.asset(ImageAssets.checkedWhiteIcon,height: 17,color: Colors.black,),
                              Utils.width(10),
                              Expanded(
                                child: "Emergency Alerts".apply(fontWeight: FontWeight.w400, color: Colors.black, fontSize: getDeviceType()=="ipad"?18:15),
                              )
                            ],
                          ),
                          Utils.height(20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SvgPicture.asset(ImageAssets.checkedWhiteIcon,height: 17,color:  Colors.black,),
                              Utils.width(10),
                              Expanded(
                                child: "Real-time Assistance".apply(fontWeight: FontWeight.w400, color:  Colors.black, fontSize: getDeviceType()=="ipad"?18:15),
                              )
                            ],
                          ),






                        ],
                      ),
                      SizedBox(height: 10,),
                      Divider(),
                      SizedBox(height: 10,),
                      Text("Payment Method",style: TextStyle(fontSize: getDeviceType()=="ipad"?20:12,fontWeight: FontWeight.w600),),
                      SizedBox(height: 10,),
                
                      Container(
                          width: ScreenUtil().screenWidth,
                          decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey,width: 0.5),
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(6)
                          ),
                
                          child: ListTile(
                            dense: true,
                            leading: Icon(Icons.check_circle),
                            title: "In person payment".apply(fontWeight:FontWeight.w500,  color: Colors.black, fontSize: getDeviceType()=="ipad"?18:14),
                          )
                      ),
                      SizedBox(height: 10,),
                      Divider(),
                      SizedBox(height: 10,),
                      Text("Office Location",style: TextStyle(fontSize: getDeviceType()=="ipad"?20:12,fontWeight: FontWeight.w600),),
                      SizedBox(height: 10,),
                      "Paradise View, St. John, Antigua W.I.\nTel: +1 268 464-8359\nEmail: info@nightwatch268.com".apply(fontWeight:FontWeight.w400,  color: Colors.black, fontSize: getDeviceType()=="ipad"?18:13),
                    ],
                  ),),
                ),
              ),
              const SizedBox(height: 10,),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Column(

                  children: [
                    Text("Subtotal: \$${getTotalPrice(widget.index)}",style: TextStyle(fontSize: getDeviceType()=="ipad"?30:25,fontWeight: FontWeight.bold),),
                    const SizedBox(height: 20,),
                    CommonButton(onPressed: enable?() async{
                      setState(() {
                        load=true;
                        enable=false;
                      });
                      var d= await FirebaseFirestore.instance.collection("user").doc(FirebaseAuth.instance.currentUser?.uid).get();
                      var f=d.data()??<String, dynamic>{};
                      if(widget.index==0){
                        var mainName="";
                        for (var action in dk) {
                          mainName="$mainName,${action['name']} ";
                        }

                        mainName=mainName.substring(1,mainName.length-1);
                        log("message main home name ${mainName}");
                        var hl=[];
                        for (var action in dk) {
                          hl.add(action['doc_id']);
                        }
                        CollectionReference users = FirebaseFirestore.instance.collection('subscription');
                        users.add({
                          "type":"1 month",
                          "link_device":1,
                          "status":"Pending",
                          "price":"${getTotalPrice(widget.index)}",
                          "start_time":Timestamp.now().millisecondsSinceEpoch,
                          "uid":FirebaseAuth.instance.currentUser!.uid,
                          "name":f['name'],
                          "image":f['image'],
                          "email":f['email'],
                          "homes":mainName,
                          "home_ids":hl,

                        }).then((value) async {
                          CollectionReference users = FirebaseFirestore.instance.collection('user');
                          users.doc(FirebaseAuth.instance.currentUser?.uid).update(
                              {"time":Timestamp.now().millisecondsSinceEpoch,"status":widget.from==2?3:2});
                          setState(() {
                            load=false;
                            enable=true;
                          });
                          sendNotification();
                          showDialog(
                              context: context,
                              builder: (context) {
                                return Dialog(
                                  backgroundColor: Colors.white,
                                  child: SingleChildScrollView(
                                    child: Padding(
                                      padding: const EdgeInsets.all(15),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          "Message".apply(
                                              fontWeight: FontWeight.w500,
                                              color: Colors.black,
                                              fontSize: 14),
                                          Utils.height(15.h),
                                          "Your subscription was successful and is now pending approval by a Night Watch admin. You’ll be notified via the app once it's approved.\n\nThanks for choosing Night Watch Security Services!"
                                              .apply(
                                              fontWeight: FontWeight.w400,
                                              color:  Colors.black,
                                              textAlign: TextAlign.center,
                                              fontSize: 12),
                                          Utils.height(20.h),
                                          Row(
                                            children: [

                                              Expanded(
                                                  child: FilledButton(onPressed: () async{
                                                    if(widget.from==2){
                                                      Get.back();
                                                      Get.back();
                                                      Get.back();
                                                    }else{
                                                      await FirebaseAuth.instance.signOut();
                                                      Get.offAll(const IntroView());
                                                    }
                                                    }, child: "Okay".apply(fontWeight: FontWeight.w500, color: Colors.white, fontSize: 18),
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
                                  ),
                                );
                              });

                        }).catchError((onError){
                          setState(() {
                            load=false;
                            enable=true;

                          });
                          Utils.snackBar("Error", "$onError");
                        });
                      }

                      else if(widget.index==1){

                        var mainName="";
                        for (var action in dk) {
                          mainName="$mainName,${action['name']} ";
                        }

                        mainName=mainName.substring(1,mainName.length-1);
                        log("message main home name ${mainName}");
                        var hl=[];
                        for (var action in dk) {
                          hl.add(action['doc_id']);
                        }
                        CollectionReference users = FirebaseFirestore.instance.collection('subscription');
                        users.add({
                          "type":"12 month",
                          "link_device":4,
                          "status":"Pending",
                          "price":"${getTotalPrice(widget.index)}",
                          "start_time":Timestamp.now().millisecondsSinceEpoch,
                          "uid":FirebaseAuth.instance.currentUser!.uid,
                          "homes":mainName,
                          "home_ids":hl,
                          "name":f['name'],
                          "image":f['image'],
                          "email":f['email'],
                        }).then((value) async {
                          CollectionReference users = FirebaseFirestore.instance.collection('user');
                          users.doc(FirebaseAuth.instance.currentUser?.uid).update(
                              {"time":Timestamp.now().millisecondsSinceEpoch,"status":widget.from==2?3:2});
                          setState(() {
                            load=false;
                            enable=true;
                          });
                          sendNotification();
                          showDialog(
                              context: context,
                              builder: (context) {
                                return Dialog(
                                  backgroundColor: Colors.white,
                                  child: SingleChildScrollView(
                                    child: Padding(
                                      padding: const EdgeInsets.all(15),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          "Message".apply(
                                              fontWeight: FontWeight.w500,
                                              color: Colors.black,
                                              fontSize: 14),
                                          Utils.height(15.h),
                                          "Your subscription was successful and is now pending approval by a Night Watch admin. You’ll be notified via the app once it's approved.\n\nThanks for choosing Night Watch Security Services!"
                                              .apply(
                                              fontWeight: FontWeight.w400,
                                              color:  Colors.black,
                                              textAlign: TextAlign.center,
                                              fontSize: 12),
                                          Utils.height(20.h),
                                          Row(
                                            children: [
                                              Expanded(
                                                  child: FilledButton(onPressed: () async{

                                                    if(widget.from==2){
                                                      Get.back();
                                                      Get.back();
                                                      Get.back();
                                                    }else{
                                                      await FirebaseAuth.instance.signOut();
                                                      Get.offAll(IntroView());
                                                    }

                                                  }, child: "Okay".apply(fontWeight: FontWeight.w500, color: Colors.white, fontSize: 18),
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
                                  ),
                                );
                              });
                        }).catchError((onError){
                          setState(() {
                            load=false;
                            enable=true;
                          });
                          Utils.snackBar("Error", "$onError");
                        });
                      }

                    }:null, loading: load, btnName: "Confirm", btnColor: AppColor.primaryColor, elevation: 10, txtColor: Colors.white)
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  getTotalPrice(int index) {
    if(index==0){
      int total=234;
      total=total*dk.length;
      return total;
    }
    if(index==1){
      int total=2808;
      total=total*dk.length;
      return total;
    }
  }

  Future sendNotification() async{
    var token1=await FirebaseFirestore.instance.collection("user").doc(FirebaseAuth.instance.currentUser?.uid).get();
    var pushNotificiations = await FirebaseFirestore.instance.collection('security').where("type",isEqualTo: 3).where("status",isEqualTo: "Complete").get();
    var pushNotificiations1 = await FirebaseFirestore.instance.collection('security').where("type",isEqualTo: 1).where("status",isEqualTo: "Complete").get();
    AccessTokenFirebase accessTokenFirebase = AccessTokenFirebase();
    String token = await accessTokenFirebase.getAccessToken();
    Map<String, String> headers = {
      HttpHeaders.contentTypeHeader: 'application/json',
      HttpHeaders.authorizationHeader: 'Bearer ${token}'
    };
    for(var doc in pushNotificiations1.docs){
      dynamic count;
      try{
        count= await FirebaseFirestore.instance.collection('notification').where("uid",isEqualTo: doc.id).get();
        count=count.size+1;
      }catch(e){
        count=0;
      }
      log("message name ${doc['name']}");
      Map<String,dynamic> map={
        "type":"payment_request",
        "title": "New Subscription Request",
        "body": "${token1['name']} has sent a subscription request",
        "image": "",
        "time":Timestamp.now().millisecondsSinceEpoch,
        "securityId":"",
        "securityName":"",
        "securityImage":"",
        "userImage":"",
        "userName":"",
        "userId":"",
        "uid":doc.id
      };
      FirebaseFirestore.instance.collection('notification').add(map);

      var body=
      {
        "message":{
          "notification": {
            "title": "New Subscription Request",
            "body": "${token1['name']} has sent a subscription request",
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
            "title": "New Subscription Request",
            "body": "${token1['name']} has sent a subscription request",
            "image": "",
          },
          "apns": {
            "payload": {
              "aps": {
                "sound": "default",
                'badge':count,
                "alert":{
                  "title": "New Subscription Request",
                  "body": "${token1['name']} has sent a subscription request",
                  "image": "",
                }
              }
            },
            "headers": {
              "apns-priority": "5"
            },
          },
          "token": "${doc['token']}"
        }
      };
       http.post(Uri.parse(sendNotificationUrl),headers: headers,body: jsonEncode(body));

    }
    for(var doc in pushNotificiations.docs){
      dynamic count;
      try{
        count= await FirebaseFirestore.instance.collection('notification').where("uid",isEqualTo: doc.id).get();
        count=count.size+1;
      }catch(e){
        count=0;
      }
      log("message name ${doc['name']}");
      Map<String,dynamic> map={
        "type":"payment_request",
        "title": "New Subscription Request",
        "body": "${token1['name']} has sent a subscription request",
        "image": "",
        "time":Timestamp.now().millisecondsSinceEpoch,
        "securityId":"",
        "securityName":"",
        "securityImage":"",
        "userImage":"",
        "userName":"",
        "userId":"",
        "uid":doc.id
      };
      FirebaseFirestore.instance.collection('notification').add(map);
      AccessTokenFirebase accessTokenFirebase = AccessTokenFirebase();
      String token = await accessTokenFirebase.getAccessToken();
      Map<String, String> headers = {
        HttpHeaders.contentTypeHeader: 'application/json',
        HttpHeaders.authorizationHeader: 'Bearer ${token}'
      };
      var body=
      {
        "message":{
          "notification": {
            "title": "New Subscription Request",
            "body": "${token1['name']} has sent a subscription request",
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
            "title": "New Subscription Request",
            "body": "${token1['name']} has sent a subscription request",
            "image": "",
          },
          "apns": {
            "payload": {
              "aps": {
                "sound": "default",
                'badge':count,
                "alert":{
                  "title": "New Subscription Request",
                  "body": "${token1['name']} has sent a subscription request",
                  "image": "",
                }
              }
            },
            "headers": {
              "apns-priority": "5"
            },
          },
          "token": "${doc['token']}"
        }
      };
      http.post(Uri.parse(sendNotificationUrl),headers: headers,body: jsonEncode(body));
    }
  }
}
