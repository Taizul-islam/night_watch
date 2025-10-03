
import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../../../../utils/access_token_firebase.dart';
import '../../../../utils/utils.dart';
import '../../../widget/common_button.dart';

class AllAdminPendingTabBar extends StatelessWidget {
  const AllAdminPendingTabBar({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection("security").where("type",isEqualTo: 1).where("status",isEqualTo: "Pending").snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Text('Error: ${snapshot.error}');
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return  const Center(child: CircularProgressIndicator());
          }
          if(snapshot.hasData&&snapshot.data!.docs.isEmpty){
            return  Center(child: Text("No Pending Application Available",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?20:18),));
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
                          color: Colors.white),
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                height: 50,
                                width: 50,
                                decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    image: DecorationImage(
                                        image:
                                        AssetImage("assets/images/sp_logo.png"),
                                        fit: BoxFit.cover)),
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
                                      "${snapshot.data!.docs[index]['name']}",
                                      style:  TextStyle(
                                          color: Colors.black,
                                          fontWeight: FontWeight.bold,fontSize: getDeviceType() == "ipad"?20:15),
                                    ),
                                    Text(
                                      "${snapshot.data!.docs[index]['email']}",
                                      style:  TextStyle(
                                          color: Colors.black,
                                          fontWeight: FontWeight.bold,fontSize: getDeviceType() == "ipad"?18:15),
                                    ),
                                    Text(
                                      "${formatDateTime(snapshot.data!.docs[index]['timestamp'])}",
                                      style:  TextStyle(
                                          color: Colors.black,
                                          fontWeight: FontWeight.normal,fontSize: getDeviceType() == "ipad"?18:15),
                                    ),

                                  ],
                                ),
                              )
                            ],
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          Text(
                            "Mobile : ${snapshot.data!.docs[index]['mobile']}",
                            style:  TextStyle(
                                color: Colors.black, fontWeight: FontWeight.bold,fontSize: getDeviceType() == "ipad"?18:15),
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          Text(
                            "Account Status : ${snapshot.data!.docs[index]['status']}",
                            style:  TextStyle(
                                color: Colors.black, fontWeight: FontWeight.bold,fontSize: getDeviceType() == "ipad"?18:15),
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: GestureDetector(
                                  onTap: () async{
                                    final Uri emailLaunchUri = Uri(
                                      scheme: 'mailto',
                                      path: snapshot.data!.docs[index]['email'],
                                      queryParameters: {
                                        'subject': 'Information',
                                        'body': ""
                                      },
                                    );
                                    launchUrl(emailLaunchUri);

                                  },
                                  child: Container(
                                    padding: EdgeInsets.all(10),
                                    decoration:
                                    BoxDecoration(color: Color(0xFFf7f7f7)),
                                    child: Icon(
                                      Icons.send,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 10,
                              ),
                              Expanded(
                                child: GestureDetector(
                                  onTap: () async{
                                    await launchUrlString("tel://+${snapshot.data!.docs[index]['mobile']}");
                                  },
                                  child: Container(
                                    padding: EdgeInsets.all(10),
                                    decoration:
                                    BoxDecoration(color: Color(0xFFf7f7f7)),
                                    child: Icon(
                                      Icons.phone,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                              )
                            ],
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: CommonButton(
                                    onPressed: () async {
                                      FirebaseFirestore.instance
                                          .collection("security")
                                          .doc(snapshot.data!.docs[index].id)
                                          .update({"status": "Complete"});
                                      Utils.snackBar(
                                          "Message", "Request Accept Successfully");
                                      Map<String, dynamic> map = {
                                        "type": "admin_login",
                                        "title": "Night Watch Admin",
                                        "body": "Your account has been approved. Please login with your credentials.",
                                        "image": "",
                                        "time":
                                        Timestamp.now().millisecondsSinceEpoch,
                                        "securityId": "",
                                        "securityName": "",
                                        "securityImage": "",
                                        "userImage": "",
                                        "userName": "",
                                        "userId": "",
                                        "uid": snapshot.data!.docs[index]['uid']
                                      };
                                      FirebaseFirestore.instance
                                          .collection('notification')
                                          .add(map);

                                      AccessTokenFirebase accessTokenFirebase =
                                      AccessTokenFirebase();
                                      String token = await accessTokenFirebase
                                          .getAccessToken();
                                      Map<String, String> headers = {
                                        HttpHeaders.contentTypeHeader:
                                        'application/json',
                                        HttpHeaders.authorizationHeader:
                                        'Bearer ${token}'
                                      };

                                      var body = {
                                        "message": {
                                          "notification": {
                                            "title": "Night Watch Admin",
                                            "body": "Your account has been approved. Please login with your credentials.",
                                            "image": "",
                                          },
                                          "android": {
                                            "notification": {
                                              "sound": "default",
                                              "channel_id": "nightwatch"
                                            }
                                          },
                                          "data": {
                                            "type": "admin_login",
                                            "title": "Night Watch Admin",
                                            "body": "Your account has been approved. Please login with your credentials.",
                                            "image": "",
                                            "securityId": "",
                                            "securityName": "",
                                            "securityImage": "",
                                            "userImage": "",
                                            "userName": "",
                                            "userId": "",
                                            "uid": snapshot.data!.docs[index]['uid']
                                          },
                                          "apns": {
                                            "payload": {
                                              "aps": {
                                                "sound": "default",
                                                'badge':1,
                                                "alert":{
                                                  "title": "Night Watch Admin",
                                                  "body": "Your account has been approved. Please login with your credentials.",
                                                  "image": "",
                                                }
                                              }
                                            },
                                            "headers": {
                                              "apns-priority": "5"
                                            },
                                          },
                                          "token":
                                          "${snapshot.data!.docs[index]['token']}"
                                        }
                                      };

                                       http.post(
                                          Uri.parse(sendNotificationUrl),
                                          headers: headers,
                                          body: jsonEncode(body));
                                    },
                                    loading: false,
                                    btnName: "Accept",
                                    btnColor: Colors.green,
                                    elevation: 10,
                                    txtColor: Colors.white),
                              ),
                              SizedBox(
                                width: 10,
                              ),
                              Expanded(
                                child: CommonButton(
                                    onPressed: () async {
                                      FirebaseFirestore.instance
                                          .collection("security")
                                          .doc(snapshot.data!.docs[index].id)
                                          .update({"status": "Cancel"});
                                      Utils.snackBar(
                                          "Message", "Request Reject Successfully");
                                      Map<String, dynamic> map = {
                                        "type": "admin",
                                        "title": "Night watch admin",
                                        "body":
                                        "Your application has been rejected.",
                                        "image": "",
                                        "time":
                                        Timestamp.now().millisecondsSinceEpoch,
                                        "securityId": "",
                                        "securityName": "",
                                        "securityImage": "",
                                        "userImage": "",
                                        "userName": "",
                                        "userId": "",
                                        "uid": snapshot.data!.docs[index]['uid']
                                      };
                                      FirebaseFirestore.instance
                                          .collection('notification')
                                          .add(map);

                                      AccessTokenFirebase accessTokenFirebase =
                                      AccessTokenFirebase();
                                      String token = await accessTokenFirebase
                                          .getAccessToken();
                                      Map<String, String> headers = {
                                        HttpHeaders.contentTypeHeader:
                                        'application/json',
                                        HttpHeaders.authorizationHeader:
                                        'Bearer ${token}'
                                      };

                                      var body = {
                                        "message": {
                                          "notification": {
                                            "title":
                                            "Night watch admin",
                                            "body":
                                            "Your application has been rejected.",
                                            "image": "",
                                          },
                                          "android": {
                                            "notification": {
                                              "sound": "default",
                                              "channel_id": "nightwatch"
                                            }
                                          },
                                          "data": {
                                            "type": "admin",
                                            "title":
                                            "Night watch admin",
                                            "body":
                                            "Your application has been rejected.",
                                            "image": "",
                                            "securityId": "",
                                            "securityName": "",
                                            "securityImage": "",
                                            "userImage": "",
                                            "userName": "",
                                            "userId": "",
                                            "uid": snapshot.data!.docs[index]['uid']
                                          },
                                          "apns": {
                                            "payload": {
                                              "aps": {
                                                "sound": "default",
                                                'badge':1,
                                                "alert":{
                                                  "title":
                                                  "Night watch admin",
                                                  "body":
                                                  "Your application has been rejected.",
                                                  "image": "",
                                                }
                                              }
                                            },
                                            "headers": {
                                              "apns-priority": "5"
                                            },
                                          },
                                          "token":
                                          "${snapshot.data!.docs[index]['token']}"
                                        }
                                      };

                                       http.post(
                                          Uri.parse(sendNotificationUrl),
                                          headers: headers,
                                          body: jsonEncode(body));
                                    },
                                    loading: false,
                                    btnName: "Reject",
                                    btnColor: Colors.red,
                                    elevation: 10,
                                    txtColor: Colors.white),
                              ),
                            ],
                          )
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
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Container(
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      color: Colors.white),
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            height: 50,
                            width: 50,
                            decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                image: DecorationImage(
                                    image:
                                    AssetImage("assets/images/sp_logo.png"),
                                    fit: BoxFit.cover)),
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
                                  "${snapshot.data!.docs[index]['name']}",
                                  style: const TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  "${snapshot.data!.docs[index]['email']}",
                                  style: const TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  "${formatDateTime(snapshot.data!.docs[index]['timestamp'])}",
                                  style: const TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.normal),
                                ),

                              ],
                            ),
                          )
                        ],
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      Text(
                        "Mobile : ${snapshot.data!.docs[index]['mobile']}",
                        style: const TextStyle(
                            color: Colors.black, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Text(
                        "Account Status : ${snapshot.data!.docs[index]['status']}",
                        style: const TextStyle(
                            color: Colors.black, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () async{
                                final Uri emailLaunchUri = Uri(
                                  scheme: 'mailto',
                                  path: snapshot.data!.docs[index]['email'],
                                  queryParameters: {
                                    'subject': 'Information',
                                    'body': ""
                                  },
                                );
                                launchUrl(emailLaunchUri);

                              },
                              child: Container(
                                padding: EdgeInsets.all(10),
                                decoration:
                                BoxDecoration(color: Color(0xFFf7f7f7)),
                                child: Icon(
                                  Icons.send,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 10,
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () async{
                                await launchUrlString("tel://+${snapshot.data!.docs[index]['mobile']}");
                              },
                              child: Container(
                                padding: EdgeInsets.all(10),
                                decoration:
                                BoxDecoration(color: Color(0xFFf7f7f7)),
                                child: Icon(
                                  Icons.phone,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          )
                        ],
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: CommonButton(
                                onPressed: () async {
                                  FirebaseFirestore.instance
                                      .collection("security")
                                      .doc(snapshot.data!.docs[index].id)
                                      .update({"status": "Complete"});
                                  Utils.snackBar(
                                      "Message", "Request Accept Successfully");
                                  Map<String, dynamic> map = {
                                    "type": "admin_login",
                                    "title": "Night watch admin",
                                    "body":
                                    "Your account has been approved. Please login with your credentials.",
                                    "image": "",
                                    "time":
                                    Timestamp.now().millisecondsSinceEpoch,
                                    "securityId": "",
                                    "securityName": "",
                                    "securityImage": "",
                                    "userImage": "",
                                    "userName": "",
                                    "userId": "",
                                    "uid": snapshot.data!.docs[index]['uid']
                                  };
                                  FirebaseFirestore.instance
                                      .collection('notification')
                                      .add(map);

                                  AccessTokenFirebase accessTokenFirebase =
                                  AccessTokenFirebase();
                                  String token = await accessTokenFirebase
                                      .getAccessToken();
                                  Map<String, String> headers = {
                                    HttpHeaders.contentTypeHeader:
                                    'application/json',
                                    HttpHeaders.authorizationHeader:
                                    'Bearer ${token}'
                                  };

                                  var body = {
                                    "message": {
                                      "notification": {
                                        "title":
                                        "Night watch admin",
                                        "body":
                                        "Your account has been approved. Please login with your credentials.",
                                        "image": "",
                                      },
                                      "android": {
                                        "notification": {
                                          "sound": "default",
                                          "channel_id": "nightwatch"
                                        }
                                      },
                                      "data": {
                                        "type": "admin_login",
                                        "title":
                                        "Night watch admin",
                                        "body":
                                        "Your account has been approved. Please login with your credentials.",
                                        "image": "",
                                        "securityId": "",
                                        "securityName": "",
                                        "securityImage": "",
                                        "userImage": "",
                                        "userName": "",
                                        "userId": "",
                                        "uid": snapshot.data!.docs[index]['uid']
                                      },
                                      "apns": {
                                        "payload": {
                                          "aps": {
                                            "sound": "default",
                                            'badge':1,
                                            "alert":{
                                              "title":
                                              "Night watch admin",
                                              "body":
                                              "Your account has been approved. Please login with your credentials.",
                                              "image": "",
                                            }
                                          }
                                        },
                                        "headers": {
                                          "apns-priority": "5"
                                        },
                                      },
                                      "token":
                                      "${snapshot.data!.docs[index]['token']}"
                                    }
                                  };

                                   http.post(
                                      Uri.parse(sendNotificationUrl),
                                      headers: headers,
                                      body: jsonEncode(body));
                                },
                                loading: false,
                                btnName: "Accept",
                                btnColor: Colors.green,
                                elevation: 10,
                                txtColor: Colors.white),
                          ),
                          SizedBox(
                            width: 10,
                          ),
                          Expanded(
                            child: CommonButton(
                                onPressed: () async {
                                  FirebaseFirestore.instance
                                      .collection("security")
                                      .doc(snapshot.data!.docs[index].id)
                                      .update({"status": "Cancel"});
                                  Utils.snackBar(
                                      "Message", "Request Reject Successfully");
                                  Map<String, dynamic> map = {
                                    "type": "admin",
                                    "title": "Night watch admin",
                                    "body":
                                    "Your application has been rejected.",
                                    "image": "",
                                    "time":
                                    Timestamp.now().millisecondsSinceEpoch,
                                    "securityId": "",
                                    "securityName": "",
                                    "securityImage": "",
                                    "userImage": "",
                                    "userName": "",
                                    "userId": "",
                                    "uid": snapshot.data!.docs[index]['uid']
                                  };
                                  FirebaseFirestore.instance
                                      .collection('notification')
                                      .add(map);

                                  AccessTokenFirebase accessTokenFirebase =
                                  AccessTokenFirebase();
                                  String token = await accessTokenFirebase
                                      .getAccessToken();
                                  Map<String, String> headers = {
                                    HttpHeaders.contentTypeHeader:
                                    'application/json',
                                    HttpHeaders.authorizationHeader:
                                    'Bearer ${token}'
                                  };

                                  var body = {
                                    "message": {
                                      "notification": {
                                        "title":
                                        "Night watch admin",
                                        "body":
                                        "Your application has been rejected.",
                                        "image": "",
                                      },
                                      "android": {
                                        "notification": {
                                          "sound": "default",
                                          "channel_id": "nightwatch"
                                        }
                                      },
                                      "data": {
                                        "type": "admin",
                                        "title":
                                        "Night watch admin",
                                        "body":
                                        "Your application has been rejected.",
                                        "image": "",
                                        "securityId": "",
                                        "securityName": "",
                                        "securityImage": "",
                                        "userImage": "",
                                        "userName": "",
                                        "userId": "",
                                        "uid": snapshot.data!.docs[index]['uid']
                                      },
                                      "apns": {
                                        "payload": {
                                          "aps": {
                                            "sound": "default",
                                            'badge':1,
                                            "alert":{
                                              "title":
                                              "Night watch admin",
                                              "body":
                                              "Your application has been rejected.",
                                              "image": "",
                                            }
                                          }
                                        },
                                        "headers": {
                                          "apns-priority": "5"
                                        },
                                      },
                                      "token":
                                      "${snapshot.data!.docs[index]['token']}"
                                    }
                                  };

                                   http.post(
                                      Uri.parse(sendNotificationUrl),
                                      headers: headers,
                                      body: jsonEncode(body));
                                },
                                loading: false,
                                btnName: "Reject",
                                btnColor: Colors.red,
                                elevation: 10,
                                txtColor: Colors.white),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              );
            },
          );
        }
    );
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
