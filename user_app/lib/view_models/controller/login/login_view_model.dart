import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:nightwatch/utils/extensions.dart';
import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nightwatch/view/add_home/add_home_view.dart';
import 'package:nightwatch/view/main/main_view.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../res/colors/app_color.dart';

import '../../../utils/utils.dart';
import '../../../utils/validators.dart';
import '../../../view/widget/common_button.dart';

class LoginViewModel extends GetxController {
  FirebaseFirestore firebaseFirestore=FirebaseFirestore.instance;
  final signInFormKey = GlobalKey<FormState>();
  final signUpFormKey = GlobalKey<FormState>();
  final emailLoginController = TextEditingController();
  final nameController = TextEditingController();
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
  final picker= ImagePicker();
  var profileImage=File("");
  var bottomText="Don’t have an account?".obs;
  var bottomBtnText=" Sign Up".obs;

  var checked=false.obs;

  setSelectedCheckBox(value){
    checked.value=value;
  }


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

  registerApi(BuildContext context) async{
    await FirebaseAuth.instance.signOut();


    if(checked.isFalse){
      Utils.snackBar('Message', "Please confirm that you agree to the Terms and Conditions and Privacy Policy.");
      return;
    }
    if(nameController.text.isEmpty&&emailSignUpController.text.isEmpty&&passwordSignUpController.text.isEmpty){
      Utils.snackBar('Message', "Please enter your email and password.");
      return;
    }
    loadingSignUp(true);
    enableSignUp(false);
    update();
    String token=await FirebaseMessaging.instance.getToken()??"";
    FirebaseAuth.instance.createUserWithEmailAndPassword(email: emailSignUpController.text, password: passwordSignUpController.text).then((onValue)async{
      String path="";
      if(profileImage.path.isNotEmpty){
        path=await upload_image_to_firebase(profileImage);
      }
      Map<String,dynamic> data = {
        'email' : emailSignUpController.text,
        'token' : token,
        'name' : nameController.text,
        "uid":onValue.user?.uid,
        "image":path,
        "status":0,
        "ad_chat":0,
        "is_freeze":0,
        "time":Timestamp.now().millisecondsSinceEpoch,
      };

      firebaseFirestore.collection("user").doc(onValue.user?.uid).set(data).then((onValue)async{
        await FirebaseAuth.instance.currentUser?.sendEmailVerification();
        log("message email send");
        Utils.snackBar("Message", "Verification email sent. Please verify your account to continue.");

        loadingSignUp(false);
        enableSignUp(true);
        update();
        await FirebaseAuth.instance.signOut();
        Navigator.of(context).pop();

      },onError: (e){
        loadingSignUp(false);
        enableSignUp(true);
        update();
        Utils.snackBar("Error", e.toString());
      }).onError((e,s){
        loadingSignUp(false);
        enableSignUp(true);
        update();
        Utils.snackBar("Error", e.toString());
      });




    },onError: (e){
      loadingSignUp(false);
      enableSignUp(true);
      update();
      Utils.snackBar("Error", e.toString());
    }).onError((a,b){
      loadingSignUp(false);
      enableSignUp(true);
      update();
      Utils.snackBar("Error", a.toString());
    });



  }

  upload_image_to_firebase(File file) async{
    try{
      var storage=FirebaseStorage.instance.ref().child(DateTime.now().millisecondsSinceEpoch.toString());

      await storage.putFile(file);

      String path=await storage.getDownloadURL();

      return path;
    }
    catch(r)
    {
      return r;
    }
  }

