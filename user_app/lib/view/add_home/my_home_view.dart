
import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:badges/badges.dart' as badges;
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:nightwatch/res/colors/app_color.dart';
import 'package:nightwatch/utils/extensions.dart';
import 'package:nightwatch/utils/utils.dart';
import 'package:nightwatch/view/add_home/add_area.dart';
import 'package:nightwatch/view/map/ui/add_address.dart';
import 'package:nightwatch/view/subscription/subscription.dart';
import 'package:nightwatch/view/widget/common_button.dart';

import '../../res/assets/image_assets.dart';
import '../../view_models/controller/main/main_view_controller.dart';
import '../chat/chat_with_admin_view.dart';
class MyHomeView extends StatefulWidget {
  final int from;
  const MyHomeView({super.key,required this.from});

  @override
  State<MyHomeView> createState() => _MyHomeViewState();
}

class _MyHomeViewState extends State<MyHomeView> {
  final mController=Get.put(MainViewController());

  @override
  Widget build(BuildContext context) {
    return  AnnotatedRegion(
      value: const SystemUiOverlayStyle(
          statusBarColor: Colors.white,
          statusBarBrightness: Brightness.light,
          systemNavigationBarColor: AppColor.whiteColor,
          systemNavigationBarIconBrightness: Brightness.light,
          statusBarIconBrightness: Brightness.dark),
      child: Scaffold(
        backgroundColor: AppColor.whiteColor,
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          title: "My Homes".apply(fontWeight: FontWeight.w400, color: AppColor.primaryColor, fontSize: getDeviceType()=="ipad"?20:22.sp),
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
          child: Padding(
            padding: const EdgeInsets.only(left: 24,right: 24,bottom: 20,top: 20),
            child: Column(
              children: [
                Expanded(child: StreamBuilder(
                  stream: FirebaseFirestore.instance.collection('homes')
                      .where("uid",isEqualTo: FirebaseAuth.instance.currentUser!.uid).snapshots(),
                  builder: (context,snap) {

                    if(snap.connectionState==ConnectionState.waiting){
                      return Center(
                        child: CircularProgressIndicator(),
                      );
                    }

                    if(snap.hasData&&snap.data!.docs.isEmpty){
                      return Center(
                        child: "No Home".apply(fontWeight: FontWeight.w500, color: Colors.black, fontSize: 20),
                      );
                    }
                    var list=snap.data!.docs.where((test)=>(test['status']=="Complete")||(test['status']=="Pending")).toList();

                    if(list.isEmpty){
                      return Center(
                        child: "No Home".apply(fontWeight: FontWeight.w500, color: Colors.black, fontSize: 20),
                      );
                    }

                    return ListView.builder(
                      itemBuilder: (context,index){
                        return Slidable(
                          endActionPane: ActionPane(
                            extentRatio: 0.3,
                            motion: const BehindMotion(),
                            children: [SlidableAction(
                              flex: 2,
                              onPressed: (c) {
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
                                                "Confirm Deletion!".apply(
                                                    fontWeight: FontWeight.w500,
                                                    color: Colors.black,
                                                    fontSize: 14),
                                                Utils.height(15.h),
                                                "Are you sure you want to delete this home? ${list[index]['status']=="Pending"?"":"Once deleted, it will no longer be eligible for service under your current plan."}"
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

                                                        FirebaseFirestore.instance.collection('subscription').where("home_ids",arrayContainsAny: [list[index].id]).get().then((onValue){
                                                          if(onValue.docs.isNotEmpty){
                                                            for (var action in onValue.docs) {
                                                              var homes=action.data()['homes'].toString().split(",");
                                                              homes.removeWhere((test)=>test.toString().trim()==list[index]['name']);
                                                              var mainName="";
                                                              for (var action in homes) {
                                                                mainName="$mainName,${action} ";
                                                              }

                                                              mainName=mainName.substring(1,mainName.length-1);
                                                              log("message main string $mainName");
                                                              FirebaseFirestore.instance.collection('subscription').doc(action.id).update(
                                                                  {"homes":mainName});
                                                            }
                                                          }
                                                        });
                                                        if(list[index]['status']=="Complete"){
                                                          FirebaseFirestore.instance.collection('homes').doc(list[index].id).update(
                                                              {"status":"Hold"});
                                                          mController.checkRemainingTime();
                                                          Navigator.pop(context);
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
                                                                          "Important message!".apply(
                                                                              fontWeight: FontWeight.w500,
                                                                              color: Colors.black,
                                                                              fontSize: 14),
                                                                          Utils.height(15.h),
                                                                          "If this was done by accident, please contact support for assistance."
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

                                                                                  Navigator.pop(context);
                                                                                 // Navigator.pop(context);


                                                                                }, child: "Okay".apply(fontWeight: FontWeight.w500, color: Colors.white, fontSize: 18),
                                                                                  style: FilledButton.styleFrom(
                                                                                      backgroundColor: AppColor.primaryColor.withOpacity(0.5)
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
                                                        }else{
                                                          FirebaseFirestore.instance.collection('homes').doc(list[index].id).delete();
                                                          Navigator.pop(context);
                                                        }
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
                              },


                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                              icon: Icons.delete_forever,
                              label: 'Delete',
                            ),],),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 15),
                            child: ListTile(

                              leading: CircleAvatar(
                                  radius: 30,
                                  child: Icon(Icons.home,size: 50,)),
                              title: "${list[index]['name'].toString().trim()}".apply(fontWeight: FontWeight.w600, color: Colors.black, fontSize: 15),
                              subtitle: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [

                                  "${list[index]['address'].toString().trim()}".apply(fontWeight: FontWeight.w500, color: Colors.black, fontSize: 12),
                                  SizedBox(height: 5,),
                                  "Status: ${getPerfextText(list[index]['status'].toString().trim())}".apply(fontWeight: FontWeight.w500, color: Colors.black, fontSize: 12),
                                ],
                              ),

                            ),
                          ),
                        );
                      },itemCount: list.length,);


                  }
                )),
                StreamBuilder(
                    stream: FirebaseFirestore.instance.collection('homes')
                        .where("uid",isEqualTo: FirebaseAuth.instance.currentUser!.uid)
                        .where("status",isEqualTo: "Pending").snapshots(),
                    builder: (context, snap) {
                      if(snap.connectionState==ConnectionState.waiting){
                        return CommonButton(onPressed: false?(){}:null, loading: false, btnName: "Continue", btnColor: AppColor.primaryColor, elevation: 10, txtColor: Colors.white);
                      }
                      if(snap.hasData&&snap.data!.docs.isEmpty){
                        return CommonButton(onPressed: false?(){}:null, loading: false, btnName: "Continue", btnColor: AppColor.primaryColor, elevation: 10, txtColor: Colors.white);
                      }

                      return Column(
                        children: [
                          "Notice: You can add more homes to your account by selecting a new plan. Click the icon below to continue.".apply(fontWeight: FontWeight.normal, color: Colors.grey, fontSize: getDeviceType()=="ipad"?20:14,
                              textAlign: TextAlign.center),
                          snap.hasData&&snap.data!.docs.length>=1?SizedBox(height: 100,):SizedBox(),
                          CommonButton(onPressed: ()async{
                           var c= await FirebaseFirestore.instance.collection('homes')
                                .where("uid",isEqualTo: FirebaseAuth.instance.currentUser!.uid).where("status",isEqualTo: "Pending").get();
                           if(c.docs.isEmpty){
                             Utils.snackBar("Message", "Sorry, you have no pending homes. Please add a home to continue.");
                             return ;
                           }
                           var s= await FirebaseFirestore.instance.collection('subscription')
                               .where("uid",isEqualTo: FirebaseAuth.instance.currentUser!.uid).where("status",isEqualTo: "Pending").get();
                           if(s.docs.isNotEmpty){
                             Utils.snackBar("Message", "You have a pending subscription request. Please wait for admin approval before proceeding.");
                             return ;
                           }
                           Get.to(() => SubscriptionView(count: c.docs.length, from: widget.from,));
                          }, loading: false, btnName: "Continue", btnColor: AppColor.primaryColor, elevation: 10, txtColor: Colors.white),
                        ],
                      );
                    }
                )

          
              ],
            ),
          ),
        ),

        floatingActionButton:Padding(
          padding: const EdgeInsets.only(bottom: 60),
          child: FloatingActionButton(onPressed: () {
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
                            "Important Message:".apply(
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                                fontSize: 14),
                            Utils.height(15.h),
                            "Please select the exact location of your home. Once confirmed, this cannot be changed during an active plan. Ensure the pin is accurately placed for optimal service."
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
                                      Navigator.pop(context);
                                      Get.to( MapPage());
                                      //Get.to( SelectArea());
                                    }, child: "Okay".apply(fontWeight: FontWeight.w500, color: Colors.white, fontSize: 18),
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
                    ),
                  );
                });



          },
            backgroundColor: AppColor.primaryColor,
             shape: RoundedRectangleBorder(
               borderRadius: BorderRadius.circular(100)
             ),
            child: const Icon(Icons.add_home,color: Colors.white,),
          ),
        ),
      ),
    );
  }

  getPerfextText(String trim) {
    if(trim=="Pending"){
      return "Pending";
    }else{
      return "Approved by Admin";
    }
  }

}
