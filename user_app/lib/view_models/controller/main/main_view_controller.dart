import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:detectable_text_field/widgets/detectable_text_editing_controller.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;

import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:linkify/linkify.dart';
import 'package:location/location.dart' as l;
import 'package:nightwatch/models/faq.dart';
import 'package:nightwatch/utils/extensions.dart';
import 'package:nightwatch/view/intro/intro_view.dart';
import 'package:nightwatch/view/subscription/subscription_renew.dart';
import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:permission_handler/permission_handler.dart';


import '../../../data/response/status.dart';

import '../../../res/colors/app_color.dart';

import '../../../utils/access_token_firebase.dart';
import '../../../utils/utils.dart';
import '../../../utils/validators.dart';
import '../../../view/add_home/my_home_view.dart';
import '../../../view/widget/common_button.dart';
import '../user_preference/user_prefrence_view_model.dart';

class SubListClass{
  String? name;
  String? type;
  String? status;
  String? startDate;
  String? expireDate;
  double? remainingDayValue;
  String? remainingDay;

  SubListClass({this.name,this.type, this.status, this.startDate, this.expireDate,
    this.remainingDayValue, this.remainingDay});
}

class MainViewController extends GetxController with GetTickerProviderStateMixin{
  var currentPage = "page1".obs;
  var selectedIndex = 0.obs;
  var file=File("").obs;
  var subscriptionList=<SubListClass>[].obs;
  var locationEnabled=false.obs;
  var locationLoading=false.obs;
  var loadingUserInfo=false.obs;
  var storagePermission = false.obs;
  var photosPermission = false.obs;
  final picker= ImagePicker();
  final location =  l.Location();
  FirebaseAuth firebaseAuth=FirebaseAuth.instance;
  FirebaseFirestore firebaseFirestore=FirebaseFirestore.instance;
  List<String> pageKeys = ["page1", "page2", "page3", "page4",'page5'];
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final numberController = TextEditingController();
  var cameraPosition=  const CameraPosition(target: LatLng(0.0,0.0),zoom: 14).obs;
  var lat=0.0.obs;
  var lng=0.0.obs;
  var remainingDays=0.obs;
  var type="".obs;

  var image="".obs;
  var name="".obs;
  var email="".obs;
  var mobile="".obs;

  late TabController tabController;
  var listVisitedPage=<int>[0];

  final Map<String, GlobalKey<NavigatorState>> navigatorKeys = {
    "page1": GlobalKey<NavigatorState>(),
    "page2": GlobalKey<NavigatorState>(),
    "page3": GlobalKey<NavigatorState>(),
    "page4": GlobalKey<NavigatorState>(),
    "page5": GlobalKey<NavigatorState>(),
  };

