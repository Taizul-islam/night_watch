
import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:nightwatchadmin/view/auth/login_view.dart';
import 'package:nightwatchadmin/view/main/main_view.dart';

import 'package:get/get.dart';






import '../../../utils/access_token_firebase.dart';
import '../../../utils/utils.dart';
import '../../../utils/validators.dart';


class LoginViewModel extends GetxController {

  FirebaseAuth firebaseAuth=FirebaseAuth.instance;
  FirebaseFirestore firebaseFirestore=FirebaseFirestore.instance;
  final signInFormKey = GlobalKey<FormState>();
  final signUpFormKey = GlobalKey<FormState>();
  final emailLoginController = TextEditingController();
  final nameController = TextEditingController();
  final addressController = TextEditingController();

  final phoneController = TextEditingController();
  final emailSignUpController = TextEditingController();
  final passwordSignUpController = TextEditingController();
  final passwordLoginController = TextEditingController();

  final emailFocusNode = FocusNode().obs;
  final passwordFocusNode = FocusNode().obs;

  var showLoginOrHidePassword=true.obs;
  var showSignUpOrHidePassword=true.obs;
  var rememberMe=true.obs;
  var isLoginEmailError=false.obs;
  var isNameError=false.obs;
  var isSignUpEmailError=false.obs;
  var isLoginEmailTyping=false.obs;
  var isNameTyping=false.obs;
  var isSignUpEmailTyping=false.obs;

  var phoneNumber="".obs;
  var isPhoneTyping=false.obs;
  var isPhoneError=false.obs;

  RxBool loadingSignUp = false.obs;
  RxBool enableSignUp = true.obs;
  RxBool loadingLogin = false.obs;
  RxBool enableLogin = true.obs;
  String adminEmail="nightwatchapp123@gmail.com",adminPassword='NightWatch\$\$223';
  var bottomText="Don’t have an account?".obs;
  var bottomBtnText=" Sign Up".obs;


  var lat=0.0;
  var lng=0.0;

  var forWhat=2.obs;

  changePasswordVisibility(){
    showLoginOrHidePassword.value=!showLoginOrHidePassword.value;
  }

  changeSignUpPasswordVisibility(){
    showSignUpOrHidePassword.value=!showSignUpOrHidePassword.value;
  }

  changeRememberMe(){
    rememberMe.value=!rememberMe.value;
  }
  changeBottomText(TabController controller){
    bottomText.value=controller.index==0?"Don’t have an account?":"Already have an account?";
    bottomBtnText.value=controller.index==0?"Sign Up":"Sign In";
  }

  checkLoginErrorEmail(String val){
    isLoginEmailTyping.value=true;
    if(Validator.validateEmail(val)==null){
      isLoginEmailError.value=false;
    }else{
      isLoginEmailError.value=true;
    }
  }

  checkSignUpErrorEmail(String val){
    isSignUpEmailTyping.value=true;
    if(Validator.validateEmail(val)==null){
      isSignUpEmailError.value=false;
    }else{
      isSignUpEmailError.value=true;
    }
  }

  checkNameError(String val){
    isNameTyping.value=true;
    if(Validator.validateFullName(val)==null){
      isNameError.value=false;
    }else{
      isNameError.value=true;
    }
  }

  checkPhoneError(String val){
    isPhoneTyping.value=true;
    if(Validator.validatePhone(val)==null){
      isPhoneError.value=false;
    }else{
      isPhoneError.value=true;
    }
  }

