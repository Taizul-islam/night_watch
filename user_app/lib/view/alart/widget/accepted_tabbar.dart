import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:nightwatch/res/colors/app_color.dart';
import 'package:nightwatch/view/map/directional_map.dart';

import '../../../utils/utils.dart';
import '../../chat/chat_screen.dart';


class AcceptedTabBar extends StatelessWidget {
  const AcceptedTabBar({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection("alert").where("user_uid",isEqualTo: FirebaseAuth.instance.currentUser?.uid).where("status",isEqualTo: "Accepted").snapshots(),
       // stream: FirebaseFirestore.instance.collection("alert").where("user_uid",isEqualTo: FirebaseAuth.instance.currentUser?.uid).where("status",isEqualTo: "Pending").snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Text('Error: ${snapshot.error}');
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return  const Center(child: CircularProgressIndicator());
          }
          if(snapshot.hasData&&snapshot.data!.docs.isEmpty){
            return  Center(child: Text("No Accepted Alert Available",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?20:18),));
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
                            Container(
                              height:getDeviceType() == "ipad"?50: 40,
                              width:getDeviceType() == "ipad"?50: 40,
                              decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  image: DecorationImage(image: AssetImage("assets/images/avater.png"),fit: BoxFit.cover)
                              ),
                            ),
                            const SizedBox(width: 10,),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(snapshot.data!.docs[index]['sec_name'].toString().isEmpty?"Night Watch Security":"${snapshot.data!.docs[index]['sec_name']}",style:  TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType() == "ipad"?20:16),),
                                  Text(formatDateTime(snapshot.data!.docs[index]['accepted_time']),style:  TextStyle(fontSize: getDeviceType() == "ipad"?18:12),),
                                ],
                              ),
                            )



                          ],
                        ),
                        const SizedBox(height: 10,),
                        Text("Alert : ${snapshot.data!.docs[index]['reason']}",style: TextStyle(fontSize: getDeviceType() == "ipad"?18:14),),
                        const SizedBox(height: 5,),
                        Text("Status : ${snapshot.data!.docs[index]['status']}",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold,
                        fontSize: getDeviceType() == "ipad"?18:14),),
                        const SizedBox(height: 10,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [

                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () async{
                                  Get.to(DirectionalMap(userImage: "", userName: "", docID: ""));
                                  // Get.to(()=>DirectionScreen(long: model.longitude, lati: model.latitude, securityAlertModel: model, userModel: model.userModel,));
                                  // await _launchUrl(Uri.parse("https://www.google.com/maps/search/?api=1&query=${model.latitude},${model.longitude}"));
                                },
                                style: const ButtonStyle(
                                  backgroundColor:WidgetStatePropertyAll(Colors.blueAccent),
                                  shape: WidgetStatePropertyAll(
                                      RoundedRectangleBorder(
                                          borderRadius: BorderRadius.all(Radius.circular(10))
                                      )
                                  ),

                                ),
                                icon: const Icon(Icons.edit_location_sharp,color: Colors.white,),
                                label:  Text("Direction",style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold,
                                fontSize: getDeviceType() == "ipad"?18:14),),
                              ),
                            ),

                            const SizedBox(width: 20,),

                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  Get.to(()=>ChatScreen(call: 'user',
                                    securityId: '${snapshot.data!.docs[index]['sec_uid']}',
                                    securityImage: '${snapshot.data!.docs[index]['sec_image']}',
                                    securityName: '${snapshot.data!.docs[index]['sec_name']}',));
                                },
                                style:  ButtonStyle(
                                  backgroundColor:WidgetStatePropertyAll(AppColor.primaryColor),
                                  shape:  const WidgetStatePropertyAll(
                                      RoundedRectangleBorder(
                                          borderRadius: BorderRadius.all(Radius.circular(10))
                                      )
                                  ),

                                ),
                                icon: const Icon(Icons.chat,color: Colors.white,),
                                label:  Text("Chat",style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold,
                                fontSize: getDeviceType() == "ipad"?18:14),),
                              ),
                            ),

                          ],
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
                        Container(
                          height: 40,
                          width: 40,
                          decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              image: DecorationImage(image: AssetImage("assets/images/avater.png"),fit: BoxFit.cover)
                          ),
                        ),
                        const SizedBox(width: 10,),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("${snapshot.data!.docs[index]['sec_name']}",style: const TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: 16),),
                              Text(formatDateTime(snapshot.data!.docs[index]['accepted_time']),style: const TextStyle(fontSize: 12),),
                            ],
                          ),
                        )



                      ],
                    ),
                    const SizedBox(height: 10,),
                    Text("Alert : ${snapshot.data!.docs[index]['reason']}"),
                    const SizedBox(height: 5,),
                    Text("Status : ${snapshot.data!.docs[index]['status']}",style:const TextStyle(color: Colors.black,fontWeight: FontWeight.bold),),
                    const SizedBox(height: 10,),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [

                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () async{
                               Get.to(DirectionalMap(userImage: "", userName: "", docID: ""));
                              // Get.to(()=>DirectionScreen(long: model.longitude, lati: model.latitude, securityAlertModel: model, userModel: model.userModel,));
                              // await _launchUrl(Uri.parse("https://www.google.com/maps/search/?api=1&query=${model.latitude},${model.longitude}"));
                            },
                            style: const ButtonStyle(
                              backgroundColor:WidgetStatePropertyAll(Colors.blueAccent),
                              shape: WidgetStatePropertyAll(
                                  RoundedRectangleBorder(
                                      borderRadius: BorderRadius.all(Radius.circular(10))
                                  )
                              ),

                            ),
                            icon: const Icon(Icons.edit_location_sharp,color: Colors.white,),
                            label: const Text("Direction",style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold),),
                          ),
                        ),

                        const SizedBox(width: 20,),

                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Get.to(()=>ChatScreen(call: 'user',
                                securityId: '${snapshot.data!.docs[index]['sec_uid']}',
                                securityImage: '${snapshot.data!.docs[index]['sec_image']}',
                                securityName: '${snapshot.data!.docs[index]['sec_name']}',));
                            },
                            style:  ButtonStyle(
                              backgroundColor:WidgetStatePropertyAll(AppColor.primaryColor),
                              shape:  const WidgetStatePropertyAll(
                                  RoundedRectangleBorder(
                                      borderRadius: BorderRadius.all(Radius.circular(10))
                                  )
                              ),

                            ),
                            icon: const Icon(Icons.chat,color: Colors.white,),
                            label: const Text("Chat",style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold),),
                          ),
                        ),

                      ],
                    ),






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