  void selectTab(String tabItem, int index,int from,int tabIndex) {
    if (tabItem == currentPage.value) {
      navigatorKeys[tabItem]!.currentState!.popUntil((route) => route.isFirst);
    } else {
      currentPage.value = pageKeys[index];
      selectedIndex.value = index;
      listVisitedPage.add(index);
    }


    if(from==2){
      tabController.animateTo(tabIndex);
    }
    update();
  }
  @override
  void onInit(){
    super.onInit();
    tabController=TabController(length: 3, vsync: this);
    checkRemainingTime();
    checkFreeze();
    getProfileData();
    updateToken();
  }
  void handleBackPress() {
    if(listVisitedPage.length>1){
      listVisitedPage.clear();
      listVisitedPage.add(0);
      selectTab("page1", 0, 1, 0);
    }else{
      showDialog(
          context: Get.context!,
          builder: (_) {
            return Dialog(
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.white,
              child: Padding(
                padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    "Are you sure you want to exit the app?".apply(
                        fontWeight: FontWeight.w300,
                        color: Colors.black,
                        fontSize: 13),
                    Utils.height(20),
                    Align(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                              onPressed: () {
                                SystemNavigator.pop();
                              },
                              child: "Yes".apply(
                                  fontWeight: FontWeight.w600,
                                  color:  Colors.black,
                                  fontSize: 13)),
                          Utils.width(20),
                          TextButton(
                              onPressed: () {
                                Get.back();
                              },
                              child: "No".apply(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                  fontSize: 13))
                        ],
                      ),
                    )
                  ],
                ),
              ),
            );
          });
    }

  }
  var style=MapType.hybrid.obs;

  setGoogleMapStyle(MapType mapTYpe){
    style.value=mapTYpe;
    update();
  }

  checkRemainingTime(){
    subscriptionList.clear();
    log("message hit check");
    firebaseFirestore.collection('subscription').where("uid",isEqualTo: firebaseAuth.currentUser?.uid).get().then((onValue){
      subscriptionList.clear();
      var hj=[];
      for (var action in onValue.docs) {
        var d=action.data()??<String, dynamic>{};
        log("message $d");
        SubListClass subListClass=SubListClass();
        type.value=d['type'];
        var time=d['start_time'];
        subListClass.name=d['homes'];
        subListClass.type=d['type'];
        var l=d['home_ids'] as List;
        if(type.value=="1 month"){
          DateTime expireDate = Timestamp.fromMillisecondsSinceEpoch(time).toDate().add(const Duration(days: 31));
          DateTime startDate = Timestamp.fromMillisecondsSinceEpoch(time).toDate();
          DateTime today=Timestamp.now().toDate();
          var remainingDay=expireDate.difference(today).inDays;
          subListClass.startDate="${startDate.day}/${startDate.month}/${startDate.year}";
          subListClass.expireDate="${expireDate.day}/${expireDate.month}/${expireDate.year}";
          if(remainingDay.isNegative){
            subListClass.remainingDay=0.toString();
            subListClass.status="Expired";
            subListClass.remainingDayValue=0.0;
            hj.add(false);
            for (var action in l) {
              FirebaseFirestore.instance.collection('homes').doc(action).update(
                  {
                    "status":"Pending",
                  });
            }
            firebaseFirestore.collection('subscription').doc(action.id).update(
                {
                  "status":"Pending",
                });
          }else{
            log("message have");
            subListClass.remainingDay=remainingDay.toString();
            subListClass.status="Active";
            hj.add(true);
            subListClass.remainingDayValue=(remainingDay/30).toPrecision(2);
          }
        }
        else if(type.value=="12 month") {
          DateTime expireDate = Timestamp.fromMillisecondsSinceEpoch(time)
              .toDate()
              .add(const Duration(days: 366));
          DateTime startDate = Timestamp.fromMillisecondsSinceEpoch(time)
              .toDate();
          DateTime today = Timestamp.now().toDate();
          var remainingDay = expireDate
              .difference(today)
              .inDays;
          log("message remain day ${remainingDay}");
          subListClass.startDate =
          "${startDate.day}/${startDate.month}/${startDate.year}";
          subListClass.expireDate =
          "${expireDate.day}/${expireDate.month}/${expireDate.year}";
          if (remainingDay.isNegative) {
            subListClass.remainingDay = 0.toString();
            subListClass.status = "Expired";
            subListClass.remainingDayValue = 0.0;
            hj.add(false);
            for (var action in l) {
              FirebaseFirestore.instance.collection('homes').doc(action).update(
                  {
                    "status": "Pending",
                  });
            }
            firebaseFirestore.collection('subscription').doc(action.id).update(
                {
                  "status": "Pending",
                });
          } else {
            log("message have");
            subListClass.remainingDay = remainingDay.toString();
            subListClass.status = "Active";
            hj.add(true);
            subListClass.remainingDayValue = (remainingDay / 365).toPrecision(2);
          }

        }
        subscriptionList.add(subListClass);
        log("message subclasss ${subListClass.remainingDay} ${subListClass
            .remainingDayValue}");
      }
      bool anyTrue=hj.any((value)=>value==true);
      if(anyTrue){

      }else{
        showAppLockDialog();
      }


    },onError: (e){
      log("message errrt $e");
    }).onError((e,s){
      log("message errrt $e");
    });
  }

  showAppLockDialog(){
    showDialog(
        barrierDismissible: false,
        context: Get.context!, builder: (context){
      return Dialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10)
        ),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              "Alert!".apply(
                  fontWeight: FontWeight.bold,
                  spacing: -1.5,
                  color: AppColor.primaryColor,
                  fontSize: 18),
              Utils.height(15),
              "You have no remaining days on your current plan. Please renew to maintain access.".apply(
                  fontWeight: FontWeight.w400,
                  color: AppColor.primaryColor,
                  textAlign: TextAlign.center,
                  spacing: -1.2,
                  fontSize: 14),

              Utils.height(20),
              Row(
                children: [
                  Expanded(
                      child: FilledButton(onPressed: () {
                        Get.back();
                        Get.to( MyHomeView(from: 2,))!.then((onValue){
                        });
                        }, child: "Renew plan now".apply(fontWeight: FontWeight.w500, color: Colors.black, fontSize: 18),

                        style: FilledButton.styleFrom(
                            backgroundColor: Colors.grey
                        ),

                      )
                  ),
                ],
              )




            ],
          ),
        ),
      );
    });
  }

  showAppLockFreezeDialog(int from){
    showDialog(
        barrierDismissible: false,
        context: Get.context!, builder: (context){
      return Dialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10)
        ),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              "Alert!".apply(
                  fontWeight: FontWeight.bold,
                  spacing: -1.5,
                  color: AppColor.primaryColor,
                  fontSize: 18),
              Utils.height(15),
              "*Please note that your account has been ${from==1?"deleted":"frozen"}. Please contact support.".apply(
                  fontWeight: FontWeight.w400,
                  color: AppColor.primaryColor,
                  textAlign: TextAlign.center,
                  spacing: -1.2,
                  fontSize: 14),

              Utils.height(20),
              Row(
                children: [
                  Expanded(
                      child: FilledButton(onPressed: () {
                        FirebaseAuth.instance.signOut();
                        Get.offAll(()=>const IntroView());
                      }, child: "Logout".apply(fontWeight: FontWeight.w500, color: Colors.black, fontSize: 18),

                        style: FilledButton.styleFrom(
                            backgroundColor: Colors.grey
                        ),

                      )
                  ),

                ],
              )




            ],
          ),
        ),
      );
    });
  }


  GoogleMapController? googleMapController;
  Completer<GoogleMapController> mapController = Completer();
  checkPermission() async {
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    if(Platform.isAndroid){
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      if (androidInfo.version.sdkInt >= 33) {
        ph.PermissionStatus statusPhotos = await Permission.photos.status;
        if (statusPhotos.isDenied) {
          Get.dialog(showCommonDialog("Photos permission required!",
              "User need photos permission to set your profile photo."),
            barrierDismissible: false
          ).then((onValue) async {
                log("message then value ${onValue}");
            if(onValue==true){
              if (await Utils.checkPermissionForAndroid13andUpper()) {
                getProfileImage();
              } else {
                Utils.toastMessage("Sorry! Permission Denied by System! Please go to settings and manually allow photos permission");
              }
            }
          });
        }
        else if(statusPhotos.isGranted){
          getProfileImage();
        }
        else{
          Utils.toastMessage("Sorry! Permission Denied by System! Please go to settings and manually allow photos permission");
        }
      } else {
        ph.PermissionStatus statusPhotos = await ph.Permission.storage.status;
        if (statusPhotos.isDenied) {
          Get.dialog(showCommonDialog(
              "Storage permission required!",
              "User needs storage permission to set your profile photo.")).then((onValue) async {
            if(onValue==true){
              if (await Utils.checkPermissionBellow13()) {
                getProfileImage();
              } else {
                Utils.toastMessage("Sorry! Permission Denied by System! Please go to settings and manually allow photos permission");
              }
            }
          });
        }
        if(statusPhotos.isGranted){
          getProfileImage();
        }
        else{
          Utils.toastMessage("Sorry! Permission Denied by System! Please go to settings and manually allow photos permission");
        }
      }
    }
    if(Platform.isIOS){
      ph.PermissionStatus statusPhotos = await Permission.photos.status;
      if (statusPhotos.isDenied) {
        Get.dialog(showCommonDialog("Photos permission required!",
            "User need photos permission to set your profile photo.")).then((onValue) async {
          if(onValue==true){
            if (await Utils.checkPermissionForAndroid13andUpper()) {
              getProfileImage();
            } else {
              Utils.toastMessage("Sorry! Permission Denied by System! Please go to settings and manually allow photos permission");
            }
          }
        });
      }
      if(statusPhotos.isGranted){
        getProfileImage();
      }
      else{
        Utils.toastMessage("Sorry! Permission Denied by System! Please go to settings and manually allow photos permission");
      }
    }




  }
  updateProfile(){
    if(nameController.text.isEmpty||emailController.text.isEmpty||numberController.text.isEmpty){
      Utils.snackBar("Message", "Name, Email and Phone number fields are required.");
      return;
    }
    enabledSaveButton(false);
    loadingUpdateProfile(true);
    update();
    CollectionReference users = FirebaseFirestore.instance.collection('user');
    users.doc(FirebaseAuth.instance.currentUser!.uid).update({
      "name":nameController.text,
      "email":emailController.text,
      "phone":numberController.text,
    }).then((value) {
      getProfileData();
      Utils.snackBar("Message", "Profile updated.");
      enabledSaveButton(true);
      loadingUpdateProfile(false);
      update();
    }).catchError((onError){
      enabledSaveButton(true);
      loadingUpdateProfile(false);
      update();
      Utils.snackBar("Message", "Updated failed.");
    });
  }

  getProfileImage() async{
    try {
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        cropProfileImage(pickedFile.path);

      } else {
        Utils.toastMessage("No image selected.");
      }
    }on PlatformException catch(e){
      log("$e");
    }
  }
  cropProfileImage(filePath) async {
    CroppedFile? croppedImage = await ImageCropper().cropImage(
      sourcePath: filePath,
    );
    if (croppedImage != null) {
      file.value=File(croppedImage.path);
      update();
      CollectionReference users = FirebaseFirestore.instance.collection('user');
      final storageRef = FirebaseStorage.instance.ref("images/${file.value.path.split("/").last}");

      final uploadTask = storageRef.putFile(file.value);
      uploadTask.snapshotEvents.listen((TaskSnapshot taskSnapshot) async {
        switch (taskSnapshot.state) {
          case TaskState.running:
            final progress =
                100.0 * (taskSnapshot.bytesTransferred / taskSnapshot.totalBytes);
            print("Upload is $progress% complete.");
            break;
          case TaskState.paused:
            print("Upload is paused.");
            break;
          case TaskState.canceled:
            print("Upload was canceled");
            break;
          case TaskState.error:
            break;
          case TaskState.success:
            storageRef.getDownloadURL().then((value) {
              users.doc(FirebaseAuth.instance.currentUser!.uid).update({
                "image":value
              }).then((value) {
                getProfileData();
              }).catchError((onError){
              });
            });
            break;
        }
      });
    }
  }
  setLocationEnabled() async{
    Get.dialog(showCommonDialog(
        "Location permission required!",
        "User needs location permission for searching nearest Salon in your current location")).then((onValue) async {

      if(onValue==true){
        l.Location location =  l.Location();
        bool serviceEnabled=false;
        l.PermissionStatus permissionGranted=l.PermissionStatus.denied;
        serviceEnabled = await location.serviceEnabled();
        if (!serviceEnabled) {
          serviceEnabled = await location.requestService();
          if (!serviceEnabled) {
            Utils.toastMessage("Sorry! Your phone has no location service!");
            return;
          }
        }

        permissionGranted = await location.hasPermission();
        if (permissionGranted == l.PermissionStatus.denied) {
          permissionGranted = await location.requestPermission();
          if (permissionGranted != l.PermissionStatus.granted) {
            Utils.toastMessage("Sorry! Permission Denied by System! Please go to settings and manually allow location permission");
            return;
          }
        }
        locationLoading(true);
        update();

        location.getLocation().then((onValue){
          log("message location ${onValue.latitude} ${onValue.longitude}");
          cameraPosition.value=CameraPosition(target: LatLng(onValue.latitude??0.0,onValue.longitude??0.0));
          //googleMapController!.animateCamera(CameraUpdate.newCameraPosition(cameraPosition.value));
          locationEnabled(true);
          locationLoading(false);
          update();
        });
      }
      if(onValue==false){
        setLocationEnabled();
      }
    });


  }

  showCommonDialog(String title,String message){
    return Dialog(
      backgroundColor: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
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
  var loadingUpdateProfile=false.obs;
  var enabledSaveButton=true.obs;
  var phoneNumber="".obs;
  var countryCode="".obs;
  var completedPhoneNumber="".obs;
  var isPhoneTyping=false.obs;
  var isPhoneError=false.obs;
  checkPhoneError(String val){
    isPhoneTyping.value=true;
    if(Validator.validatePhone(val)==null){
      isPhoneError.value=false;
    }else{
      isPhoneError.value=true;
    }
  }
  var uploadImage=false.obs;
  final passwordController=TextEditingController();
  var showLoginOrHidePassword=true.obs;
  changePasswordVisibility(){
    showLoginOrHidePassword.value=!showLoginOrHidePassword.value;
    update();
  }

  var loadingChange=false.obs;
  var enableChange=true.obs;
  final currentPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  var showCurrentPassword=true.obs;
  var showNewPassword=true.obs;
  changeCurrentPasswordVisibility(){
    showCurrentPassword.value=!showCurrentPassword.value;
    update();
  }
  changeNewPasswordVisibility(){
    showNewPassword.value=!showNewPassword.value;
    update();
  }
  


  var faqList=[
    FAQ(title: "Title",description: "Description",expanded: false),
    FAQ(title: "Title",description: "Description",expanded: false),
    FAQ(title: "Title",description: "Description",expanded: false),
    FAQ(title: "Title",description: "Description",expanded: false),
    FAQ(title: "Title",description: "Description",expanded: false),
    FAQ(title: "Title",description: "Description",expanded: false),
    FAQ(title: "Title",description: "Description",expanded: false),
    FAQ(title: "Title",description: "Description",expanded: false),
    FAQ(title: "Title",description: "Description",expanded: false),
    FAQ(title: "Title",description: "Description",expanded: false),
  ];

  void getProfileData() {
    firebaseFirestore.collection("user").doc(firebaseAuth.currentUser?.uid).get().then((onValue){
      var d=onValue.data()??<String, dynamic>{};
      email.value=d['email']??"";
      emailController.text=email.value;
      image.value=d['image']??"";
      name.value=d['name']??"";
      nameController.text=name.value;
      mobile.value=d['phone']??"";
      numberController.text=mobile.value;
      update();
    });
  }

  updateToken()async{
    await FirebaseMessaging.instance.subscribeToTopic("admin");
    await FirebaseMessaging.instance.subscribeToTopic("user");
    await FirebaseMessaging.instance.subscribeToTopic("community");
    var token=await FirebaseMessaging.instance.getToken()??"";
    log("message token ${token}");
    FirebaseFirestore.instance.collection("user").doc(FirebaseAuth.instance.currentUser?.uid).update(
        {"token":token});
    FirebaseFirestore.instance.collection("homes").where("uid",isEqualTo: FirebaseAuth.instance.currentUser?.uid).get().then((onValue){
      if(onValue.docs.isNotEmpty){
        for(var doc in onValue.docs){
          FirebaseFirestore.instance.collection("homes").doc(doc.id).update({"token":token});
        }
      }
    });
  }


  var communityFile=File("");
  final entryController = TextEditingController();
  cancelImage(){
    communityFile=File("");
    update();
  }
  var mentionName="".obs;
  var mentionImage="".obs;
  var mentionKey="".obs;

  setMentionId(String name,String key,String image){
    mentionName.value=name;
    mentionKey.value=key;
    mentionImage.value=image;
    update();
  }

  cancelMentionId(){
    mentionName.value="";
    mentionKey.value="";
    update();
  }

  var updateCommunityMessage=false.obs;

  setUpdateCommunity(){
    updateCommunityMessage(true);
    update();
  }
  cancelUpdateCommunity(){
    updateCommunityMessage(false);
    editedGroupKey.value="";
    entryController.text="";

    update();
  }

  Future<void> getSelectedImage(BuildContext context) async {
    try {
      final pickedFile = await ImagePicker()
          .pickImage(source: ImageSource.gallery, imageQuality: 40);
      if (pickedFile != null) {
        communityFile=File(pickedFile.path);
        update();
      } else {
        "No image selected.".showToast(context, Colors.white, Colors.black);
      }
    } on PlatformException catch (e) {
      log("$e");
    }
  }

  var enableSendButton=true.obs;
  var loadingSendButton=false.obs;

  var editedGroupKey="".obs;

  sendGroupMessage() async {
    if(entryController.text.isEmpty&&communityFile.path.isEmpty){
      return;
    }
    enableSendButton(false);
    loadingSendButton(true);
    update();
    var fcmToken="";
    if(mentionKey.value.isNotEmpty){
      var sec_token=await FirebaseFirestore.instance.collection("security").doc(mentionKey.value).get();
      if(sec_token.exists){
        fcmToken=sec_token.data()!['token'];
      }else{
        var user_token=await FirebaseFirestore.instance.collection("user").doc(mentionKey.value).get();
        fcmToken=user_token.data()!['token'];
      }


      AccessTokenFirebase accessTokenFirebase = AccessTokenFirebase();
      String token = await accessTokenFirebase.getAccessToken();
      Map<String, String> headers = {
        HttpHeaders.contentTypeHeader: 'application/json',
        HttpHeaders.authorizationHeader: 'Bearer ${token}'
      };
      var body= {
        "message":{
          "notification": {
            "title": "${name.value} has replied to your message.",
            "body": "${entryController.text}",
            "image": "${image.value}",
          },
          "android": {
            "notification": {
              "sound": "default",
              "channel_id": "nightwatch"
            }
          },
          "data":{
            'type':"community",
            "title": "${name.value} has replied to your message.",
            "body": "${entryController.text}",
            "image": "${image.value}",
            "securityId":"",
            "securityName":"",
            "securityImage":"",
            "userImage":"",
            "userName":""
          },
          "apns": {
            "payload": {
              "aps": {
                "sound": "default",
                "badge": 1,
                "alert":{
                  "title": "${name.value} has replied to your message.",
                  "body": "${entryController.text}",
                  "image": "${image.value}",
                }
              }
            },
            "headers": {
              "apns-priority": "5"
            },
          },
          "token": "${fcmToken}"
        }
      };
      http.post(Uri.parse(sendNotificationUrl),headers: headers,body: jsonEncode(body));
      Map<String,dynamic> map={
        "type":"community",
        "title": "${name.value} has replied to your message.",
        "body": "${entryController.text}",
        "image": "${image.value}",
        "time":Timestamp.now().millisecondsSinceEpoch,
        "securityId":"",
        "securityName":"",
        "securityImage":"",
        "userImage":"",
        "userName":"",
        "userId":"",
        "uid":mentionKey.value
      };
      FirebaseFirestore.instance.collection('notification').add(map);
      log("message $body");
    }
    if(communityFile.path.isNotEmpty){
      final storageRef = FirebaseStorage.instance.ref("images/${communityFile.path.split("/").last}");

      final uploadTask = storageRef.putFile(communityFile);
      uploadTask.snapshotEvents.listen((TaskSnapshot taskSnapshot) async {
        switch (taskSnapshot.state) {
          case TaskState.running:
            final progress =
                100.0 * (taskSnapshot.bytesTransferred / taskSnapshot.totalBytes);
            print("Upload is $progress% complete.");
            break;
          case TaskState.paused:
            print("Upload is paused.");
            break;
          case TaskState.canceled:
            print("Upload was canceled");
            break;
          case TaskState.error:
            break;
          case TaskState.success:
            storageRef.getDownloadURL().then((value) {
              var url="";
              var elements = linkify(entryController.text,
                  options: LinkifyOptions(
                    humanize: false,
                  ));
              for (var e in elements) {

                if (e is LinkableElement) {
                  if(url.isEmpty){
                    url=e.url;
                  }

                }

              }
              Map<String,dynamic> map={
                "message":entryController.text,
                "timestamp":Timestamp.now().millisecondsSinceEpoch,
                "mention_id":mentionKey.value,
                "mention_name":mentionKey.value,
                "mention_image":mentionKey.value,
                "file":value,
                "link":url,
                "from_id":firebaseAuth.currentUser?.uid,
                "from_name":name.value,
                "from_image":image.value,
              };
              log("message ${map}");
              firebaseFirestore.collection("group").add(map).then((onValue){
                entryController.text="";
                communityFile=File("");
                enableSendButton(true);
                loadingSendButton(false);
                update();
                sendCommunityNotification();
              }).onError((e,s){
                Utils.snackBar("dsfdsf", "$e");
                enableSendButton(true);
                loadingSendButton(false);
                update();
              });
            });
            break;
        }
      });
    }
    else{
      var url="";
      var elements = linkify(entryController.text,
          options: LinkifyOptions(
            humanize: false,
          ));
      for (var e in elements) {

        if (e is LinkableElement) {
          if(url.isEmpty){
            url=e.url;
          }
        }
      }
      Map<String,dynamic> map={
        "message":entryController.text,
        "timestamp":Timestamp.now().millisecondsSinceEpoch,
        "mention_id":mentionKey.value,
        "mention_name":mentionName.value,
        "mention_image":mentionImage.value,
        "file":"",
        "link":url,
        "from_id":firebaseAuth.currentUser?.uid,
        "from_name":name.value,
        "from_image":image.value,
      };
      log("message ${map}");
      firebaseFirestore.collection("group").add(map).then((onValue){
        entryController.text="";
        communityFile=File("");

        enableSendButton(true);
        loadingSendButton(false);

       cancelMentionId();
sendCommunityNotification();
      }).onError((e,s){
        Utils.snackBar("dsfdsf", "$e");
        enableSendButton(true);
        loadingSendButton(false);
        update();
      });
    }



  }
  sendAdminMessage() async {
    if(entryController.text.isEmpty&&communityFile.path.isEmpty){
      return;
    }
    enableSendButton(false);
    loadingSendButton(true);
    update();
    var filePath="";
    if(communityFile.path.isNotEmpty){
      final storageRef = FirebaseStorage.instance.ref("images/${communityFile.path.split("/").last}");

      final uploadTask = storageRef.putFile(communityFile);
      uploadTask.snapshotEvents.listen((TaskSnapshot taskSnapshot) async {
        switch (taskSnapshot.state) {
          case TaskState.running:
            final progress =
                100.0 * (taskSnapshot.bytesTransferred / taskSnapshot.totalBytes);
            print("Upload is $progress% complete.");
            break;
          case TaskState.paused:
            print("Upload is paused.");
            break;
          case TaskState.canceled:
            print("Upload was canceled");
            break;
          case TaskState.error:
            break;
          case TaskState.success:
            storageRef.getDownloadURL().then((value) {
              var url="";
              var elements = linkify(entryController.text,
                  options: LinkifyOptions(
                    humanize: false,
                  ));
              for (var e in elements) {

                if (e is LinkableElement) {
                  if(url.isEmpty){
                    url=e.url;
                  }

                }

              }
              Map<String,dynamic> map={
                "message":entryController.text,
                "timestamp":Timestamp.now().millisecondsSinceEpoch,
                "mention_id":mentionKey.value,
                "mention_name":mentionKey.value,
                "mention_image":mentionKey.value,
                "file":value,
                "link":url,
                "from_id":firebaseAuth.currentUser?.uid,
                "from_name":name.value,
                "from_image":image.value,
              };
              log("message ${map}");
              firebaseFirestore.collection("user").doc(FirebaseAuth.instance.currentUser?.uid).update(
                  {"ad_chat":1});
              firebaseFirestore.collection("user").doc(FirebaseAuth.instance.currentUser?.uid).collection("chat_admin").add(map).then((onValue) async{
                entryController.text="";
                communityFile=File("");
                await sendNotification();
                enableSendButton(true);
                loadingSendButton(false);
                update();
              }).onError((e,s){
                Utils.snackBar("dsfdsf", "$e");
                enableSendButton(true);
                loadingSendButton(false);
                update();
              });
            });
            break;
        }
      });
    }
    else{
      var url="";
      var elements = linkify(entryController.text,
          options: LinkifyOptions(
            humanize: false,
          ));
      for (var e in elements) {

        if (e is LinkableElement) {
          if(url.isEmpty){
            url=e.url;
          }

        }

      }

      Map<String,dynamic> map={
        "message":entryController.text,
        "timestamp":Timestamp.now().millisecondsSinceEpoch,
        "mention_id":mentionKey.value,
        "mention_name":mentionName.value,
        "mention_image":mentionImage.value,
        "file":filePath,
        "link":url,
        "from_id":firebaseAuth.currentUser?.uid,
        "from_name":name.value,
        "from_image":image.value,
      };
      log("message ${map}");
      firebaseFirestore.collection("user").doc(FirebaseAuth.instance.currentUser?.uid).update(
          {"ad_chat":1});
      firebaseFirestore.collection("user").doc(FirebaseAuth.instance.currentUser?.uid).collection("chat_admin").add(map).then((onValue) async{
        entryController.text="";
        communityFile=File("");

        enableSendButton(true);
        loadingSendButton(false);
        cancelMentionId();
        await sendNotification();

      }).onError((e,s){
        Utils.snackBar("dsfdsf", "$e");
        enableSendButton(true);
        loadingSendButton(false);
        update();
      });
    }



  }
  sendCommunityNotification() async{
    AccessTokenFirebase accessTokenFirebase = AccessTokenFirebase();
    String token = await accessTokenFirebase.getAccessToken();
    Map<String, String> headers = {
      HttpHeaders.contentTypeHeader: 'application/json',
      HttpHeaders.authorizationHeader: 'Bearer ${token}'
    };
    var body= {
      "message":{
        "notification": {
          "title": "New message from community chat",
          "body": "${entryController.text}",
          "image": "${image.value}",
        },
        "android": {
          "notification": {
            "sound": "default",
            "channel_id": "nightwatch"
          }
        },
        "data":{
          'type':"community_message",
          "title": "New message from community room",
          "body": "${entryController.text}",
          "image": "${image.value}",
          "securityId":"",
          "securityName":"",
          "securityImage":"",
          "userImage":"",
          "userName":""
        },
        "apns": {
          "payload": {
            "aps": {
              "sound": "default",
              "alert":{
                "title": "New message from community room",
                "body": "${entryController.text}",
                "image": "${image.value}",
              }
            }
          },
          "headers": {
            "apns-priority": "5"
          },
        },
        "topic": "community"
      }
    };
    http.post(Uri.parse(sendNotificationUrl),headers: headers,body: jsonEncode(body));
  }
  Future sendNotification() async{
    var pushNotificiations = await FirebaseFirestore.instance.collection('security').where("type",isEqualTo: 3).where("status",isEqualTo: "Complete").get();
    var pushNotificiations1 = await FirebaseFirestore.instance.collection('security').where("type",isEqualTo: 1).where("status",isEqualTo: "Complete").get();
    AccessTokenFirebase accessTokenFirebase = AccessTokenFirebase();
    String token = await accessTokenFirebase.getAccessToken();
    Map<String, String> headers = {
      HttpHeaders.contentTypeHeader: 'application/json',
      HttpHeaders.authorizationHeader: 'Bearer ${token}'
    };
    for(var doc in pushNotificiations1.docs){
      dynamic count;
      try{
        count= await FirebaseFirestore.instance.collection('notification').where("uid",isEqualTo: doc.id).get();
        count=count.size+1;
      }catch(e){
        count=0;
      }
      log("message name ${doc['name']}");
      Map<String,dynamic> map={
        "type":"chat_assistant",
        "title": "New chat assistant message",
        "body": "${nameController.text} has started a chat with the assistant.",
        "image": "${image.value}",
        "time":Timestamp.now().millisecondsSinceEpoch,
        "securityId":"",
        "securityName":"",
        "securityImage":"",
        "userImage":"",
        "userName":"",
        "userId":FirebaseAuth.instance.currentUser?.uid,
        "uid":doc.id
      };
      FirebaseFirestore.instance.collection('notification').add(map);

      var body=
      {
        "message":{
          "notification": {
            "title": "New chat assistant message",
            "body": "${nameController.text} has started a chat with the assistant.",
            "image": "${image.value}",

          },
          "android": {
            "notification": {
              "sound": "default",
              "channel_id": "nightwatch"
            }
          },
          "data":{
            "type":"chat_assistant",
            "title": "New chat assistant message",
            "body": "${nameController.text} has started a chat with the assistant.",
            "image": "${image.value}",
            "userId":FirebaseAuth.instance.currentUser?.uid,

          },
          "apns": {
            "payload": {
              "aps": {
                "sound": "default",
                'badge':count,
                "alert":{
                  "title": "New chat assistant message",
                  "body": "${nameController.text} has started a chat with the assistant.",
                  "image": "${image.value}",
                }
              }
            },
            "headers": {
              "apns-priority": "5"
            },
          },
          "token": "${doc['token']}"
        }
      };
      http.post(Uri.parse(sendNotificationUrl),headers: headers,body: jsonEncode(body));

    }
    for(var doc in pushNotificiations.docs){
      dynamic count;
      try{
        count= await FirebaseFirestore.instance.collection('notification').where("uid",isEqualTo: doc.id).get();
        count=count.size+1;
      }catch(e){
        count=0;
      }
      log("message name ${doc['name']}");
      Map<String,dynamic> map={
        "type":"chat_assistant",
        "title": "New chat assistant message",
        "body": "${nameController.text} has started a chat with the assistant.",
        "image": "${image.value}",
        "time":Timestamp.now().millisecondsSinceEpoch,
        "securityId":"",
        "securityName":"",
        "securityImage":"",
        "userImage":"",
        "userName":"",
        "userId":FirebaseAuth.instance.currentUser?.uid,
        "uid":doc.id
      };
      FirebaseFirestore.instance.collection('notification').add(map);
      AccessTokenFirebase accessTokenFirebase = AccessTokenFirebase();
      String token = await accessTokenFirebase.getAccessToken();
      Map<String, String> headers = {
        HttpHeaders.contentTypeHeader: 'application/json',
        HttpHeaders.authorizationHeader: 'Bearer ${token}'
      };
      var body=
      {
        "message":{
          "notification": {
            "title": "New chat assistant message",
            "body": "${nameController.text} has started a chat with the assistant.",
            "image": "${image.value}",

          },
          "android": {
            "notification": {
              "sound": "default",
              "channel_id": "nightwatch"
            }
          },
          "data":{
            "type":"chat_assistant",
            "title": "New chat assistant message",
            "body": "${nameController.text} has started a chat with the assistant.",
            "image": "${image.value}",
            "userId":FirebaseAuth.instance.currentUser?.uid,
          },
          "apns": {
            "payload": {
              "aps": {
                "sound": "default",
                'badge':count,
                "alert":{
                  "title": "New chat assistant message",
                  "body": "${nameController.text} has started a chat with the assistant.",
                  "image": "${image.value}",
                }
              }
            },
            "headers": {
              "apns-priority": "5"
            },
          },
          "token": "${doc['token']}"
        }
      };
      http.post(Uri.parse(sendNotificationUrl),headers: headers,body: jsonEncode(body));
    }
  }
  setEditGroupMessage(String key,String message){
    editedGroupKey.value=key;
    entryController.text=message;
    setUpdateCommunity();
  }

  editGroupMessage(){
    if(entryController.text.isEmpty&&communityFile.path.isEmpty){
      return;
    }
    enableSendButton(false);
    loadingSendButton(true);
    update();
    var filePath="";
    if(communityFile.path.isNotEmpty){
      final storageRef = FirebaseStorage.instance.ref("images/${communityFile.path.split("/").last}");

      final uploadTask = storageRef.putFile(communityFile);
      uploadTask.snapshotEvents.listen((TaskSnapshot taskSnapshot) async {
        switch (taskSnapshot.state) {
          case TaskState.running:
            final progress =
                100.0 * (taskSnapshot.bytesTransferred / taskSnapshot.totalBytes);
            print("Upload is $progress% complete.");
            break;
          case TaskState.paused:
            print("Upload is paused.");
            break;
          case TaskState.canceled:
            print("Upload was canceled");
            break;
          case TaskState.error:
            break;
          case TaskState.success:
            storageRef.getDownloadURL().then((value) {
              var url="";
              var elements = linkify(entryController.text,
                  options: LinkifyOptions(
                    humanize: false,
                  ));
              for (var e in elements) {

                if (e is LinkableElement) {
                  if(url.isEmpty){
                    url=e.url;
                  }

                }

              }
              Map<String,dynamic> map={
                "message":entryController.text,
                "file":value,
                "link":url
              };
              log("message ${map}");
              firebaseFirestore.collection("group").doc(editedGroupKey.value).update(map).then((onValue){
                entryController.text="";
                communityFile=File("");
                enableSendButton(true);
                loadingSendButton(false);
                cancelUpdateCommunity();
                update();
              }).onError((e,s){
                Utils.snackBar("dsfdsf", "$e");
                enableSendButton(true);
                loadingSendButton(false);
                update();
              });
            });
            break;
        }
      });
    }
    else{
      var url="";
      var elements = linkify(entryController.text,
          options: LinkifyOptions(
            humanize: false,
          ));
      for (var e in elements) {

        if (e is LinkableElement) {
          if(url.isEmpty){
            url=e.url;
          }

        }

      }

      Map<String,dynamic> map={
        "message":entryController.text,
        "link":url,
      };
      log("message ${map}");
      firebaseFirestore.collection("group").doc(editedGroupKey.value).update(map).then((onValue){
        entryController.text="";
        communityFile=File("");
        enableSendButton(true);
        loadingSendButton(false);
        cancelMentionId();
        cancelUpdateCommunity();
      }).onError((e,s){
        Utils.snackBar("dsfdsf", "$e");
        enableSendButton(true);
        loadingSendButton(false);
        update();
      });
    }



  }

  editAdminMessage(){
    if(entryController.text.isEmpty&&communityFile.path.isEmpty){
      return;
    }
    enableSendButton(false);
    loadingSendButton(true);
    update();
    var filePath="";
    if(communityFile.path.isNotEmpty){
      final storageRef = FirebaseStorage.instance.ref("images/${communityFile.path.split("/").last}");

      final uploadTask = storageRef.putFile(communityFile);
      uploadTask.snapshotEvents.listen((TaskSnapshot taskSnapshot) async {
        switch (taskSnapshot.state) {
          case TaskState.running:
            final progress =
                100.0 * (taskSnapshot.bytesTransferred / taskSnapshot.totalBytes);
            print("Upload is $progress% complete.");
            break;
          case TaskState.paused:
            print("Upload is paused.");
            break;
          case TaskState.canceled:
            print("Upload was canceled");
            break;
          case TaskState.error:
            break;
          case TaskState.success:
            storageRef.getDownloadURL().then((value) {
              var url="";
              var elements = linkify(entryController.text,
                  options: LinkifyOptions(
                    humanize: false,
                  ));
              for (var e in elements) {

                if (e is LinkableElement) {
                  if(url.isEmpty){
                    url=e.url;
                  }

                }

              }
              Map<String,dynamic> map={
                "message":entryController.text,
                "file":value,
                "link":url
              };
              log("message ${map}");
              firebaseFirestore.collection("user").doc(FirebaseAuth.instance.currentUser?.uid).collection("chat_admin").doc(editedGroupKey.value).update(map).then((onValue){
                entryController.text="";
                communityFile=File("");
                enableSendButton(true);
                loadingSendButton(false);
                cancelUpdateCommunity();
                update();
              }).onError((e,s){
                Utils.snackBar("dsfdsf", "$e");
                enableSendButton(true);
                loadingSendButton(false);
                update();
              });
            });
            break;
        }
      });
    }
    else{
      var url="";
      var elements = linkify(entryController.text,
          options: LinkifyOptions(
            humanize: false,
          ));
      for (var e in elements) {

        if (e is LinkableElement) {
          if(url.isEmpty){
            url=e.url;
          }

        }

      }

      Map<String,dynamic> map={
        "message":entryController.text,
        "link":url,
      };
      log("message ${map}");
      firebaseFirestore.collection("user").doc(FirebaseAuth.instance.currentUser?.uid).collection("chat_admin").doc(editedGroupKey.value).update(map).then((onValue){
        entryController.text="";
        communityFile=File("");
        enableSendButton(true);
        loadingSendButton(false);
        cancelMentionId();
        cancelUpdateCommunity();
      }).onError((e,s){
        Utils.snackBar("dsfdsf", "$e");
        enableSendButton(true);
        loadingSendButton(false);
        update();
      });
    }



  }


  deleteCommunityMessage(String kk){
    firebaseFirestore.collection("group").doc(kk).delete();
  }

  void checkFreeze() {
    if(FirebaseAuth.instance.currentUser==null){
      return;
    }
    firebaseFirestore.collection("user").doc(firebaseAuth.currentUser?.uid).snapshots().listen((onData){
      if(onData.exists){
        var d=onData.data()??<String, dynamic>{};

        if(d['is_freeze']==1){
          showAppLockFreezeDialog(2);
        }
      }else{
        showAppLockFreezeDialog(1);
      }

    });

  }








}