  registerApi(BuildContext context)async{

    if(nameController.text.isEmpty||emailSignUpController.text.isEmpty||passwordSignUpController.text.isEmpty||phoneController.text.isEmpty){
      Utils.snackBar('Message', "Please fill in all fields.");
      return;
    }

    loadingSignUp(true);
    enableSignUp(false);
    update();



    firebaseAuth.createUserWithEmailAndPassword(email: emailSignUpController.text, password: passwordSignUpController.text).then((onValue) async{

      var token=await FirebaseMessaging.instance.getToken()??"";
      Map<String,dynamic> data = {
        'name' : nameController.text,
        'email' : emailSignUpController.text,
        'image' : "",
        'type' : forWhat.value,
        'uid' : onValue.user?.uid,
        'status' : "Pending",
        'mobile' : phoneController.text,
        'token' : token,
        'lat' : lat,
        'lng' : lng,
        'timestamp' : Timestamp.now().millisecondsSinceEpoch,
      };
      firebaseFirestore.collection("security").doc(onValue.user?.uid).set(data).then((onValue)async{
        await firebaseAuth.currentUser?.sendEmailVerification();
        Utils.snackBar("Message", "Verification Email Sent Successfully \n Please Verify Your Account.");

        loadingSignUp(false);
        enableSignUp(true);
        update();
        firebaseAuth.signOut();
        Get.off(LoginView(),transition: Transition.fade);


      },onError: (e){
        Utils.snackBar("Error", "${e}");
        loadingSignUp(false);
        enableSignUp(true);
        update();
      }).onError((e,s){
        Utils.snackBar("Error", "${e}");
        loadingSignUp(false);
        enableSignUp(true);
        update();
      });


    },onError: (e){
      Utils.snackBar("Error", "${e}");
      loadingSignUp(false);
      enableSignUp(true);
      update();
    }).onError((e,s){
      Utils.snackBar("Error", "${e}");
      loadingSignUp(false);
      enableSignUp(true);
      update();
    });




  }


  void loginApi() async{
    if(emailLoginController.text.isEmpty||passwordLoginController.text.isEmpty){
      Utils.snackBar('Message', "Please fill in all fields.");
      return;
    }
    loadingLogin(true);
    enableLogin(false);
    update();
    firebaseFirestore.collection("security").where("email",isEqualTo: emailLoginController.text).get().then((onValue){
      if(onValue.docs.isNotEmpty){
        var d=onValue.docs[0];

        if(d['status']=="Pending"){
          Utils.snackBar("Message", "Your account has not been approved by the admin.");

          loadingLogin(false);
          enableLogin(true);
          update();
        }
        else if(d['status']=="Cancel"){
          Utils.snackBar("Message", "Your account has not been approved by the admin.");

          loadingLogin(false);
          enableLogin(true);
          update();
        }
        else if(d['status']=="Complete"){
          firebaseAuth.signInWithEmailAndPassword(email: emailLoginController.text, password: passwordLoginController.text).then((onValue) async {
            if(firebaseAuth.currentUser!.emailVerified){
              loadingLogin(false);
              enableLogin(true);
              update();
              firebaseFirestore.collection("notification").where("type",isEqualTo: "admin_login").get().then((onValue){
                if(onValue.docs.isNotEmpty){
                  firebaseFirestore.collection("notification").doc(onValue.docs[0].id).delete();
                }
              });
              Get.offAll(MainView(userType: d['type'],));
            }else{
              await firebaseAuth.currentUser!.sendEmailVerification();
              Utils.snackBar("Message", "An email verification link has been sent. Please verify your email.");
              firebaseAuth.signOut();
              loadingLogin(false);
              enableLogin(true);
              update();
            }
          },onError: (e){
            Utils.snackBar("Error", "$e");
            loadingLogin(false);
            enableLogin(true);
            update();
          }).onError((e,s){
            Utils.snackBar("Error", "$e");
            loadingLogin(false);
            enableLogin(true);
            update();
          });
        }else{
          Utils.snackBar("Message", "Something went wrong try again");
          loadingLogin(false);
          enableLogin(true);
          update();
        }

      }else{
        Utils.snackBar("Message", "Account not found");
        loadingLogin(false);
        enableLogin(true);
        update();
      }
    }).onError((e,s){
      Utils.snackBar("Message", "Something went wrong try again");
      loadingLogin(false);
      enableLogin(true);
      update();
    });

  }





  void setForWhat(int value) {

    forWhat.value=value;
    update();
  }

}