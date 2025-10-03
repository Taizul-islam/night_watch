
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';

import '../../../utils/utils.dart';

class PendingTabBar extends StatelessWidget {
  const PendingTabBar({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection("alert").where("user_uid",isEqualTo: FirebaseAuth.instance.currentUser?.uid).where("status",isEqualTo: "Pending").snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Text('Error: ${snapshot.error}');
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return  const Center(child: CircularProgressIndicator());
        }
        if(snapshot.hasData&&snapshot.data!.docs.isEmpty){
          return  Center(child: Text("No Pending Alert Available",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?20:18),));
        }
        return
          getDeviceType() == "ipad"
              ? StaggeredGridView.countBuilder(
              crossAxisCount: 12,
              shrinkWrap: true,
              primary: false,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: snapshot.data!.docs.length,
              padding: EdgeInsets.zero,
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
                            height: getDeviceType() == "ipad"?50:40,
                            width: getDeviceType() == "ipad"?50:40,
                            fit: BoxFit.cover,
                            imageUrl:  "${snapshot.data!.docs[index]['user_image']}",
                            placeholder: (context, url) => Shimmer.fromColors(baseColor: Color(0xFFF0F0F0).withOpacity(0.5),
                                highlightColor: Colors.grey[500]!, child: Container(
                                  height: getDeviceType() == "ipad"?50:40,
                                  width: getDeviceType() == "ipad"?50:40,
                                  decoration: BoxDecoration(
                                      color: Color(0xFFF0F0F0).withOpacity(0.5),
                                      shape: BoxShape.circle
                                  ),
                                )
                            ),
                            errorWidget: (context, url, error) =>
                                Image.asset("assets/images/avater.png"),
                            imageBuilder: (context, imageProvider) => Container(
                              height: getDeviceType() == "ipad"?50:40,
                              width: getDeviceType() == "ipad"?50:40,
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
                                Text("${snapshot.data!.docs[index]['user_name']}",style:  TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType() == "ipad"?20:16),),
                                Text(formatDateTime(snapshot.data!.docs[index]['request_time']),style:  TextStyle(fontSize: getDeviceType() == "ipad"?17:12),)
                              ],
                            ),
                          )

                        ],
                      ),
                      const SizedBox(height: 10,),
                      Text("Alert : ${snapshot.data!.docs[index]['reason']}",style: TextStyle(fontSize: getDeviceType() == "ipad"?20:15),),
                      const SizedBox(height: 5,),
                      Text("Status : ${snapshot.data!.docs[index]['status']}",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold,
                      fontSize: getDeviceType() == "ipad"?18:15),),
                      const SizedBox(height: 10,),
                      SizedBox(
                        width: Get.width,
                        child: ElevatedButton(
                            onPressed: () {
                              FirebaseFirestore.instance.collection("alert").doc(snapshot.data!.docs[index].id).delete();
                            },
                            style: ButtonStyle(
                                backgroundColor: const WidgetStatePropertyAll(Colors.red),
                                shape: WidgetStatePropertyAll(
                                    RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10)
                                    )
                                )
                            ),
                            child:  Text("Cancel",style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold,fontSize: getDeviceType() == "ipad"?18:15),)
                        ),
                      )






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
                        height: getDeviceType() == "ipad"?50:40,
                        width: getDeviceType() == "ipad"?50:40,
                        fit: BoxFit.cover,
                        imageUrl:  "${snapshot.data!.docs[index]['user_image']}",
                        placeholder: (context, url) => Shimmer.fromColors(baseColor: Color(0xFFF0F0F0).withOpacity(0.5),
                            highlightColor: Colors.grey[500]!, child: Container(
                              height: getDeviceType() == "ipad"?50:40,
                              width: getDeviceType() == "ipad"?50:40,
                              decoration: BoxDecoration(
                                  color: Color(0xFFF0F0F0).withOpacity(0.5),
                                  shape: BoxShape.circle
                              ),
                            )
                        ),
                        errorWidget: (context, url, error) =>
                            Image.asset("assets/images/avater.png"),
                        imageBuilder: (context, imageProvider) => Container(
                          height: getDeviceType() == "ipad"?50:40,
                          width: getDeviceType() == "ipad"?50:40,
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
                            Text("${snapshot.data!.docs[index]['user_name']}",style:  TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType() == "ipad"?20:16),),
                            Text(formatDateTime(snapshot.data!.docs[index]['request_time']),style:  TextStyle(fontSize: getDeviceType() == "ipad"?17:12),)
                          ],
                        ),
                      )

                    ],
                  ),
                  const SizedBox(height: 10,),
                  Text("Alert : ${snapshot.data!.docs[index]['reason']}",style: TextStyle(fontSize: getDeviceType() == "ipad"?20:15),),
                  const SizedBox(height: 5,),
                  Text("Status : ${snapshot.data!.docs[index]['status']}",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold,
                      fontSize: getDeviceType() == "ipad"?18:15),),
                  const SizedBox(height: 10,),
                  SizedBox(
                    width: Get.width,
                    child: ElevatedButton(
                        onPressed: () {
                          FirebaseFirestore.instance.collection("alert").doc(snapshot.data!.docs[index].id).delete();
                        },
                        style: ButtonStyle(
                            backgroundColor: const WidgetStatePropertyAll(Colors.red),
                            shape: WidgetStatePropertyAll(
                                RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10)
                                )
                            )
                        ),
                        child:  Text("Cancel",style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold,fontSize: getDeviceType() == "ipad"?18:15),)
                    ),
                  )






                ],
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
