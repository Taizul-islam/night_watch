
import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:nightwatchadmin/res/colors/app_color.dart';
import 'package:nightwatchadmin/utils/utils.dart';

import '../../res/assets/image_assets.dart';
import 'package:http/http.dart' as http;
import '../../utils/access_token_firebase.dart';

class SendNotices extends StatefulWidget {
  const SendNotices({super.key});

  @override
  State<SendNotices> createState() => _SendNoticesState();
}

class _SendNoticesState extends State<SendNotices> {

  var title=TextEditingController(),des=TextEditingController();

  int forWhat=0;
  bool loading=false;
  bool enabled=true;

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
          title: const Text("Notice",style: TextStyle(color: AppColor.primaryColor,fontWeight: FontWeight.bold,fontSize: 18),),
          leading: IconButton(
            onPressed: (){
              Navigator.pop(context);
            },
            icon: SvgPicture.asset(ImageAssets.arrowBackIcon),
          ),
        ),



        body: Padding(
          padding: const EdgeInsets.only(left: 20,right: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20,),

              TextField(
                controller: title,
                decoration: InputDecoration(
                  label: const Text("Title"),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15)
                  )
                ),
              ),
              const SizedBox(height: 10,),
              TextField(
                controller: des,
                minLines: 3,
                maxLines: null,
                textInputAction: TextInputAction.newline,
                decoration: InputDecoration(
                  label: const Text("Description"),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15)
                  )
                ),
              ),
              const SizedBox(height: 20,),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [

                  Row(
                    children: [
                      Checkbox(
                        value: forWhat==1,
                        onChanged: (value) {
                          setState(() {
                            forWhat=1;
                          });
                        },
                      ),
                       Text("Security",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?18:12),),
                    ],
                  ),


                  Row(
                    children: [
                      Checkbox(
                        value: forWhat==2,
                        onChanged: (value) {
                          setState(() {
                            forWhat=2;
                          });
                        },
                      ),
                       Text("User",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?18:12),),

                    ],
                  ),

                ],
              ),

              SizedBox(
                width: Get.width,
                child: ElevatedButton(
                    onPressed:enabled? () async {

                      if(forWhat==0){
                        Utils.snackBar("Message", "Please select Security or User");
                        return;
                      }
                      setState(() {
                        loading=true;
                        enabled=false;
                      });

                      if(forWhat==1){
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
                              "title": "New notice from admin",
                              "body": "${title.text}\n${des.text}",
                              "image": "",
                            },
                            "android": {
                              "notification": {
                                "sound": "default",
                                "channel_id": "nightwatch"
                              }
                            },
                            "data": {
                              'type': "notice",
                              "title": "New notice from admin",
                              "body": "${title.text}\n${des.text}",
                              "image": "",
                            },
                            "apns": {
                              "payload": {
                                "aps": {
                                  "sound": "default",
                                  'badge':1,
                                  "alert":{
                                    "title": "New notice from admin",
                                    "body": "${title.text}\n${des.text}",
                                    "image": "",
                                  }
                                }
                              },
                              "headers": {
                                "apns-priority": "5"
                              },
                            },
                            "topic": "security"
                          }
                        };
                        http.post(Uri.parse(sendNotificationUrl),headers: headers,body: jsonEncode(body));
                        Map<String,dynamic> map={
                          "type":"notice",
                          "title": "${title.text}",
                          "body": "${des.text}",
                          "image": "",
                          "for": "security",
                          "time":Timestamp.now().millisecondsSinceEpoch,
                        };

                        FirebaseFirestore.instance.collection('notice').add(map);
                      }

                      if(forWhat==2){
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
                              "title": "New notice from admin",
                              "body": "${title.text}\n${des.text}",
                              "image": "",
                            },
                            "android": {
                              "notification": {
                                "sound": "default",
                                "channel_id": "nightwatch"
                              }
                            },
                            "data": {
                              'type': "notice",
                              "title": "New notice from admin",
                              "body": "${title.text}\n${des.text}",
                              "image": "",
                            },
                            "apns": {
                              "payload": {
                                "aps": {
                                  "sound": "default",
                                  'badge':1,
                                  "alert":{
                                    "title": "New notice from admin",
                                    "body": "${title.text}\n${des.text}",
                                    "image": "",
                                  }
                                }
                              },
                              "headers": {
                                "apns-priority": "5"
                              },
                            },
                            "topic": "user"
                          }
                        };
                        http.post(Uri.parse(sendNotificationUrl),headers: headers,body: jsonEncode(body));

                        Map<String,dynamic> map={
                          "type":"notice",
                          "title": "${title.text}",
                          "body": "${des.text}",
                          "image": "",
                          "for": "user",
                          "time":Timestamp.now().millisecondsSinceEpoch,
                        };

                        FirebaseFirestore.instance.collection('notice').add(map);

                      }

                      setState(() {
                        loading=false;
                        enabled=true;
                      });





                    }:null,
                    style: ButtonStyle(backgroundColor: WidgetStatePropertyAll(AppColor.primaryColor)),
                    child: loading?Center(child: SizedBox(child: CircularProgressIndicator(color: Colors.white,),height: 25,width: 25,),): Text("Send",style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?18:12),)
                ),
              ),

              const SizedBox(height: 20,),

              Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance.collection("notice").snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Text('Error: ${snapshot.error}');
                      }
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return  const Center(child: CircularProgressIndicator());
                      }
                      if(snapshot.hasData&&snapshot.data!.docs.isEmpty){
                        return  Center(child: Text("No Notice",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?18:12),));
                      }
                      return ListView.builder(
                        shrinkWrap: true,
                        itemCount: snapshot.data!.docs.toSet().toList().length,
                        itemBuilder: (context, index) {


                          return Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: Container(
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: Colors.black45)
                              ),
                              padding: const EdgeInsets.all(10),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.start,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text("${snapshot.data!.docs[index]['title']}",style:  TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?20:12),),
                                        Text("${snapshot.data!.docs[index]['body']}",style:  TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?18:12),),
                                        Text("For: ${snapshot.data!.docs[index]['for']}",style:  TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?18:12),),
                                      ],
                                    ),
                                  ),
                                  const Spacer(),
                                  IconButton(
                                      onPressed: () async {

                                        FirebaseFirestore.instance.collection("notice").doc(snapshot.data!.docs[index].id).delete();
                                        },
                                      icon: const Icon(Icons.delete,color: Colors.red,)
                                  )
                                ],
                              ),
                            ),
                          );

                        },
                      );
                    }
                  )
              )



            ],
          ),
        ),



      ),
    );
  }

}
