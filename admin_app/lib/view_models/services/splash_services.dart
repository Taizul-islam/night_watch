

import 'dart:async';
import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:nightwatchadmin/view/auth/login_view.dart';
import 'package:nightwatchadmin/view/main/main_view.dart';

import '../../utils/utils.dart';
import '../controller/user_preference/user_prefrence_view_model.dart';

class SplashServices {

  UserPreference userPreference = UserPreference();
  FirebaseAuth firebaseAuth=FirebaseAuth.instance;
  FirebaseFirestore firebaseFirestore=FirebaseFirestore.instance;
  void isLogin(){
    if(firebaseAuth.currentUser!=null){
      firebaseFirestore.collection("security").where("uid",isEqualTo: firebaseAuth.currentUser?.uid).get().then((onValue){

        if(onValue.docs.isNotEmpty){
          var d=onValue.docs[0];
          log("message user type ${d['type']}");
          if(d['status']=="Pending"){
            Utils.snackBar("Message", "Your account not approved from admin");
            Timer(const Duration(seconds: 3) ,
                    () => Get.off(LoginView()));
          }
          else if(d['status']=="Cancel"){
            Utils.snackBar("Message", "Your account canceled my the admin.");
            Timer(const Duration(seconds: 3) ,
                    () => Get.off(LoginView()));
          }
          else if(d['status']=="Complete"){
            Timer(const Duration(seconds: 3) ,
                    () => Get.off(MainView(userType: d['type'])));
          }else{
            Utils.snackBar("Message", "Something went wrong try again");
            Timer(const Duration(seconds: 3) ,
                    () => Get.off(LoginView()));
          }

        }else{
          Utils.snackBar("Message", "Your account canceled my the admin.");
          Timer(const Duration(seconds: 3) ,
                  () => Get.off(LoginView()));
        }
      }).onError((e,s){
        Utils.snackBar("Message", "Something went wrong try again");
        Timer(const Duration(seconds: 3) ,
                () => Get.off(LoginView()));
      });

    }else{
      Timer(const Duration(seconds: 3) ,
              () => Get.off(LoginView()));
    }



  }
}