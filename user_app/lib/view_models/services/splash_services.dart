

import 'dart:async';
import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:get/get.dart';

import '../../res/routes/routes_name.dart';
import '../../utils/utils.dart';
import '../../view/add_home/add_home_view.dart';
import '../../view/main/main_view.dart';
import '../controller/user_preference/user_prefrence_view_model.dart';

class SplashServices {

  UserPreference userPreference = UserPreference();
  FirebaseAuth firebaseAuth=FirebaseAuth.instance;

  FirebaseFirestore firebaseFirestore=FirebaseFirestore.instance;
  Future<void> isLogin() async {
    if(firebaseAuth.currentUser!=null){
      firebaseFirestore.collection("user").doc(firebaseAuth.currentUser?.uid).get().then((onValue) async {
        var d=onValue.data()??<String, dynamic>{};
        log("message user app status ${d['status']}");
        if(d['status']==0){
          Timer(const Duration(seconds: 3), () =>Get.off(const AddHomeView(from: 'splash',)));

        }
       else if(d['status']==2){
         Utils.snackBar("Message", "After payment confirmation, your account will be approved.");
         await firebaseAuth.signOut();
         Timer(const Duration(seconds: 3) , () => Get.offNamed(RouteName.introView));

        }
        else{
          Timer(const Duration(seconds: 3),
                  () => Get.off(const MainView()));
        }
      },onError: (e) async {
        Utils.snackBar("Error", "${e}");
        await firebaseAuth.signOut();
        Timer(const Duration(seconds: 3) ,
                () => Get.offNamed(RouteName.introView) );
      }).onError((e,s) async {
        await firebaseAuth.signOut();
        Utils.snackBar("Error", "${e}");
        Timer(const Duration(seconds: 3) ,
                () => Get.offNamed(RouteName.introView) );
      });

    }else{
      await firebaseAuth.signOut();
      Timer(const Duration(seconds: 3) ,
              () => Get.offNamed(RouteName.introView) );
    }
  }
}