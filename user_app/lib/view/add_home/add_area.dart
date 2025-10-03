
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../res/assets/image_assets.dart';
import 'package:http/http.dart' as http;
import '../../res/colors/app_color.dart';
import '../../utils/access_token_firebase.dart';
import '../auth/widgets/input_email_widget.dart';
import '../map/ui/add_address.dart';
import '../widget/common_button.dart';

class SelectArea extends StatefulWidget {
  @override
  _SelectAreaState createState() => _SelectAreaState();
}

class _SelectAreaState extends State<SelectArea> {
  String selectedAreaName="";
  bool loading=true;

  List<String> name=[];

  @override
  void initState() {
   // getName();
    super.initState();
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
          title: const Text("Select Service Area",style: TextStyle(color: AppColor.primaryColor,fontWeight: FontWeight.bold,fontSize: 18),),
          leading: IconButton(
            onPressed: (){
              Navigator.pop(context);
            },
            icon: SvgPicture.asset(ImageAssets.arrowBackIcon),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20,vertical: 20),
          child: Column(
            children: [
              Expanded(child: StreamBuilder(
                stream: loading?FirebaseFirestore.instance.collection("area").snapshots():null,
                builder: (context, snapshot) {
                  loading=false;
                  if (snapshot.hasError) {
                    return Text('Error: ${snapshot.error}');
                  }
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasData && snapshot.data!.docs.isEmpty) {
                    return const Center(
                        child: Text(
                          "No Service Area",
                          style:
                          TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                        ));
                  }
                  return SingleChildScrollView(
                    child: Wrap(
                      children: List.generate(snapshot.data!.docs.length, (index){
                        return Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: GestureDetector(
                            onTap: (){
                              selectedAreaName=snapshot.data!.docs[index]['name'];
                              setState(() {

                              });
                            },
                            child: Chip(label: Text("${snapshot.data!.docs[index]['name']}",style: TextStyle(color: Colors.white),),
                              avatar: Icon(Icons.add_location,color:Colors.white,),
                              backgroundColor: selectedAreaName==snapshot.data!.docs[index]['name']?AppColor.primaryColor.withOpacity(0.8):Colors.grey,
                            ),
                          ),
                        );
                      }),
                    ),
                  );
                }
              )),

              CommonButton(onPressed:selectedAreaName.isNotEmpty? (){

                 Get.to( MapPage(area: selectedAreaName,),transition: Transition.rightToLeft);
              }:null, loading: false, btnName: "Continue", btnColor: AppColor.primaryColor, elevation: 10, txtColor: Colors.white),
            ],
          ),
        ),
      ),
    );
  }

  void getName() {
    name.clear();
    selectedAreaName="";
    loading=true;

    FirebaseFirestore.instance.collection("area").get().then((onValue){
      for(var d in onValue.docs){
        var data=d.data() as Map;
        name.add(data['name']);
      }
    });
  }





}

