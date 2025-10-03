import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../../../../utils/utils.dart';


class AllAdminAcceptedTabBar extends StatelessWidget {
  const AllAdminAcceptedTabBar({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection("security").where("type",isEqualTo: 1).where("status",isEqualTo: "Complete").snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Text('Error: ${snapshot.error}');
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return  const Center(child: CircularProgressIndicator());
          }
          if(snapshot.hasData&&snapshot.data!.docs.isEmpty){
            return  Center(child: Text("No Accepted Application Available",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?20:18),));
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
