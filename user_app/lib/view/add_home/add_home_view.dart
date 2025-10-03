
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
class AddHomeView extends StatefulWidget {
  final String from;
  const AddHomeView({super.key,required this.from});

  @override
  State<AddHomeView> createState() => _AddHomeViewState();
}

class _AddHomeViewState extends State<AddHomeView> {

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
          title: "My Homes".apply(fontWeight: FontWeight.w400, color: AppColor.primaryColor, fontSize: getDeviceType()=="ipad"?18:22.sp),
          foregroundColor: Colors.white,
          shadowColor: Colors.transparent,
          // leading: widget.from=="splash"?null:IconButton(
          //   onPressed: (){
          //     Navigator.pop(context);
          //   },
          //   icon: SvgPicture.asset(ImageAssets.arrowBackIcon),
          // ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(left: 24,right: 24,bottom: 20,top: 20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: StreamBuilder(
                  stream: FirebaseFirestore.instance.collection('homes')
                      .where("uid",isEqualTo: FirebaseAuth.instance.currentUser?.uid).snapshots(),
                  builder: (context,snap) {

                    if(snap.connectionState==ConnectionState.waiting){
                      return Center(
                        child: CircularProgressIndicator(),
                      );
                    }

                    if(snap.hasData&&snap.data!.docs.isEmpty){
                      return Center(
                        child: "You have not added any homes as yet. Click the icon below to add your first home.".apply(fontWeight: FontWeight.w500, color: Colors.black, fontSize: 15,textAlign: TextAlign.center),
                      );
                    }

                    else {
                      return ListView.builder(
                        itemBuilder: (context,index){
                        return Slidable(

                          endActionPane: ActionPane(
                            extentRatio: 0.3,
                            motion: BehindMotion(), children: [

                            SlidableAction(

                              flex: 2,
                              onPressed: (c){
                                CollectionReference vehicleRef = FirebaseFirestore.instance.collection('homes');
                                vehicleRef.doc(snap.data!.docs[index].id).delete();
                                },
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                              icon: Icons.delete_forever,
                              label: 'Delete',
                            ),

                          ],

                          ),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 15),
                            child: ListTile(

                              leading: CircleAvatar(
                                  radius: getDeviceType()=="ipad"?40:30,
                                  child: Icon(Icons.home,size: 50,)),
                              title: "${snap.data!.docs[index]['name'].toString().trim()}".apply(fontWeight: FontWeight.bold, color: Colors.black, fontSize: getDeviceType()=="ipad"?20:12),
                              subtitle: "${snap.data!.docs[index]['address'].toString().trim()}".apply(fontWeight: FontWeight.bold, color: Colors.black, fontSize: getDeviceType()=="ipad"?20:12),
                            ),
                          ),
                        );
                      },itemCount: snap.data!.docs.length,);
                    }


                  }
                )),

                StreamBuilder(
                  stream: FirebaseFirestore.instance.collection('homes')
                      .where("uid",isEqualTo: FirebaseAuth.instance.currentUser!.uid).snapshots(),
                  builder: (context, snap) {
                    if(snap.connectionState==ConnectionState.waiting){
                      return CommonButton(onPressed: false?(){}:null, loading: false, btnName: "Continue", btnColor: AppColor.primaryColor, elevation: 10, txtColor: Colors.white);
                    }
                    if(snap.hasData&&snap.data!.docs.isEmpty){
                      return CommonButton(onPressed: false?(){}:null, loading: false, btnName: "Continue", btnColor: AppColor.primaryColor, elevation: 10, txtColor: Colors.white);
                    }

                    return Column(
                      children: [
                        snap.hasData&&snap.data!.docs.length==1?"Notice: You can add multiple homes to your account.".apply(fontWeight: FontWeight.normal, color: Colors.grey, fontSize: getDeviceType()=="ipad"?20:14,
                            textAlign: TextAlign.center):
                        SizedBox.shrink(),
                        snap.hasData&&snap.data!.docs.length==1?SizedBox(height: 100,):SizedBox(),
                        snap.hasData&&snap.data!.docs.length>1?"Notice: You have selected multiple homes. Charges will apply per home based on your selected plan.".apply(fontWeight: FontWeight.normal, color: Colors.grey, fontSize: getDeviceType()=="ipad"?20:14,
                        textAlign: TextAlign.center):
                            SizedBox.shrink(),
                        snap.hasData&&snap.data!.docs.length>1?SizedBox(height: 100,):SizedBox(),
                        CommonButton(onPressed: (){
                          Get.to(() => SubscriptionView(count: snap.data!.docs.length, from: 1,));
                        }, loading: false, btnName: "Continue", btnColor: AppColor.primaryColor, elevation: 10, txtColor: Colors.white),
                      ],
                    );
                  }
                )
          
              ],
            ),
          ),
        ),

        floatingActionButton: Padding(
          padding: const EdgeInsets.only(bottom: 60),
          child: FloatingActionButton(onPressed: () {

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
                                        Get.to( const MapPage(),transition: Transition.rightToLeft);
                                       // Get.to( SelectArea(),transition: Transition.rightToLeft);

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

}
