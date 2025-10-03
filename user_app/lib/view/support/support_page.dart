import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:nightwatch/res/colors/app_color.dart';
import 'package:nightwatch/utils/extensions.dart';
import 'package:nightwatch/view_models/controller/main/main_view_controller.dart';

import '../../res/assets/image_assets.dart';
import '../../utils/access_token_firebase.dart';
import '../../utils/utils.dart';

class SupportPage extends StatefulWidget {
  const SupportPage({super.key});

  @override
  State<SupportPage> createState() => _SupportPageState();
}

class _SupportPageState extends State<SupportPage> {
  final nameController=TextEditingController();
  final subjectController=TextEditingController();
  final emailController=TextEditingController();
  final messageController=TextEditingController();
  var tokenList=<String>[];
  bool loading=false;
  final controller=Get.put(MainViewController());


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: "Tech Support".apply(fontWeight: FontWeight.w600, color: Colors.black, fontSize: 18),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        foregroundColor: Colors.white,
        shadowColor: Colors.transparent,
        leading: IconButton(
          onPressed: (){
            Navigator.pop(context);
          },
          icon: SvgPicture.asset(ImageAssets.arrowBackIcon),
        ),

      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Form(
                //key: HomeCubit.formKeyContact,
                autovalidateMode: AutovalidateMode.always,
                child: ListView(
                  padding: EdgeInsets.symmetric(horizontal: 20,vertical: 20),
                  children: [

                    TextFormField(
                      keyboardType: TextInputType.name,
                      controller: nameController,
                      style: TextStyle(
                          color:  Color(0xFF061c33),
                          fontWeight: FontWeight.w400,
                          fontSize: getDeviceType()=="ipad"?20:12.sp),
                      //controller: HomeCubit.cNameController,
                      decoration: InputDecoration(
                        filled: true,
                        hintText: "Your Name",
                        fillColor: Color(0xFFf7f7f7),
                        contentPadding: EdgeInsets.only(left: 15,right: 15),
                        hintStyle: GoogleFonts.openSans(textStyle: TextStyle(color:  Color(0xFF061c33),fontWeight: FontWeight.w400,fontSize: getDeviceType()=="ipad"?20:12.sp)),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none
                        ),

                      ),
                    ),
                    SizedBox(height:20.h),
                    TextFormField(
                      keyboardType: TextInputType.text,
                      controller: subjectController,
                      style: TextStyle(
                          color:  Color(0xFF061c33),
                          fontWeight: FontWeight.w400,
                          fontSize: getDeviceType()=="ipad"?20:12.sp),
                      //controller: HomeCubit.cSubjectController,
                      decoration: InputDecoration(
                        filled: true,
                        hintText: "Subject",
                        fillColor: Color(0xFFf7f7f7),
                        contentPadding: EdgeInsets.only(left: 15,right: 15),
                        hintStyle: GoogleFonts.openSans(textStyle: TextStyle(color:  Color(0xFF061c33),fontWeight: FontWeight.w400,fontSize: getDeviceType()=="ipad"?20:12.sp)),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none
                        ),

                      ),
                    ),
                    SizedBox(height:20.h),
                    TextFormField(
                      keyboardType: TextInputType.emailAddress,
                      controller: emailController,
                      style: TextStyle(
                          color:  Color(0xFF061c33),
                          fontWeight: FontWeight.w400,
                          fontSize: getDeviceType()=="ipad"?20:12.sp),
                      //controller: HomeCubit.cEmailController,

                      decoration: InputDecoration(
                        filled: true,
                        hintText: "Email Address",
                        fillColor: Color(0xFFf7f7f7),
                        contentPadding: EdgeInsets.only(left: 15,right: 15),
                        hintStyle: GoogleFonts.openSans(textStyle: TextStyle(color:  Color(0xFF061c33),fontWeight: FontWeight.w400,fontSize: getDeviceType()=="ipad"?20:12.sp)),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none
                        ),

                      ),
                    ),
                    SizedBox(height:20.h),
                    TextFormField(
                      keyboardType: TextInputType.text,
                      controller: messageController,
                      style: TextStyle(
                          color: Color(0xFF061c33),
                          fontWeight: FontWeight.w400,
                          fontSize: getDeviceType()=="ipad"?20:12.sp),


                      maxLines: null,
                      minLines: 5,
                      decoration: InputDecoration(
                        filled: true,
                        hintText: "Message",
                        fillColor: Color(0xFFf7f7f7),
                        contentPadding: EdgeInsets.all(15),
                        hintStyle: GoogleFonts.openSans(textStyle: TextStyle(color: Color(0xFF061c33),fontWeight: FontWeight.w400,fontSize: getDeviceType()=="ipad"?20:12.sp)),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none
                        ),

                      ),
                    ),
                    SizedBox(height:20.h),
                  ],
                ),
              ),
            ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40,vertical: 20),
          child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppColor.primaryColor,
                  elevation: 0,
                  minimumSize: Size(ScreenUtil().screenWidth, 49),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)
                  )),
              onPressed: (){
                if(nameController.text.isEmpty&&
                    subjectController.text.isEmpty&&
                    emailController.text.isEmpty&&
                    messageController.text.isEmpty){
                  return;
                }
                setState(() {
                  loading=true;
                });
                CollectionReference users = FirebaseFirestore.instance.collection('faq');
                users.add({
                  "name":nameController.text,
                  "subject":subjectController.text,
                  "email":emailController.text,
                  "message":messageController.text,
                  "time":Timestamp.now().millisecondsSinceEpoch,
                }).then((value) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Submitted!")));
                  setState(() {
                    loading=false;
                  });
                  sendNotification();
                }).catchError((onError){
                  log("message $onError");
                  setState(() {
                    loading=false;
                  });
                });
              },
              child: Padding(padding: const EdgeInsets.symmetric(horizontal: 20),child:loading?const SizedBox(height: 30,width: 30,child:
                CircularProgressIndicator(),): "Submit".apply(
                  fontWeight: FontWeight.w600, color: Colors.white, fontSize: 14),)),)
          ],
        )
      ),
    );
  }
  sendNotification() async{
    AccessTokenFirebase accessTokenFirebase = AccessTokenFirebase();
    String token = await accessTokenFirebase.getAccessToken();
    Map<String, String> headers = {
      HttpHeaders.contentTypeHeader: 'application/json',
      HttpHeaders.authorizationHeader: 'Bearer ${token}'
    };


    var pushNotificiations = await FirebaseFirestore.instance.collection('security').where("type",isEqualTo: 3).get();
    for(var doc in pushNotificiations.docs){
      Map<String,dynamic> map={
        "type":"support",
        "title": "Tech Support",
        "body": "${messageController.text}",
        "image": "${controller.image.value}",
        "time":Timestamp.now().millisecondsSinceEpoch,
        "securityId":"",
        "securityName":"",
        "securityImage":"",
        "userImage":"",
        "userName":"",
        "userId":"",
        "uid":"${doc.id}"
      };
      FirebaseFirestore.instance.collection('notification').add(map);
      var body=
      {
        "message":{
          "notification": {
            "title": "Tech Support",
            "body": "${messageController.text}",
            "image": "${controller.image.value}",

          },
          "android": {
            "notification": {
              "sound": "default",
              "channel_id": "nightwatch"
            }
          },
          "data":{
            'type':"support",
            "title": "Tech Support",
            "body": "${messageController.text}",
            "image": "${controller.image.value}",
          },
          "apns": {
            "payload": {
              "aps": {
                "sound": "default",
                "badge": 1,
                "alert":{
                  "title": "Tech Support",
                  "body": "${messageController.text}",
                  "image": "${controller.image.value}",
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
