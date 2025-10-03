import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:full_screen_image/full_screen_image.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:intl/intl.dart';
import 'package:nightwatchadmin/utils/extensions.dart';
import 'package:nightwatchadmin/view_models/controller/main/main_view_controller.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../../../res/colors/app_color.dart';
import '../../../utils/utils.dart';
import '../../widget/common_button.dart';

class SecurityCompletedTabBar extends StatelessWidget {
  const SecurityCompletedTabBar({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection("security").where("type",isEqualTo: 2).where("status",isEqualTo: "Complete").snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Text('Error: ${snapshot.error}');
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return  const Center(child: CircularProgressIndicator());
          }
          if(snapshot.hasData&&snapshot.data!.docs.isEmpty){
            return  Center(child: Text("No Completed Security Request",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?20:18),));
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
                          color: Colors.white
                      ),
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          Row(
                            children: [

                              Container(
                                height: getDeviceType() == "ipad"?60:50,
                                width: getDeviceType() == "ipad"?60:50,
                                decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    image: DecorationImage(image: AssetImage("assets/images/sp_logo.png"),fit: BoxFit.cover)
                                ),
                              ),
                              const SizedBox(width: 10,),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text("${snapshot.data!.docs[index]['name']}",style:  TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType() == "ipad"?20:15),),
                                    Text("${snapshot.data!.docs[index]['email']}",style:  TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType() == "ipad"?20:15),),
                                    Text(
                                      "${formatDateTime(snapshot.data!.docs[index]['timestamp'])}",
                                      style:  TextStyle(
                                          color: Colors.black,
                                          fontWeight: FontWeight.normal
                                          ,fontSize: getDeviceType() == "ipad"?20:15),
                                    ),

                                  ],
                                ),
                              )


                            ],
                          ),
                          const SizedBox(height: 20,),
                          Text("Mobile : ${snapshot.data!.docs[index]['mobile']}",style:  TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType() == "ipad"?20:15),),
                          const SizedBox(height: 10,),
                          Text("Account Status : ${snapshot.data!.docs[index]['status']}",style:  TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType() == "ipad"?20:15),),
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
                          GetBuilder<MainViewController>(
                              builder: (control) {
                                return Visibility(
                                    visible: control.userTypeId.value==3,
                                    child: Column(
                                      children: [
                                        const SizedBox(
                                          height: 10,
                                        ),
                                        CommonButton(
                                            onPressed: () async {
                                              showDialog(
                                                  context: context,

                                                  builder: (context) {
                                                    return Dialog(
                                                      backgroundColor: Colors.transparent,
                                                      child: Container(
                                                        padding: const EdgeInsets.all(15.0),

                                                        decoration: BoxDecoration(
                                                            color: Colors.white,
                                                            borderRadius: BorderRadius.circular(20)
                                                        ),
                                                        margin: EdgeInsets.symmetric(horizontal: getDeviceType()=="ipad"?ScreenUtil().screenWidth*0.3:0),
                                                        child: Column(
                                                          mainAxisSize: MainAxisSize.min,
                                                          crossAxisAlignment:
                                                          CrossAxisAlignment.center,
                                                          children: [
                                                            "Alert!".apply(
                                                                fontWeight: FontWeight.w500,
                                                                color: Colors.black,
                                                                fontSize: getDeviceType()=="ipad"?20:14),
                                                            Utils.height(15.h),
                                                            "Are you sure you want to delete this user?"
                                                                .apply(
                                                                fontWeight: FontWeight.w400,
                                                                color:  Colors.black,
                                                                textAlign: TextAlign.center,
                                                                fontSize: getDeviceType()=="ipad"?18:12),
                                                            Utils.height(20.h),
                                                            Row(
                                                              children: [
                                                                Expanded(
                                                                    child: FilledButton(onPressed: () {
                                                                      Get.back();

                                                                    }, child: "No".apply(fontWeight: FontWeight.w500, color: Colors.black, fontSize: 18),

                                                                      style: FilledButton.styleFrom(
                                                                          backgroundColor: Colors.grey
                                                                      ),

                                                                    )
                                                                ),
                                                                Utils.width(20.w),
                                                                Expanded(
                                                                    child: FilledButton(onPressed: () async{
                                                                      FirebaseFirestore.instance.collection("security").doc(snapshot.data!.docs[index]['uid']).delete();
                                                                      FirebaseFirestore.instance.collection("notification").where("uid",isEqualTo: snapshot.data!.docs[index]['uid']).get().then((onValue){
                                                                        for(var d in onValue.docs){
                                                                          FirebaseFirestore.instance.collection("notification").doc(d.id).delete();
                                                                        }
                                                                      });
                                                                      Utils.snackBar(
                                                                          "Message", "Security User Deleted Successfully");
                                                                      Navigator.pop(context);

                                                                    }, child: "Yes".apply(fontWeight: FontWeight.w500, color: Colors.white, fontSize: 18),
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
                                                    );
                                                  });


                                            },
                                            loading: false,
                                            btnName: "Delete",
                                            btnColor: Colors.red,
                                            elevation: 10,
                                            txtColor: Colors.white)
                                      ],
                                    ));
                              }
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
                      color: Colors.white
                  ),
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      Row(
                        children: [

                          Container(
                            height: getDeviceType() == "ipad"?60:40,
                            width: getDeviceType() == "ipad"?60:40,
                            decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                image: DecorationImage(image: AssetImage("assets/images/sp_logo.png"),fit: BoxFit.cover)
                            ),
                          ),
                          const SizedBox(width: 10,),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("${snapshot.data!.docs[index]['name']}",style:  TextStyle(color: Colors.black,fontWeight: FontWeight.w500,fontSize: getDeviceType() == "ipad"?20:15),),
                                Text("${snapshot.data!.docs[index]['email']}",style:  TextStyle(color: Colors.black,fontWeight: FontWeight.w400,fontSize: getDeviceType() == "ipad"?20:12),),
                                Text(
                                  "${formatDateTime(snapshot.data!.docs[index]['timestamp'])}",
                                  style:  TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.normal
                                      ,fontSize: getDeviceType() == "ipad"?20:12),
                                ),

                              ],
                            ),
                          )


                        ],
                      ),
                      const SizedBox(height: 5,),
                      Text("Mobile : ${snapshot.data!.docs[index]['mobile']}",style:  TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType() == "ipad"?20:12),),
                      const SizedBox(height: 5,),
                      Text("Account Status : ${snapshot.data!.docs[index]['status']}",style:  TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType() == "ipad"?20:12),),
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
                      GetBuilder<MainViewController>(
                        builder: (control) {
                          return Visibility(
                            visible: control.userTypeId.value==3,
                              child: Column(
                            children: [
                              const SizedBox(
                                height: 10,
                              ),
                              CommonButton(
                                  onPressed: () async {
                                    showDialog(
                                        context: context,

                                        builder: (context) {
                                          return Dialog(
                                            backgroundColor: Colors.white,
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
                                                  "Are you sure you want to delete this user?"
                                                      .apply(
                                                      fontWeight: FontWeight.w400,
                                                      color:  Colors.black,
                                                      textAlign: TextAlign.center,
                                                      fontSize: 12),
                                                  Utils.height(20.h),
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                          child: FilledButton(onPressed: () {
                                                            Get.back();

                                                          }, child: "No".apply(fontWeight: FontWeight.w500, color: Colors.black, fontSize: 18),

                                                            style: FilledButton.styleFrom(
                                                                backgroundColor: Colors.grey
                                                            ),

                                                          )
                                                      ),
                                                      Utils.width(20.w),
                                                      Expanded(
                                                          child: FilledButton(onPressed: () async{
                                                            FirebaseFirestore.instance.collection("security").doc(snapshot.data!.docs[index]['uid']).delete();
                                                            FirebaseFirestore.instance.collection("notification").where("uid",isEqualTo: snapshot.data!.docs[index]['uid']).get().then((onValue){
                                                              for(var d in onValue.docs){
                                                                FirebaseFirestore.instance.collection("notification").doc(d.id).delete();
                                                              }
                                                            });
                                                            Utils.snackBar(
                                                                "Message", "Security User Deleted Successfully");
                                                            Navigator.pop(context);

                                                          }, child: "Yes".apply(fontWeight: FontWeight.w500, color: Colors.white, fontSize: 18),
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
                                          );
                                        });


                                  },
                                  loading: false,
                                  btnName: "Delete",
                                  btnColor: Colors.red,
                                  elevation: 10,
                                  txtColor: Colors.white)
                            ],
                          ));
                        }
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
