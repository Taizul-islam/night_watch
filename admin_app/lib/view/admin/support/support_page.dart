import 'dart:developer';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:nightwatchadmin/utils/extensions.dart';

import '../../../res/assets/image_assets.dart';
import '../../../utils/utils.dart';


class Feedback {
  String k;
  String name;
  String subject;
  String email;
  String message;
  int time;

  Feedback(this.k,this.name, this.subject, this.email,this.message,this.time);


}


class AllFeedbackPage extends StatefulWidget {
  const AllFeedbackPage({super.key});

  @override
  State<AllFeedbackPage> createState() => _AllFeedbackPageState();
}

class _AllFeedbackPageState extends State<AllFeedbackPage> {
  List<Feedback> vehicleList=[];
  bool loading=true;
  @override
  void initState() {
    getData();

    super.initState();
  }
  void getData() async{
    vehicleList.clear();


    CollectionReference vehicleRef = FirebaseFirestore.instance.collection('faq');
    vehicleRef.get().then((value) {
      for(var i in value.docs){
        var d=i.data() as Map;

        log("message ${i.id}");


        Feedback vehicle=Feedback(i.id,d['name'], d['subject'], d['email'],d['message'],d['time']);
        vehicleList.add(vehicle);
      }
      loading=false;
      setState(() {

      });
    });


  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

        appBar: AppBar(
          title: "Tech Support".apply(fontWeight: FontWeight.w600, color: Colors.black, fontSize: 18),
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          foregroundColor: Colors.white,
          shadowColor: Colors.transparent,
          leading: IconButton(
            onPressed: (){
              Navigator.pop(context);
            },
            icon: SvgPicture.asset(ImageAssets.arrowBackIcon),
          ),
        ),
        body: SafeArea(
          child: loading?
              const Center(child: CircularProgressIndicator()):

                   ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20,vertical: 20),
                itemCount: vehicleList.length,
                itemBuilder: (context, index) {
                  return Container(
                    margin: EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.black45)
                    ),
                    padding: const EdgeInsets.all(10),
                    child: ListTile(
                      title: Text("Name: ${vehicleList[index].name??""} ",style: TextStyle(fontWeight: FontWeight.w600,fontSize: getDeviceType()=="ipad"?20:13,color:Colors.black),),
                      subtitle: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Subject: ${vehicleList[index].subject??""} ",style: TextStyle(fontWeight: FontWeight.w600,fontSize: getDeviceType()=="ipad"?18:13,color:Colors.black),),
                          Text("Email: ${vehicleList[index].email??""} ",style: TextStyle(fontWeight: FontWeight.w600,fontSize: getDeviceType()=="ipad"?18:13,color:Colors.black),),
                          Text("Message: ${vehicleList[index].message??""} ",style: TextStyle(fontWeight: FontWeight.w600,fontSize: getDeviceType()=="ipad"?18:12,color:Colors.black),),
                          Text("Sent At: ${getDate(vehicleList[index].time??0)} ",style: TextStyle(fontWeight: FontWeight.w600,fontSize: getDeviceType()=="ipad"?18:12,color:Colors.black),),
                        ],
                      ),



                    ),
                  );
                }),
        ));
  }

  getDate(int s) {
    DateTime expireDate = Timestamp.fromMillisecondsSinceEpoch(s).toDate();
    return expireDate.toString().substring(0,10);

  }
}