  void loginApi(BuildContext context)async{
    await FirebaseAuth.instance.signOut();
    if(emailLoginController.text.isEmpty&&passwordLoginController.text.isEmpty){
      Utils.snackBar('Message', "Please enter your email and password.");
      return;
    }
    loadingLogin.value = true;
    enableLogin(false);
    update();

    FirebaseAuth.instance.signInWithEmailAndPassword(email: emailLoginController.text, password: passwordLoginController.text).then((onValue) async{
      if(onValue.user?.emailVerified==true){
        log("message hit varified ${onValue.user?.uid}");
        firebaseFirestore.collection("user").doc(onValue.user?.uid).get().then((onValue) async {
          loadingLogin(false);
          enableLogin(true);
          update();

          var d=onValue.data()??<String, dynamic>{};
          log("message status ${d['status']}");
          if(d['status']==0){
            Get.offAll(const AddHomeView(from: 'login',));
          }
          else if(d['status']==2){
            Utils.snackBar("Message", "After payment confirmation, your account will be approved.");
            await FirebaseAuth.instance.signOut();
            Navigator.of(context).pop();
          }
          else{
            Get.offAll(const MainView());
          }

        },onError: (e){
          Utils.snackBar("Error", "${e}");
          loadingLogin(false);
          enableLogin(true);
          update();
        }).onError((e,s){
          Utils.snackBar("Error", "${e}");
          loadingLogin(false);
          enableLogin(true);
          update();
        });
      }else{
        await FirebaseAuth.instance.currentUser?.sendEmailVerification();
        log("message email send");
        Utils.snackBar("Message", "Verification email sent. Please verify your account to continue.");
        await FirebaseAuth.instance.signOut();
        Navigator.of(context).pop();
        loadingLogin(false);
        enableLogin(true);
        update();
      }
    },onError: (e){
      Utils.snackBar("Error", "${e}");
      loadingLogin(false);
      enableLogin(true);
      update();
    }).onError((e,a){
      Utils.snackBar("Error", "${e}");
      loadingLogin(false);
      enableLogin(true);
      update();
    });

  }

