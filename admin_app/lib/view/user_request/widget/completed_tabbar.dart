import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:nightwatchadmin/view/user_request/all_homes_under_this_page.dart';
import 'package:nightwatchadmin/view/widget/common_button.dart';
import 'package:shimmer/shimmer.dart';

import '../../../res/colors/app_color.dart';
import '../../../utils/utils.dart';

class SubCompletedTabBar extends StatelessWidget {
  const SubCompletedTabBar({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection("subscription").where("status",isEqualTo: "Complete").snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Text('Error: ${snapshot.error}');
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return  const Center(child: CircularProgressIndicator());
          }
          if(snapshot.hasData&&snapshot.data!.docs.isEmpty){
            return  Center(child: Text("No Completed Payments",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?20:18),));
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

                              const SizedBox(width: 20,),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text("${snapshot.data!.docs[index]['name']==null?"Anonymous Apple User":"${snapshot.data!.docs[index]['name']}"}",style:  TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?20:18),),
                                    Text("${snapshot.data!.docs[index]['email']}",style:  TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?18:18),),
                                  ],
                                ),
                              )

                            ],
                          ),
                          const SizedBox(height: 20,),

                          Text("Payment Status : ${snapshot.data!.docs[index]['status']??""}",style:  TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?18:18),),
                          const SizedBox(height: 10,),
                          Text("Package Type : ${snapshot.data!.docs[index]['type'].toString().toUpperCase()}",style:  TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?18:18),),
                          const SizedBox(height: 10,),
                          Text("Total Paid : \$${snapshot.data!.docs[index]['price'].toString().toUpperCase()}",style:  TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?18:18),),
                          const SizedBox(height: 10,),
                          Text.rich(TextSpan(text: "", children: [
                            TextSpan(
                                text: "Started at :",
                                style: GoogleFonts.roboto(textStyle:TextStyle(
                                    fontWeight: FontWeight.w400,
                                    color: AppColor.primaryColor,
                                    fontSize: getDeviceType()=="ipad"?18:12 ) )),
                            TextSpan(
                              text: "${getStartDate(snapshot.data!.docs[index]['start_time'],snapshot.data!.docs[index]['type'])}",
                              style: GoogleFonts.roboto(textStyle:TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF061c33),
                                  fontSize: getDeviceType()=="ipad"?18:12) ),
                            ),


                          ])),
                          const SizedBox(height: 10,),
                          Text.rich(TextSpan(text: "", children: [
                            TextSpan(
                                text: "Expires on :",
                                style: GoogleFonts.roboto(textStyle:TextStyle(
                                    fontWeight: FontWeight.w400,
                                    color:AppColor.primaryColor,
                                    fontSize: getDeviceType()=="ipad"?18:12 ) )),
                            TextSpan(
                              text: "${getEndDate(snapshot.data!.docs[index]['start_time'],snapshot.data!.docs[index]['type'])}",
                              style: GoogleFonts.roboto(textStyle:TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF061c33),
                                  fontSize: getDeviceType()=="ipad"?18:12) ),
                            ),


                          ])),

                          const SizedBox(height: 5,),
                          CommonButton(onPressed: (){
                            Get.to(AllHomesUnderThisSub(documentSnapshot: snapshot.data!.docs[index]));
                          }, loading: false, btnName: "Visit All Homes", btnColor: AppColor.primaryColor, elevation: 10, txtColor: Colors.white)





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
            padding: EdgeInsets.symmetric(horizontal: 0),
            itemBuilder: (context, index) {
              return Container(
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    color: Color(0xFFf7f7f7)
                ),
                margin: EdgeInsets.only(bottom: 10),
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

                        const SizedBox(width: 10,),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("${snapshot.data!.docs[index]['name']==null?"Anonymous Apple User":"${snapshot.data!.docs[index]['name']}"}",style:  TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?20:16),),
                              Text("${snapshot.data!.docs[index]['email']}",style:  TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?18:13),),
                            ],
                          ),
                        )

                      ],
                    ),
                    const SizedBox(height: 10,),

                    Text("Payment Status : ${snapshot.data!.docs[index]['status']??""}",style:  TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?18:13),),
                    const SizedBox(height: 5,),
                    Text("Package Type : ${snapshot.data!.docs[index]['type'].toString().toUpperCase()}",style:  TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?18:13),),
                    const SizedBox(height: 5,),
                    Text("Total Paid : \$${snapshot.data!.docs[index]['price'].toString().toUpperCase()}",style:  TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?18:13),),
                    const SizedBox(height: 5,),
                    Text.rich(TextSpan(text: "", children: [
                      TextSpan(
                          text: "Started at :",
                          style: GoogleFonts.roboto(textStyle:TextStyle(
                              fontWeight: FontWeight.w400,
                              color: AppColor.primaryColor,
                              fontSize: getDeviceType()=="ipad"?18:12 ) )),
                      TextSpan(
                        text: "${getStartDate(snapshot.data!.docs[index]['start_time'],snapshot.data!.docs[index]['type'])}",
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
                        text: "${getEndDate(snapshot.data!.docs[index]['start_time'],snapshot.data!.docs[index]['type'])}",
                        style: GoogleFonts.roboto(textStyle:TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF061c33),
                            fontSize: getDeviceType()=="ipad"?18:12) ),
                      ),


                    ])),
                    const SizedBox(height: 5,),
                    CommonButton(onPressed: (){
                      Get.to(AllHomesUnderThisSub(documentSnapshot: snapshot.data!.docs[index]));
                    }, loading: false, btnName: "Visit All Homes", btnColor: AppColor.primaryColor, elevation: 10, txtColor: Colors.white)





                  ],
                ),
              );

            },
          );
        }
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
