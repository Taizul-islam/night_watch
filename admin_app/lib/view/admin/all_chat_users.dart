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
import 'package:nightwatchadmin/view/chat/chat_with_admin_view.dart';
import 'package:nightwatchadmin/view_models/controller/main/main_view_controller.dart';
import 'package:shimmer/shimmer.dart';
import '../../res/assets/image_assets.dart';
import '../../res/colors/app_color.dart';
import '../../utils/access_token_firebase.dart';

class AllChatUsers extends StatefulWidget {
  const AllChatUsers({super.key});

  @override
  State<AllChatUsers> createState() => _AllChatUsersState();
}

class _AllChatUsersState extends State<AllChatUsers> {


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
          title: const Text("Chat Assistant",style: TextStyle(color: AppColor.primaryColor,fontWeight: FontWeight.bold,fontSize: 18),),
          leading: IconButton(
            onPressed: (){
              Navigator.pop(context);
            },
            icon: SvgPicture.asset(ImageAssets.arrowBackIcon),
          ),
        ),


        body: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection("user").snapshots(),
          builder: (context, snapshot)  {
            if (snapshot.hasError) {
              return Text('Error: ${snapshot.error}');
            }
            if (snapshot.connectionState == ConnectionState.waiting) {
              return  const Center(child: CircularProgressIndicator());
            }
            if(snapshot.hasData&&snapshot.data!.docs.isEmpty){
              return  Center(child: Text("No User Available",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?20:18),));
            }
            List<QueryDocumentSnapshot> dl=[];
            for (var action in snapshot.data!.docs) {
              var d=action.data() as Map;
              log("message hhhh ${d} path ");
              if(d['ad_chat']==1){
                dl.add(action);
              }
            }
            log("message total lenght ${dl.length}");
            return
              getDeviceType() == "ipad"
                  ? StaggeredGridView.countBuilder(
                  crossAxisCount: 12,
                  itemCount: dl.length,
                  padding: EdgeInsets.symmetric(horizontal: 24,vertical: 20),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: GestureDetector(

                        onTap: (){
                          Get.to(ChatWithAdminView(uid: dl[index]['uid'],token: "",));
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
                                    imageUrl:  "${dl[index]['image']}",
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
                                        Text(dl[index]['name']==null?"Anonymous Apple User":"${snapshot.data!.docs[index]['name']}",style: const TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: 20),),
                                        Text("${dl[index]['email']}",style: const TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: 18),),
                                      ],
                                    ),
                                  )

                                ],
                              ),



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
              itemCount: dl.length,
              shrinkWrap: true,
              padding: EdgeInsets.symmetric(horizontal: 24),
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: GestureDetector(
                    onTap: (){
                      Get.to(ChatWithAdminView(uid: dl[index]['uid'],token: "",));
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
                                imageUrl:  "${dl[index]['image']}",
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
                                    Text(dl[index]['name']==null?"Anonymous Apple User":"${dl[index]['name']}",style: const TextStyle(color: Colors.black,fontWeight: FontWeight.bold),),
                                    Text("${dl[index]['email']}",style: const TextStyle(color: Colors.black,fontWeight: FontWeight.bold),),
                                  ],
                                ),
                              )

                            ],
                          ),


                        ],
                      ),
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
