
import 'dart:convert';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:nightwatchadmin/res/colors/app_color.dart';
import 'package:nightwatchadmin/utils/utils.dart';
import 'package:shimmer/shimmer.dart';

import '../../res/assets/image_assets.dart';
import 'package:http/http.dart' as http;
import '../../utils/access_token_firebase.dart';

class BlockList extends StatefulWidget {
  const BlockList({super.key});

  @override
  State<BlockList> createState() => _BlockListState();
}

class _BlockListState extends State<BlockList> {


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
          title: const Text("Block List",style: TextStyle(color: AppColor.primaryColor,fontWeight: FontWeight.bold,fontSize: 18),),
          leading: IconButton(
            onPressed: (){
              Navigator.pop(context);
            },
            icon: SvgPicture.asset(ImageAssets.arrowBackIcon),
          ),
        ),



        body: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection("block").snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Text('Error: ${snapshot.error}');
            }
            if (snapshot.connectionState == ConnectionState.waiting) {
              return  const Center(child: CircularProgressIndicator());
            }
            if(snapshot.hasData&&snapshot.data!.docs.isEmpty){
              return  Center(child: Text("No Block Users",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?18:16),));
            }
            return ListView.builder(
              shrinkWrap: true,
              itemCount: snapshot.data!.docs.length,
              itemBuilder: (context, index) {
                return ListTile(
                  leading:  ClipRRect(
                    borderRadius: BorderRadius.circular(13),
                    child: CachedNetworkImage(
                      height: getDeviceType()=="ipad"?50:42,
                      width: getDeviceType()=="ipad"?50:42,
                      fit: BoxFit.fill,
                      imageUrl:  "${snapshot.data!.docs[index]['image']}",
                      placeholder: (context, url) => Shimmer.fromColors(child: Container(
                        height: getDeviceType()=="ipad"?50:42,
                        width: getDeviceType()=="ipad"?50:42,
                        decoration: BoxDecoration(
                          color: Color(0xFFF0F0F0).withOpacity(0.5),
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                          baseColor: Color(0xFFF0F0F0).withOpacity(0.5),
                          highlightColor: Colors.grey[500]!
                      ),
                      errorWidget: (context, url, error) =>
                          Image.asset("assets/images/avater.png"),
                    ),
                  ),
                  title:  Text(snapshot.data!.docs[index]['name']==null?"Anonymous Apple User":"${snapshot.data!.docs[index]['name']}",style:  TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?18:16),),
                  trailing: IconButton(
                    onPressed: ()async{
                      AccessTokenFirebase accessTokenFirebase = AccessTokenFirebase();
                      String token = await accessTokenFirebase.getAccessToken();
                      Map<String, String> headers = {
                        HttpHeaders.contentTypeHeader: 'application/json',
                        HttpHeaders.authorizationHeader: 'Bearer ${token}'
                      };

                      var sec_token=await FirebaseFirestore.instance.collection("user").doc(snapshot.data!.docs[index].id).get();


                      var body= {
                        "message":{
                          "notification": {
                            "title": "Night watch admin",
                            "body": "Your account is no longer restricted.",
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
                            "title": "Night watch admin",
                            "body": "Your account is no longer restricted.",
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
                                  "body": "Your account is no longer restricted.",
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
                      FirebaseFirestore.instance.collection("block").doc(snapshot.data!.docs[index].id).delete();
                    },
                    icon: Icon(Icons.remove_circle_outline),
                  ),
                );

              },
            );
          }
        ),



      ),
    );
  }

}
