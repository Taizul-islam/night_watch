import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:nightwatch/utils/extensions.dart';
import 'package:nightwatch/utils/utils.dart';
import 'package:nightwatch/view_models/controller/main/main_view_controller.dart';

class DotActionTradingUtil{
  final DocumentSnapshot doc;
  final int from;
  DotActionTradingUtil({required this.doc,required this.from});

  showBottomSheet(){
    showModalBottomSheet(
        backgroundColor:  Color(0xFFf7f7f7),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.only(topLeft: Radius.circular(10),topRight: Radius.circular(10)),
        ),
        context: Get.context!, builder: (context){
      return SizedBox(
        width: ScreenUtil().screenWidth,
        child: Padding(
          padding:  EdgeInsets.symmetric(horizontal: 20,vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              Container(
                margin: EdgeInsets.only(top: 10),
                height: 5,
                width: 100,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    color: Colors.grey
                ),
              ),
              Utils.height(30),

              GetBuilder<MainViewController>(
                builder: (control) {
                  return Visibility(
                      visible: doc['from_id']==FirebaseAuth.instance.currentUser?.uid,
                      child: ListTile(
                        leading: Icon(Icons.edit),
                        onTap: () {
                           Get.back();
                            control.setEditGroupMessage(doc.id,doc['message']);
                        },
                        title: "Edit".apply(fontSize: 14,fontWeight: FontWeight.w600,color: Colors.black),
                        subtitle: "Edit your current message now.".apply(fontSize: 11,fontWeight: FontWeight.normal,color:  Colors.black),

                      ));
                }
              ),

              GetBuilder<MainViewController>(
                builder: (control) {
                  return Visibility(
                      visible: doc['from_id']==FirebaseAuth.instance.currentUser?.uid,
                      child: ListTile(
                          onTap: (){
                            Get.back();
                            control.deleteCommunityMessage(doc.id);

                          },
                          leading: Icon(Icons.delete_forever),
                          title: "Delete Message".apply(fontSize: 14,fontWeight: FontWeight.w600,color:  Colors.black),
                          subtitle: "If you delete this message, it will no longer be available.".apply(fontSize: 11,fontWeight: FontWeight.normal,color:  Colors.black)



                      ));
                }
              ),

              from==1?GetBuilder<MainViewController>(
                builder: (control) {
                  return ListTile(
                    onTap: (){
                      Get.back();
                      control.setMentionId(doc['from_name'], doc['from_id'], doc['from_image']);
                    },
                    leading: Icon(Icons.replay),
                    title: "Reply to Message.".apply(fontSize: 14,fontWeight: FontWeight.w600,color:  Colors.black),



                  );
                }
              ):SizedBox(),


            ],
          ),
        ),
      );
    });
  }

}