import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:nightwatchadmin/utils/extensions.dart';
import 'package:nightwatchadmin/utils/utils.dart';
import 'package:http/http.dart' as http;
import '../view_models/controller/main/main_view_controller.dart';
import 'access_token_firebase.dart';

class DotActionTradingUtil{
  final BuildContext context;
  final DocumentSnapshot doc;
  DotActionTradingUtil({required this.context,required this.doc});

  showBottomSheet(){
    showModalBottomSheet(
        backgroundColor:  Color(0xFFf7f7f7),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.only(topLeft: Radius.circular(10),topRight: Radius.circular(10)),
        ),
        context: context, builder: (context){
      return SizedBox(
        width: ScreenUtil().screenWidth,
        child: Padding(
          padding:  EdgeInsets.symmetric(horizontal: 20,vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              Container(
                margin: EdgeInsets.only(top: 10),
                height: 5,
                width: 100,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    color: Colors.grey
                ),
              ),
              Utils.height(30),
              GetBuilder<MainViewController>(
                  builder: (control) {
                    return Visibility(
                        visible: control.userTypeId.value==1||control.userTypeId.value==3,
                        child: ListTile(
                          leading: Icon(Icons.block),
                          onTap: () async {
                            control.setBlockUser(doc['from_id'],doc['from_name'],doc['from_image']);
                            Map<String,dynamic> map={
                              "type":"community",
                              "title": "Notice from Admin",
                              "body": "Your access to the community chat room has been restricted by an admin. If you believe this was done in error, please contact support for assistance.",
                              "image": "",
                              "time":Timestamp.now().millisecondsSinceEpoch,
                              "securityId":"",
                              "securityName":"",
                              "securityImage":"",
                              "userImage":"",
                              "userName":"",
                              "userId":"",
                              "uid":doc['from_id']
                            };
                            FirebaseFirestore.instance.collection('notification').add(map);

                            AccessTokenFirebase accessTokenFirebase = AccessTokenFirebase();
                            String token = await accessTokenFirebase.getAccessToken();
                            Map<String, String> headers = {
                              HttpHeaders.contentTypeHeader: 'application/json',
                              HttpHeaders.authorizationHeader: 'Bearer ${token}'
                            };
                            var fcmToken="";
                            var sec_token=await FirebaseFirestore.instance.collection("security").doc(doc['from_id']).get();
                            if(sec_token.exists){
                              fcmToken=sec_token.data()!['token'];
                            }else{
                              var user_token=await FirebaseFirestore.instance.collection("user").doc(doc['from_id']).get();
                              log("message user token ${user_token.data()} ${user_token.exists} ${user_token.id}");
                              fcmToken=user_token.data()!['token'];
                            }

                            var body= {
                              "message":{
                                "notification": {
                                  "title": "Notice from Admin",
                                  "body": "Your access to the community chat room has been restricted by an admin. If you believe this was done in error, please contact support for assistance.",
                                  "image": "",
                                },
                                "android": {
                                  "notification": {
                                    "sound": "default",
                                    "channel_id": "nightwatch"
                                  }
                                },
                                "data":{
                                  "type":"community",
                                  "title": "Notice from Admin",
                                  "body": "Your access to the community chat room has been restricted by an admin. If you believe this was done in error, please contact support for assistance.",
                                  "image": "",
                                  "securityId":"",
                                  "securityName":"",
                                  "securityImage":"",
                                  "userImage":"",
                                  "userName":"",
                                  "userId":"",
                                  "uid":doc['from_id']
                                },
                                "apns": {
                                  "payload": {
                                    "aps": {
                                      "sound": "default",
                                      'badge':1,
                                      "alert":{
                                        "title": "Notice from Admin",
                                        "body": "Your access to the community chat room has been restricted by an admin. If you believe this was done in error, please contact support for assistance.",
                                        "image": "",
                                      }
                                    }
                                  },
                                  "headers": {
                                    "apns-priority": "5"
                                  },
                                },
                                "token": "${fcmToken}"
                              }

                            };

                            http.post(Uri.parse(sendNotificationUrl),headers: headers,body: jsonEncode(body));
                            Navigator.pop(context);

                          },
                          title: "Block".apply(fontSize: 14,fontWeight: FontWeight.w600,color: Colors.black),
                          subtitle: "The user will no longer be able to send messages in the community.".apply(fontSize: 11,fontWeight: FontWeight.normal,color:  Colors.black),

                        ));
                  }
              ),
              GetBuilder<MainViewController>(
                builder: (control) {
                  return Visibility(
                      visible: doc['from_id']==FirebaseAuth.instance.currentUser?.uid||control.userTypeId.value==1||control.userTypeId.value==3,
                      child: ListTile(
                        leading: Icon(Icons.edit),
                        onTap: () {
                          Navigator.pop(context);
                            control.setEditGroupMessage(doc.id,doc['message']);
                        },
                        title: "Edit".apply(fontSize: 14,fontWeight: FontWeight.w600,color: Colors.black),
                        subtitle: "Edit your current message now".apply(fontSize: 11,fontWeight: FontWeight.normal,color:  Colors.black),

                      ));
                }
              ),

              GetBuilder<MainViewController>(
                builder: (control) {
                  return Visibility(
                      visible: doc['from_id']==FirebaseAuth.instance.currentUser?.uid||control.userTypeId.value==1||control.userTypeId.value==3,
                      child: ListTile(
                          onTap: (){
                            Navigator.pop(context);
                            control.deleteCommunityMessage(doc.id);

                          },
                          leading: Icon(Icons.delete_forever),
                          title: "Delete Message".apply(fontSize: 14,fontWeight: FontWeight.w600,color:  Colors.black),
                          subtitle: "Deleting this message will no longer make it accessible.".apply(fontSize: 11,fontWeight: FontWeight.normal,color:  Colors.black)



                      ));
                }
              ),

              GetBuilder<MainViewController>(
                builder: (control) {
                  return ListTile(
                    onTap: (){
                      Navigator.pop(context);
                      control.setMentionId(doc['from_name'], doc['from_id'], doc['from_image']);
                    },
                    leading: Icon(Icons.replay),
                    title: "Reply to Message".apply(fontSize: 14,fontWeight: FontWeight.w600,color:  Colors.black),



                  );
                }
              ),


            ],
          ),
        ),
      );
    });
  }

}