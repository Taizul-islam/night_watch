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
import 'package:nightwatchadmin/utils/extensions.dart';
import 'package:nightwatchadmin/utils/utils.dart';
import 'package:http/http.dart' as http;
import 'package:nightwatchadmin/view/chat/chat_with_admin_view.dart';
import 'package:nightwatchadmin/view_models/controller/main/main_view_controller.dart';
import 'package:shimmer/shimmer.dart';
import '../../res/assets/image_assets.dart';
import '../../res/colors/app_color.dart';
import '../../utils/access_token_firebase.dart';
import '../widget/common_button.dart';

class AllHomesUnderThisSub extends StatefulWidget {
  final DocumentSnapshot documentSnapshot;
  const AllHomesUnderThisSub({super.key,required this.documentSnapshot});

  @override
  State<AllHomesUnderThisSub> createState() => _AllHomesUnderThisSubState();
}

class _AllHomesUnderThisSubState extends State<AllHomesUnderThisSub> {

  var loading=false;
  var list=<DocumentSnapshot>[];
  @override
  void initState() {
    getAllHomes();
    super.initState();
  }
  getAllHomes()async{
    list.clear();
    loading=true;
    setState(() {

    });
    widget.documentSnapshot['home_ids'].forEach((a) async {
     var dd=await FirebaseFirestore.instance.collection("homes").doc(a).get();
     log("message dd ${dd}");
     list.add(dd);
     log("message list ${list.length}");
     loading=false;
     setState(() {

     });
    });

  }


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
          title: const Text("Subscription Homes",style: TextStyle(color: AppColor.primaryColor,fontWeight: FontWeight.bold,fontSize: 18),),
          leading: IconButton(
            onPressed: (){
              Navigator.pop(context);
            },
            icon: SvgPicture.asset(ImageAssets.arrowBackIcon),
          ),
        ),


        body: loading?Center(
          child: CircularProgressIndicator(),
        ):getDeviceType() == "ipad"
            ? StaggeredGridView.countBuilder(
            crossAxisCount: 12,
            itemCount: list.length,
            padding: EdgeInsets.symmetric(horizontal: 24,vertical: 20),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(top: 10),
                child: GestureDetector(

                  onTap: (){
                    Get.to(ChatWithAdminView(uid: list[index]['uid'],token: "",));
                  },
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
                              fit: BoxFit.cover,
                              imageUrl:  "${widget.documentSnapshot['image']}",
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
                                      fit: BoxFit.cover),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10,),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(widget.documentSnapshot['name']==null?"Anonymous Apple User":"${widget.documentSnapshot['name']}",style: const TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: 20),),
                                  Text("${widget.documentSnapshot['email']}",style: const TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: 18),),
                                ],
                              ),
                            )

                          ],
                        ),
                        const SizedBox(height: 10,),

                        Text("Payment Status : ${list[index]['status']??""}",style:  TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?18:13),),
                        const SizedBox(height: 5,),



                      ],
                    ),
                  ),
                ),
              );
            },
            staggeredTileBuilder: (int index) {
              return const StaggeredTile.fit(6);
            })
            :
        ListView.builder(
          itemCount: list.length,
          shrinkWrap: true,
          padding: EdgeInsets.symmetric(horizontal: 24),
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.only(top: 10),
              child: GestureDetector(
                onTap: (){
                  Get.to(ChatWithAdminView(uid: widget.documentSnapshot['uid'],token: "",));
                },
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
                            fit: BoxFit.cover,
                            imageUrl:  "${widget.documentSnapshot['image']}",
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
                                    fit: BoxFit.cover),
                              ),
                            ),
                          ),
                          const SizedBox(width: 5,),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(widget.documentSnapshot['name']==null?"Anonymous Apple User":"${widget.documentSnapshot['name']}",style: const TextStyle(color: Colors.black,fontWeight: FontWeight.bold),),
                                Text("${widget.documentSnapshot['email']}",style: const TextStyle(color: Colors.black,fontWeight: FontWeight.bold),),
                              ],
                            ),
                          )

                        ],
                      ),
                      const SizedBox(height: 10,),
                      Text("Location : ${list[index]['address']??""}",style:  TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?18:13),),
                      const SizedBox(height: 5,),
                      Text.rich(TextSpan(text: "", children: [
                        TextSpan(
                            text: "Started at :",
                            style: GoogleFonts.roboto(textStyle:TextStyle(
                                fontWeight: FontWeight.w400,
                                color: AppColor.primaryColor,
                                fontSize: getDeviceType()=="ipad"?18:12 ) )),
                        TextSpan(
                          text: "${getStartDate(widget.documentSnapshot['start_time'],widget.documentSnapshot['type'])}",
                          style: GoogleFonts.roboto(textStyle:TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF061c33),
                              fontSize: getDeviceType()=="ipad"?18:12) ),
                        ),


                      ])),
                      const SizedBox(height: 5,),
                      Text.rich(TextSpan(text: "", children: [
                        TextSpan(
                            text: "Expires on :",
                            style: GoogleFonts.roboto(textStyle:TextStyle(
                                fontWeight: FontWeight.w400,
                                color:AppColor.primaryColor,
                                fontSize: getDeviceType()=="ipad"?18:12 ) )),
                        TextSpan(
                          text: "${getEndDate(widget.documentSnapshot['start_time'],widget.documentSnapshot['type'])}",
                          style: GoogleFonts.roboto(textStyle:TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF061c33),
                              fontSize: getDeviceType()=="ipad"?18:12) ),
                        ),


                      ])),
                      const SizedBox(height: 5,),
                      Text("Status : ${list[index]['status']??""}",style:  TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?18:13),),
                      const SizedBox(height: 5,),
                      list[index]['status']=="Hold"?CommonButton(onPressed: (){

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
                                      crossAxisAlignment:
                                      CrossAxisAlignment.center,
                                      children: [
                                        "Alert!".apply(
                                            fontWeight: FontWeight.w500,
                                            color: Colors.black,
                                            fontSize: 14),
                                        Utils.height(15.h),
                                        "Are you sure you want to add back this deleted home?"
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
                                                var homes=widget.documentSnapshot['homes'].toString().split(",");
                                                homes.add(list[index]['name']);
                                                var mainName="";
                                                for (var action in homes) {
                                                  mainName="$mainName,${action} ";
                                                }

                                                mainName=mainName.substring(1,mainName.length-1);
                                                FirebaseFirestore.instance.collection('subscription').doc(widget.documentSnapshot.id).update(
                                                    {"homes":mainName});

                                                FirebaseFirestore.instance.collection('homes').doc(list[index].id).update(
                                                    {"status":"Complete"});
                                                getAllHomes();

                                                var sec_token=await FirebaseFirestore.instance.collection("user").doc(widget.documentSnapshot['uid']).get();
                                                AccessTokenFirebase accessTokenFirebase = AccessTokenFirebase();
                                                String token = await accessTokenFirebase.getAccessToken();
                                                Map<String, String> headers = {
                                                  HttpHeaders.contentTypeHeader: 'application/json',
                                                  HttpHeaders.authorizationHeader: 'Bearer ${token}'
                                                };
                                                var body= {
                                                  "message":{
                                                    "notification": {
                                                      "title": "Alert",
                                                      "body": "Your home has been successfully added back to your plan.",
                                                      "image": "",
                                                    },
                                                    "android": {
                                                      "notification": {
                                                        "sound": "default",
                                                        "channel_id": "nightwatch"
                                                      }
                                                    },
                                                    "data":{
                                                      "type":"back_deleted_home",
                                                      "title": "Alert",
                                                      "body": "Your home has been successfully added back to your plan.",
                                                      "image": "",
                                                      "securityId":"",
                                                      "securityName":"",
                                                      "securityImage":"",
                                                      "userImage":"",
                                                      "userName":"",
                                                      "userId":"",
                                                      "uid":widget.documentSnapshot['uid']
                                                    },
                                                    "apns": {
                                                      "payload": {
                                                        "aps": {
                                                          "sound": "default",
                                                          'badge':1,
                                                          "alert":{
                                                            "title": "Alert",
                                                            "body": "Your home has been successfully added back to your plan.",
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

                                              }, child: "Yes".apply(fontWeight: FontWeight.w500, color: Colors.white, fontSize: 18),
                                                style: FilledButton.styleFrom(
                                                    backgroundColor: AppColor.primaryColor.withOpacity(0.5)
                                                ),
                                              ),
                                            ),
                                            SizedBox(width: 10,),
                                            Expanded(
                                              child: FilledButton(onPressed: () async{
                                                Navigator.pop(context);

                                              }, child: "No".apply(fontWeight: FontWeight.w500, color: Colors.white, fontSize: 18),
                                                style: FilledButton.styleFrom(
                                                    backgroundColor: AppColor.primaryColor
                                                ),
                                              ),
                                            ),
                                          ],
                                        )
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            });

                      }, loading: false, btnName: "Add Back", btnColor: AppColor.primaryColor, elevation: 10, txtColor: Colors.white):SizedBox()





                    ],
                  ),
                ),
              ),
            );

          },
        )



      ),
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
