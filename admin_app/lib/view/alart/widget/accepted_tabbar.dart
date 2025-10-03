import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:nightwatchadmin/res/colors/app_color.dart';
import 'package:nightwatchadmin/view/map/directional_map.dart';
import 'package:shimmer/shimmer.dart';

import '../../../utils/access_token_firebase.dart';
import '../../../utils/utils.dart';
import '../../../view_models/controller/main/main_view_controller.dart';
import '../../chat/chat_screen.dart';
import 'package:http/http.dart' as http;

class AcceptedTabBar extends StatelessWidget {
  const AcceptedTabBar({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("alert")
            .where("sec_uid", isEqualTo: FirebaseAuth.instance.currentUser?.uid)
            .where("status", isEqualTo: "Accepted")
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Text('Error: ${snapshot.error}');
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasData && snapshot.data!.docs.isEmpty) {
            return  Center(
                child: Text(
              "No Accepted Alert Available",
              style:
                  TextStyle(color: Colors.black, fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?20:18),
            ));
          }
          return  getDeviceType() == "ipad"
              ? StaggeredGridView.countBuilder(
              crossAxisCount: 12,
              itemCount: snapshot.data!.docs.length,
              padding: EdgeInsets.symmetric(horizontal: 24,vertical: 20),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              itemBuilder: (context, index) {
                return Container(
                  padding: EdgeInsets.all(10),
                  margin: EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: Color(0xFFf7f7f7),
                  ),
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
                            imageUrl:  "${snapshot.data!.docs[index]['user_image']}",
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

                          const SizedBox(
                            width: 10,
                          ),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  snapshot.data!.docs[index]['user_name']==null?"Anonymous Apple User":"${snapshot.data!.docs[index]['user_name']}",
                                  style: const TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20),
                                ),
                                Text(
                                  formatDateTime(
                                      snapshot.data!.docs[index]['request_time']),
                                  style: const TextStyle(fontSize: 18),
                                ),

                              ],
                            ),
                          ),

                        ],
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Text(
                          "Accepted Time : ${formatDateTime(snapshot.data!.docs[index]['accepted_time'])}",style: TextStyle(fontSize: getDeviceType() == "ipad"?20:15)),
                      const SizedBox(
                        height: 5,
                      ),
                      Text("Alert : ${snapshot.data!.docs[index]['reason']}",style: TextStyle(fontSize: getDeviceType() == "ipad"?20:15)),
                      const SizedBox(
                        height: 5,
                      ),
                      Text("Location : ${snapshot.data!.docs[index]['address']}",style: TextStyle(fontSize: getDeviceType() == "ipad"?20:15)),
                      const SizedBox(
                        height: 5,
                      ),
                      Text(
                        "Status : ${snapshot.data!.docs[index]['status']}",
                        style:  TextStyle(
                            color: Colors.black, fontWeight: FontWeight.bold,fontSize: getDeviceType() == "ipad"?18:15),
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                Get.to(() => DirectionalMap(
                                  userImage: '',
                                  userName: '',
                                  docID: '',
                                ));
                              },
                              style: const ButtonStyle(
                                backgroundColor:
                                WidgetStatePropertyAll(Colors.blueAccent),
                                shape: WidgetStatePropertyAll(
                                    RoundedRectangleBorder(
                                        borderRadius: BorderRadius.all(
                                            Radius.circular(10)))),
                              ),
                              icon: const Icon(
                                Icons.edit_location_sharp,
                                color: Colors.white,
                              ),
                              label:  Text(
                                "Direction",
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,fontSize: getDeviceType() == "ipad"?18:15),
                              ),
                            ),
                          ),
                          const SizedBox(
                            width: 20,
                          ),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                Get.to(() => ChatScreen(
                                  call: 'sec',
                                  securityId:
                                  FirebaseAuth.instance.currentUser!.uid,
                                  userId:
                                  '${snapshot.data!.docs[index]['user_uid']}',
                                  userName:
                                  '${snapshot.data!.docs[index]['user_name']}',
                                  userImage:
                                  '${snapshot.data!.docs[index]['user_image']}',
                                ));
                              },
                              style: ButtonStyle(
                                backgroundColor:
                                WidgetStatePropertyAll(AppColor.primaryColor),
                                shape: const WidgetStatePropertyAll(
                                    RoundedRectangleBorder(
                                        borderRadius: BorderRadius.all(
                                            Radius.circular(10)))),
                              ),
                              icon: const Icon(
                                Icons.chat,
                                color: Colors.white,
                              ),
                              label:  Text(
                                "Chat",
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,fontSize: getDeviceType() == "ipad"?18:15),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      SizedBox(
                        width: Get.width,
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            final control=Get.put(MainViewController());
                            FirebaseFirestore.instance
                                .collection("alert")
                                .doc(snapshot.data!.docs[index].id)
                                .update({
                              "status": "Completed",
                              "completed_time":
                              Timestamp.now().millisecondsSinceEpoch
                            }).then((onValue) {
                              Utils.snackBar("Message",
                                  "You have successfully completed this alert.");
                            });

                            FirebaseFirestore.instance
                                .collection("homes")
                                .doc(snapshot.data!.docs[index]['home_id'])
                                .update({"has_emergency": 0});
                            Map<String,dynamic> map={
                              "type":"complete",
                              "title": "ALERT🚨",
                              "body": "${control.name.value} completed your ${snapshot.data!.docs[index]['reason']} request",
                              "image": "${control.image.value}",
                              "time":Timestamp.now().millisecondsSinceEpoch,
                              "securityId":"",
                              "securityName":"",
                              "securityImage":"",
                              "userImage":"",
                              "userName":"",
                              "userId":"",
                              "uid":snapshot.data!.docs[index]['user_uid']
                            };
                            Map<String,dynamic> map1={
                              "type":"chat",
                              "title": "${control.name.value} has sent a message",
                              "body": "I've marked your ${snapshot.data!.docs[index]['reason']} as completed.",
                              "image": "${control.image.value}",
                              "time":Timestamp.now().millisecondsSinceEpoch,
                              "securityId":"${FirebaseAuth.instance.currentUser?.uid}",
                              "securityName":"${control.name.value}",
                              "securityImage":"${control.image.value}",
                              "userImage":"",
                              "userName":"",
                              "userId":"${snapshot.data!.docs[index]['user_uid']}",
                              "uid":snapshot.data!.docs[index]['user_uid']
                            };
                            Map<String,dynamic> messageData={
                              "toId":snapshot.data!.docs[index]['user_uid'],
                              "msg":"I've marked your ${snapshot.data!.docs[index]['reason']} as completed.",
                              "read":"",
                              "type":"text",
                              "fromId":FirebaseAuth.instance.currentUser?.uid,
                              "sent":Timestamp.now().millisecondsSinceEpoch,
                            };
                            FirebaseFirestore.instance.collection('notification').add(map);
                            FirebaseFirestore.instance.collection('notification').add(map1);
                            FirebaseFirestore.instance.collection('chats/${getConversationID(snapshot.data!.docs[index]['user_uid'], FirebaseAuth.instance.currentUser!.uid)}/messages/').add(messageData);
                            var sec_token=await FirebaseFirestore.instance.collection("user").doc(snapshot.data!.docs[index]['user_uid']).get();
                            AccessTokenFirebase accessTokenFirebase = AccessTokenFirebase();
                            String token = await accessTokenFirebase.getAccessToken();
                            Map<String, String> headers = {
                              HttpHeaders.contentTypeHeader: 'application/json',
                              HttpHeaders.authorizationHeader: 'Bearer ${token}'
                            };


                            var body= {
                              "message":{
                                "notification": {
                                  "title": "ALERT🚨",
                                  "body": "${control.name.value} completed your ${snapshot.data!.docs[index]['reason']} request",
                                  "image": "${control.image.value}",
                                },
                                "android": {
                                  "notification": {
                                    "sound": "default",
                                    "channel_id": "nightwatch"
                                  }
                                },
                                "data":{
                                  "type":"complete",
                                  "title": "ALERT🚨",
                                  "body": "${control.name.value} completed your ${snapshot.data!.docs[index]['reason']} request",
                                  "image": "${control.image.value}",
                                  "securityId":"",
                                  "securityName":"",
                                  "securityImage":"",
                                  "userImage":"",
                                  "userName":"",
                                  "userId":"",
                                  "uid":snapshot.data!.docs[index]['user_uid']
                                },
                                "apns": {
                                  "payload": {
                                    "aps": {
                                      "sound": "default",
                                      'badge':1,
                                      "alert":{
                                        "title": "ALERT🚨",
                                        "body": "${control.name.value} completed your ${snapshot.data!.docs[index]['reason']} request",
                                        "image": "${control.image.value}",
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
                            log("message ${body}");
                             http.post(Uri.parse(sendNotificationUrl),headers: headers,body: jsonEncode(body));

                            var body1= {
                              "message":{
                                "notification": {
                                  "title": "${control.name.value} has sent a message",
                                  "body": "I've marked your ${snapshot.data!.docs[index]['reason']} as completed.",
                                  "image": "${control.image.value}",
                                },
                                "data":{
                                  'type':"chat",
                                  "title": "${control.name.value} has sent a message",
                                  "body": "I've marked your ${snapshot.data!.docs[index]['reason']} as completed.",
                                  "image": "${control.image.value}",
                                  "securityId":"${FirebaseAuth.instance.currentUser?.uid}",
                                  "securityName":"${control.name.value}",
                                  "securityImage":"${control.image.value}",
                                  "userImage":"",
                                  "userName":"",
                                  "userId":"${snapshot.data!.docs[index]['user_uid']}",
                                },
                                "apns": {
                                  "payload": {
                                    "aps": {
                                      "sound": "default",
                                      'badge':1,
                                      "alert":{
                                        "title": "${control.name.value} has sent a message",
                                        "body": "I've marked your ${snapshot.data!.docs[index]['reason']} as completed.",
                                        "image": "${control.image.value}",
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
                            http.post(Uri.parse(sendNotificationUrl),headers: headers,body: jsonEncode(body1));
                          },
                          style: const ButtonStyle(
                            backgroundColor:
                            WidgetStatePropertyAll(Color(0xff42CD00)),
                            shape: WidgetStatePropertyAll(RoundedRectangleBorder(
                                borderRadius:
                                BorderRadius.all(Radius.circular(10)))),
                          ),
                          icon: const Icon(
                            Icons.check,
                            color: Colors.white,
                          ),
                          label:  Text(
                            "Completed",
                            style: TextStyle(
                                color: Colors.white, fontWeight: FontWeight.bold,fontSize: getDeviceType() == "ipad"?18:15),
                          ),
                        ),
                      ),
                    ],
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
            itemBuilder: (context, index) {
              return Container(
                padding: EdgeInsets.all(10),
                margin: EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: Color(0xFFf7f7f7),
                ),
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
                          imageUrl:  "${snapshot.data!.docs[index]['user_image']}",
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

                        const SizedBox(
                          width: 10,
                        ),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                snapshot.data!.docs[index]['user_name']==null?"Anonymous Apple User":"${snapshot.data!.docs[index]['user_name']}",
                                style: const TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16),
                              ),
                              Text(
                                formatDateTime(
                                    snapshot.data!.docs[index]['request_time']),
                                style: const TextStyle(fontSize: 12),
                              ),

                            ],
                          ),
                        ),

                      ],
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    Text(
                        "Accepted Time : ${formatDateTime(snapshot.data!.docs[index]['accepted_time'])}"),
                    const SizedBox(
                      height: 5,
                    ),
                    Text("Alert : ${snapshot.data!.docs[index]['reason']}"),
                    const SizedBox(
                      height: 5,
                    ),
                    Text("Location : ${snapshot.data!.docs[index]['address']}"),
                    const SizedBox(
                      height: 5,
                    ),
                    Text(
                      "Status : ${snapshot.data!.docs[index]['status']}",
                      style: const TextStyle(
                          color: Colors.black, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              Get.to(() => DirectionalMap(
                                    userImage: '',
                                    userName: '',
                                    docID: '',
                                  ));
                            },
                            style: const ButtonStyle(
                              backgroundColor:
                                  WidgetStatePropertyAll(Colors.blueAccent),
                              shape: WidgetStatePropertyAll(
                                  RoundedRectangleBorder(
                                      borderRadius: BorderRadius.all(
                                          Radius.circular(10)))),
                            ),
                            icon: const Icon(
                              Icons.edit_location_sharp,
                              color: Colors.white,
                            ),
                            label: const Text(
                              "Direction",
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        const SizedBox(
                          width: 20,
                        ),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Get.to(() => ChatScreen(
                                    call: 'sec',
                                    securityId:
                                        FirebaseAuth.instance.currentUser!.uid,
                                    userId:
                                        '${snapshot.data!.docs[index]['user_uid']}',
                                    userName:
                                        '${snapshot.data!.docs[index]['user_name']}',
                                    userImage:
                                        '${snapshot.data!.docs[index]['user_image']}',
                                  ));
                            },
                            style: ButtonStyle(
                              backgroundColor:
                                  WidgetStatePropertyAll(AppColor.primaryColor),
                              shape: const WidgetStatePropertyAll(
                                  RoundedRectangleBorder(
                                      borderRadius: BorderRadius.all(
                                          Radius.circular(10)))),
                            ),
                            icon: const Icon(
                              Icons.chat,
                              color: Colors.white,
                            ),
                            label: const Text(
                              "Chat",
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    SizedBox(
                      width: Get.width,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          final control=Get.put(MainViewController());
                          FirebaseFirestore.instance
                              .collection("alert")
                              .doc(snapshot.data!.docs[index].id)
                              .update({
                            "status": "Completed",
                            "completed_time":
                                Timestamp.now().millisecondsSinceEpoch
                          }).then((onValue) {
                            Utils.snackBar("Message",
                                "You have Completed this Alert Successfully");
                          });

                          FirebaseFirestore.instance
                              .collection("homes")
                              .doc(snapshot.data!.docs[index]['home_id'])
                              .update({"has_emergency": 0});
                          Map<String,dynamic> map={
                            "type":"complete",
                            "title": "ALERT🚨",
                            "body": "${control.name.value} completed your ${snapshot.data!.docs[index]['reason']} request",
                            "image": "${control.image.value}",
                            "time":Timestamp.now().millisecondsSinceEpoch,
                            "securityId":"",
                            "securityName":"",
                            "securityImage":"",
                            "userImage":"",
                            "userName":"",
                            "userId":"",
                            "uid":snapshot.data!.docs[index]['user_uid']
                          };
                          Map<String,dynamic> map1={
                            "type":"chat",
                            "title": "${control.name.value} has sent a message",
                            "body": "I've marked your ${snapshot.data!.docs[index]['reason']} as completed.",
                            "image": "${control.image.value}",
                            "time":Timestamp.now().millisecondsSinceEpoch,
                            "securityId":"${FirebaseAuth.instance.currentUser?.uid}",
                            "securityName":"${control.name.value}",
                            "securityImage":"${control.image.value}",
                            "userImage":"",
                            "userName":"",
                            "userId":"${snapshot.data!.docs[index]['user_uid']}",
                            "uid":snapshot.data!.docs[index]['user_uid']
                          };
                          Map<String,dynamic> messageData={
                            "toId":snapshot.data!.docs[index]['user_uid'],
                            "msg":"I've marked your ${snapshot.data!.docs[index]['reason']} as completed.",
                            "read":"",
                            "type":"text",
                            "fromId":FirebaseAuth.instance.currentUser?.uid,
                            "sent":Timestamp.now().millisecondsSinceEpoch,
                          };
                          FirebaseFirestore.instance.collection('notification').add(map);
                          FirebaseFirestore.instance.collection('notification').add(map1);
                          FirebaseFirestore.instance.collection('chats/${getConversationID(snapshot.data!.docs[index]['user_uid'], FirebaseAuth.instance.currentUser!.uid)}/messages/').add(messageData);
                          var sec_token=await FirebaseFirestore.instance.collection("user").doc(snapshot.data!.docs[index]['user_uid']).get();
                          AccessTokenFirebase accessTokenFirebase = AccessTokenFirebase();
                          String token = await accessTokenFirebase.getAccessToken();
                          Map<String, String> headers = {
                            HttpHeaders.contentTypeHeader: 'application/json',
                            HttpHeaders.authorizationHeader: 'Bearer ${token}'
                          };


                          var body= {
                            "message":{
                              "notification": {
                                "title": "ALERT🚨",
                                "body": "${control.name.value} completed your ${snapshot.data!.docs[index]['reason']} request",
                                "image": "${control.image.value}",
                              },
                              "android": {
                                "notification": {
                                  "sound": "default",
                                  "channel_id": "nightwatch"
                                }
                              },
                              "data":{
                                "type":"complete",
                                "title": "ALERT🚨",
                                "body": "${control.name.value} completed your ${snapshot.data!.docs[index]['reason']} request",
                                "image": "${control.image.value}",
                                "securityId":"",
                                "securityName":"",
                                "securityImage":"",
                                "userImage":"",
                                "userName":"",
                                "userId":"",
                                "uid":snapshot.data!.docs[index]['user_uid']
                              },
                              "apns": {
                                "payload": {
                                  "aps": {
                                    "sound": "default",
                                    'badge':1,
                                    "alert":{
                                      "title": "ALERT🚨",
                                      "body": "${control.name.value} completed your ${snapshot.data!.docs[index]['reason']} request",
                                      "image": "${control.image.value}",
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
                          log("message ${body}");
                           http.post(Uri.parse(sendNotificationUrl),headers: headers,body: jsonEncode(body));

                          var body1= {
                            "message":{
                              "notification": {
                                "title": "${control.name.value} has sent a message",
                                "body": "I've marked your ${snapshot.data!.docs[index]['reason']} as completed.",
                                "image": "${control.image.value}",
                              },
                              "data":{
                                'type':"chat",
                                "title": "${control.name.value} has sent a message",
                                "body": "I've marked your ${snapshot.data!.docs[index]['reason']} as completed.",
                                "image": "${control.image.value}",
                                "securityId":"${FirebaseAuth.instance.currentUser?.uid}",
                                "securityName":"${control.name.value}",
                                "securityImage":"${control.image.value}",
                                "userImage":"",
                                "userName":"",
                                "userId":"${snapshot.data!.docs[index]['user_uid']}",
                              },
                              "apns": {
                                "payload": {
                                  "aps": {
                                    "sound": "default",
                                    'badge':1,
                                    "alert":{
                                      "title": "${control.name.value} has sent a message",
                                      "body": "I've marked your ${snapshot.data!.docs[index]['reason']} as completed.",
                                      "image": "${control.image.value}",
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

                           http.post(Uri.parse(sendNotificationUrl),headers: headers,body: jsonEncode(body1));
                        },
                        style: const ButtonStyle(
                          backgroundColor:
                              WidgetStatePropertyAll(Color(0xff42CD00)),
                          shape: WidgetStatePropertyAll(RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(10)))),
                        ),
                        icon: const Icon(
                          Icons.check,
                          color: Colors.white,
                        ),
                        label: const Text(
                          "Completed",
                          style: TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        });
  }

  String formatDateTime(int millisecondsSinceEpoch) {
    DateTime dateTime =
        DateTime.fromMillisecondsSinceEpoch(millisecondsSinceEpoch);

    DateFormat dateFormatter = DateFormat.yMMMd(); // Example: Jan 1, 2022

    DateFormat timeFormatter = DateFormat.Hm(); // Example: 14:30

    String formattedDate = dateFormatter.format(dateTime);
    String formattedTime = timeFormatter.format(dateTime);

    return '$formattedDate, $formattedTime';
  }

  Future<void> deleteChats(String collectionPath) async {
    final CollectionReference collectionReference =
        FirebaseFirestore.instance.collection(collectionPath);

    final QuerySnapshot snapshot = await collectionReference.get();

    for (DocumentSnapshot doc in snapshot.docs) {
      await doc.reference.delete();
    }

    // Delete the collection
    await collectionReference.parent!.delete(); // Deletes the parent collection
  }

  String getConversationID(String userId, String securityId) =>
      securityId.hashCode <= userId.hashCode
          ? '${securityId}_$userId'
          : '${userId}_${securityId}';
}