  var loadingGoogle=false.obs;
  var enabledGoogle=true.obs;
  //
  // Future<void> signInWithGoogle(BuildContext context) async {
  //   await FirebaseAuth.instance.signOut();
  //
  //   final GoogleSignIn googleSignIn = GoogleSignIn(
  //     clientId:
  //     Platform.isAndroid?
  //     '631368213289-srat96n05e4dejnkoq72n3uj4iv2jhed.apps.googleusercontent.com':
  //     '631368213289-dlqia660g5vkqn6bn1l54o8mes0dog5i.apps.googleusercontent.com',
  //     scopes: <String>[
  //       'email',
  //     ],
  //   );
  //   final GoogleSignInAccount? googleSignInAccount = await (googleSignIn.signIn());
  //   final GoogleSignInAuthentication? googleSignInAuthentication = await googleSignInAccount?.authentication;
  //   final AuthCredential credential = GoogleAuthProvider.credential(
  //     accessToken: googleSignInAuthentication?.accessToken,
  //     idToken: googleSignInAuthentication?.idToken,
  //   );
  //
  //   final UserCredential authResult = await FirebaseAuth.instance.signInWithCredential(credential);
  //   final User? user = authResult.user;
  //   loadingGoogle(true);
  //   enabledGoogle(false);
  //   update();
  //   String token=await FirebaseMessaging.instance.getToken()??"";
  //   Map<String,dynamic> data = {
  //     'email' : user?.email??"",
  //     'token' : token,
  //     'name' : user?.displayName,
  //     "uid":user?.uid,
  //     "image":user?.photoURL,
  //     "status":0,
  //     "is_freeze":0,
  //     "time":Timestamp.now().millisecondsSinceEpoch,
  //   };
  //
  //   firebaseFirestore.collection("user").doc(user?.uid).get().then((onValue){
  //     if(onValue.exists){
  //       firebaseFirestore.collection("user").doc(user?.uid).get().then((onValue) async {
  //         loadingLogin(false);
  //         enableLogin(true);
  //         update();
  //         var d=onValue.data()??<String, dynamic>{};
  //         if(d['status']==0){
  //           Get.offAll(const AddHomeView(from: 'login',));
  //         }
  //         else if(d['status']==2){
  //           Utils.snackBar("Message", "After payment confirmation, your account will be approved.");
  //          await FirebaseAuth.instance.signOut();
  //           Navigator.of(context).pop();
  //         }
  //         else{
  //           Get.offAll(const MainView());
  //         }
  //       },onError: (e){
  //         Utils.snackBar("Error", "${e}");
  //         loadingLogin(false);
  //         enableLogin(true);
  //         update();
  //       }).onError((e,s){
  //         Utils.snackBar("Error", "${e}");
  //         loadingLogin(false);
  //         enableLogin(true);
  //         update();
  //       });
  //     }else{
  //       firebaseFirestore.collection("user").doc(user?.uid).set(data).then((onValue){
  //         loadingGoogle(false);
  //         enabledGoogle(true);
  //         update();
  //         Utils.snackBar("Message", "Login successful");
  //         Get.offAll(const AddHomeView(from: 'login',));
  //       },onError: (e){
  //         loadingGoogle(false);
  //         enabledGoogle(true);
  //         update();
  //         Utils.snackBar("Error", e.toString());
  //       }).onError((e,s){
  //         loadingGoogle(false);
  //         enabledGoogle(true);
  //         update();
  //         Utils.snackBar("Error", e.toString());
  //       });
  //     }
  //   });
  //
  //
  // }
  //
  // Future<void> signInWithApple(BuildContext context) async {
  //   await FirebaseAuth.instance.signOut();
  //   final result = await TheAppleSignIn.performRequests([AppleIdRequest(requestedScopes: [Scope.email,Scope.fullName])]);
  //   final appleIdCredential = result.credential!;
  //   final oAuthProvider = OAuthProvider('apple.com');
  //   final credential = oAuthProvider.credential(
  //     idToken: String.fromCharCodes(appleIdCredential.identityToken!),
  //     accessToken:
  //     String.fromCharCodes(appleIdCredential.authorizationCode!),
  //   );
  //
  //
  //   final UserCredential authResult = await FirebaseAuth.instance.signInWithCredential(credential);
  //   final User? user = authResult.user;
  //   loadingGoogle(true);
  //   enabledGoogle(false);
  //   update();
  //   String token=await FirebaseMessaging.instance.getToken()??"";
  //   Map<String,dynamic> data = {
  //     'email' : user?.email??"",
  //     'token' : token,
  //     'name' : user?.displayName,
  //     "uid":user?.uid,
  //     "image":user?.photoURL,
  //     "status":0,
  //     "is_freeze":0,
  //     "time":Timestamp.now().millisecondsSinceEpoch,
  //   };
  //
  //   firebaseFirestore.collection("user").doc(user?.uid).get().then((onValue){
  //     if(onValue.exists){
  //       firebaseFirestore.collection("user").doc(user?.uid).get().then((onValue) async {
  //         loadingLogin(false);
  //         enableLogin(true);
  //         update();
  //         var d=onValue.data()??<String, dynamic>{};
  //         if(d['status']==0){
  //           Get.offAll(const AddHomeView(from: 'login',));
  //         }
  //         else if(d['status']==2){
  //           Utils.snackBar("Message", "After payment confirmation, your account will be approved.");
  //          await FirebaseAuth.instance.signOut();
  //           Navigator.of(context).pop();
  //         }
  //         else{
  //           Get.offAll(const MainView());
  //         }
  //       },onError: (e){
  //         Utils.snackBar("Error", "${e}");
  //         loadingLogin(false);
  //         enableLogin(true);
  //         update();
  //       }).onError((e,s){
  //         Utils.snackBar("Error", "${e}");
  //         loadingLogin(false);
  //         enableLogin(true);
  //         update();
  //       });
  //     }else{
  //       firebaseFirestore.collection("user").doc(user?.uid).set(data).then((onValue){
  //         loadingGoogle(false);
  //         enabledGoogle(true);
  //         update();
  //         Utils.snackBar("Message", "Login successful");
  //         Get.offAll(const AddHomeView(from: 'login',));
  //       },onError: (e){
  //         loadingGoogle(false);
  //         enabledGoogle(true);
  //         update();
  //         Utils.snackBar("Error", e.toString());
  //       }).onError((e,s){
  //         loadingGoogle(false);
  //         enabledGoogle(true);
  //         update();
  //         Utils.snackBar("Error", e.toString());
  //       });
  //     }
  //   });
  //
  //
  // }
  var loadingFacebook=false.obs;
  var enabledFacebook=true.obs;


