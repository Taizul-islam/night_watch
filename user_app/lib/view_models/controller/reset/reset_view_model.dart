import 'dart:developer';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../res/routes/routes_name.dart';
import '../../../utils/utils.dart';
import '../../../utils/validators.dart';
import '../user_preference/user_prefrence_view_model.dart';

class ResetViewModel extends GetxController {

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final passwordConfirmController = TextEditingController();

  FirebaseAuth firebaseAuth=FirebaseAuth.instance;
  var showPassword=true.obs;
  var showConfirmPassword=true.obs;

  var isEmailError=false.obs;

  var isEmailTyping=false.obs;


  RxBool loadingSendEmail = false.obs;
  RxBool enableSendEmail = true.obs;
  RxBool loadingReset = false.obs;
  RxBool enableReset = true.obs;



  changePasswordVisibility(){
    showPassword.value=!showPassword.value;
  }

  changeConfirmPasswordVisibility(){
    showConfirmPassword.value=!showConfirmPassword.value;
  }


  checkErrorEmail(String val){
    isEmailTyping.value=true;
    if(Validator.validateEmail(val)==null){
      isEmailError.value=false;
    }else{
      isEmailError.value=true;
    }
  }



 Future sendEmailApi()async{
    if(emailController.text.isEmpty){
      Utils.snackBar('Message', "Please enter your email address.");
      return;
    }
    try{

      await firebaseAuth.sendPasswordResetEmail(email: emailController.text);

    }catch(e){
      rethrow;
    }



  }



  resetApi()async{
    if(passwordController.text.isEmpty){
      Utils.snackBar("Message", "Please enter password.");
      return;
    }
    if(passwordConfirmController.text.isEmpty){
      Utils.snackBar("Message", "Please enter confirm password.");
      return;
    }
    if(passwordController.text!=passwordConfirmController.text){
      Utils.snackBar("Message", "Please check confirm password.");
      return;
    }

    loadingReset.value = true ;
    enableReset(false);
    // Map data = {
    //   'password' : passwordController.text,
    //   'token' : UniService.code,
    //   'email' : e,
    // };
    // _api.resetPasswordApi(data).then((value){
    //   loadingReset.value = false ;
    //   enableReset(true);
    //   Get.toNamed(RouteName.successPasswordView);
    // Utils.snackBar('Message', "Password Reset Success!");
    // }).onError((error, stackTrace){
    //   loadingReset.value = false ;
    //   enableReset(true);
    //   Utils.snackBar('Error', "Something wrong");
    // });
  }
}