  checkPermission(int from) async {
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    if(Platform.isAndroid){
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      if (androidInfo.version.sdkInt >= 33) {
        ph.PermissionStatus statusPhotos = await Permission.photos.status;
        if (statusPhotos.isDenied) {
          Get.dialog(showCommonDialog("Photos permission required!",
              "The Night Watch Responders app requires photo access to set your profile picture."),
              barrierDismissible: false
          ).then((onValue) async {
            log("message then value ${onValue}");
            if(onValue==true){
              if (await Utils.checkPermissionForAndroid13andUpper()) {
                getProfileImage(from);
              } else {
                Utils.toastMessage("Sorry! Permission Denied by System! Please go to settings and manually allow photos permission");
              }
            }
          });
        }
        else if(statusPhotos.isGranted){
          getProfileImage(from);
        }
        else{
          Utils.toastMessage("Sorry! Permission Denied by System! Please go to settings and manually allow photos permission");
        }
      } else {
        ph.PermissionStatus statusPhotos = await ph.Permission.storage.status;
        if (statusPhotos.isDenied) {
          Get.dialog(showCommonDialog(
              "Storage permission required!",
              "The Night Watch Responders app requires storage access to set your profile picture.")).then((onValue) async {
            if(onValue==true){
              if (await Utils.checkPermissionBellow13()) {
                getProfileImage(from);
              } else {
                Utils.toastMessage("Sorry! Permission Denied by System! Please go to settings and manually allow photos permission");
              }
            }
          });
        }
        if(statusPhotos.isGranted){
          getProfileImage(from);
        }
        else{
          Utils.toastMessage("Sorry! Permission Denied by System! Please go to settings and manually allow photos permission");
        }
      }
    }
    else if(Platform.isIOS){
      ph.PermissionStatus statusPhotos = await Permission.photos.status;
      if (statusPhotos.isDenied) {
        Get.dialog(showCommonDialog("Photos permission required!",
            "The Night Watch Responders app requires photo access to set your profile picture.")).then((onValue) async {
          if(onValue==true){
            if (await Utils.checkPermissionForAndroid13andUpper()) {
              getProfileImage(from);
            } else {
              Utils.toastMessage("Sorry! Permission Denied by System! Please go to settings and manually allow photos permission");
            }
          }
        });
      }
      else if(statusPhotos.isGranted){
        getProfileImage(from);
      }
      else{
        Utils.toastMessage("Sorry! Permission Denied by System! Please go to settings and manually allow photos permission");
      }
    }




  }
  showCommonDialog(String title,String message){
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(15.0),
       
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20)
        ),
        margin: EdgeInsets.symmetric(horizontal: getDeviceType()=="ipad"?ScreenUtil().screenWidth*0.3:0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment:
          CrossAxisAlignment.center,

          children: [
            title.apply(
                fontWeight: FontWeight.w500,
                color:
                AppColor.primaryColor,
                fontSize: 14),
            Utils.height(15),
            message
                .apply(
                fontWeight: FontWeight.w400,
                color: AppColor.blackColor,
                fontSize: 12,textAlign: TextAlign.center),
            Utils.height(20),
            Row(
              children: [
                Expanded(
                  child: CommonButton(
                    onPressed: () {
                      Get.back(result: false);
                    }, loading: false, btnName: 'Cancel', btnColor: AppColor.primaryColor, elevation: 10, txtColor: AppColor.whiteColor,
                  ),
                ),
                Utils.width(20),
                Expanded(
                    child: CommonButton(
                      onPressed: () {
                        Get.back(result: true);
                      }, loading: false, btnName: 'Okay', btnColor: AppColor.primaryColor, elevation: 10, txtColor: AppColor.whiteColor,
                    )
                ),
              ],
            )
          ],
        ),
      ),
    );


  }
  getProfileImage(int from) async{
    try {
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        cropProfileImage(pickedFile.path,from);

      } else {
        Utils.toastMessage("No image selected.");
      }
    }on PlatformException catch(e){
      log("$e");
    }
  }
  cropProfileImage(filePath,int from) async {
    CroppedFile? croppedImage = await ImageCropper().cropImage(
      sourcePath: filePath,
    );
    if (croppedImage != null) {
      if(from==1){
        profileImage=File(croppedImage.path);
      }

      update();
    }
  }


}