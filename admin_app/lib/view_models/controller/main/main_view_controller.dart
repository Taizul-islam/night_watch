import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:detectable_text_field/widgets/detectable_text_editing_controller.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:geolocator/geolocator.dart';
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
import 'package:nightwatchadmin/models/faq.dart';
import 'package:nightwatchadmin/utils/extensions.dart';
import 'package:nightwatchadmin/view/auth/login_view.dart';
import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:permission_handler/permission_handler.dart';


import '../../../data/response/status.dart';

import '../../../res/colors/app_color.dart';

import '../../../utils/access_token_firebase.dart';
import '../../../utils/utils.dart';
import '../../../utils/validators.dart';
import '../../../view/widget/common_button.dart';
import '../user_preference/user_prefrence_view_model.dart';

class MainViewController extends GetxController with GetTickerProviderStateMixin{
  var currentPage = "page1".obs;
  var selectedIndex = 0.obs;
  var file=File("").obs;
  var locationEnabled=false.obs;
  var locationLoading=false.obs;
  var loadingUserInfo=false.obs;
  var storagePermission = false.obs;
  var photosPermission = false.obs;
  final picker= ImagePicker();

  FirebaseAuth firebaseAuth=FirebaseAuth.instance;
  FirebaseFirestore firebaseFirestore=FirebaseFirestore.instance;

  List<String> pageKeys = ["page1", "page2", "page3", "page4",'page5'];
  final firstNameController = TextEditingController();
  final emailController = TextEditingController();
  final addressController = TextEditingController();
  var cameraPosition=  const CameraPosition(target: LatLng(0.0,0.0),zoom: 14).obs;
  var lat=0.0.obs;
  var lng=0.0.obs;
  late TabController alerTabController;
  late TabController paymentTabController;
  var listVisitedPage=<int>[0];
  final Map<String, GlobalKey<NavigatorState>> navigatorKeys = {
    "page1": GlobalKey<NavigatorState>(),
    "page2": GlobalKey<NavigatorState>(),
    "page3": GlobalKey<NavigatorState>(),
    "page4": GlobalKey<NavigatorState>(),
    "page5": GlobalKey<NavigatorState>(),
  };
  AccessTokenFirebase accessTokenFirebase = AccessTokenFirebase();

  void selectTab(String tabItem, int index,int from) async{
    if (tabItem == currentPage.value) {
      navigatorKeys[tabItem]!.currentState!.popUntil((route) => route.isFirst);
    } else {

        currentPage.value = pageKeys[index];
        selectedIndex.value = index;

        listVisitedPage.add(index);
    }
    //2===from pending first index tab
    if(from==2){
      alerTabController.animateTo(0);
      paymentTabController.animateTo(0);

    }
    update();
  }
  @override
  void onInit(){
    super.onInit();
    alerTabController=TabController(length: 3, vsync: this);
    paymentTabController=TabController(length: 2, vsync: this);
    checkLocation();
    checkSubscription();
    getProfileData();
    updateToken();
    listenUser();

  }
  Future<void> deleteCollection(String uid) async {

    WriteBatch batch = FirebaseFirestore.instance.batch();
    CollectionReference collectionRef = FirebaseFirestore.instance.collection("user").doc(uid).collection("chat_admin");
    QuerySnapshot querySnapshot = await collectionRef.limit(100).get();
    for (QueryDocumentSnapshot doc in querySnapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
    if (querySnapshot.docs.isNotEmpty) {
      await deleteCollection(uid);
    }
  }
  sendAdminMessage(String uid,String token) async {
    if(entryController.text.isEmpty){
      Utils.snackBar("Message", "Please write something");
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
              //log("message ${map}");
              firebaseFirestore.collection("user").doc(uid).collection("chat_admin").add(map).then((onValue) async{
                entryController.text="";
                communityFile=File("");
                await sendNotification(uid,token);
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
      //log("message ${map}");
      firebaseFirestore.collection("user").doc(uid).collection("chat_admin").add(map).then((onValue) async{
        entryController.text="";
        communityFile=File("");
        await sendNotification(uid,token);
        enableSendButton(true);
        loadingSendButton(false);
        cancelMentionId();

      }).onError((e,s){
        Utils.snackBar("dsfdsf", "$e");
        enableSendButton(true);
        loadingSendButton(false);
        update();
      });
    }



  }
  editAdminMessage(String uid,String token){
    if(entryController.text.isEmpty){
      Utils.snackBar("Message", "Please write something");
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
           //   log("message ${map}");
              firebaseFirestore.collection("user").doc(uid).collection("chat_admin").doc(editedGroupKey.value).update(map).then((onValue){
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
     // log("message ${map}");
      firebaseFirestore.collection("user").doc(uid).collection("chat_admin").doc(editedGroupKey.value).update(map).then((onValue){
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
  Future sendNotification(String uid,String token) async{

    AccessTokenFirebase accessTokenFirebase = AccessTokenFirebase();
    String token = await accessTokenFirebase.getAccessToken();
    Map<String, String> headers = {
      HttpHeaders.contentTypeHeader: 'application/json',
      HttpHeaders.authorizationHeader: 'Bearer ${token}'
    };
    dynamic count;
    try{
      count= await FirebaseFirestore.instance.collection('notification').where("uid",isEqualTo: uid).get();
      count=count.size+1;
    }catch(e){
      count=0;
    }
    var sec_token=await FirebaseFirestore.instance.collection("user").doc(uid).get();

    Map<String,dynamic> map={
      "type":"chat_assistant",
      "title": "New chat assistant message",
      "body": "${name.value} has sent a message to the chat assistant.",
      "image": "${image.value}",
      "time":Timestamp.now().millisecondsSinceEpoch,
      "securityId":"",
      "securityName":"",
      "securityImage":"",
      "userImage":"",
      "userName":"",
      "userId":"",
      "uid":uid
    };
    FirebaseFirestore.instance.collection('notification').add(map);

    var body=
    {
      "message":{
        "notification": {
          "title": "New chat assistant message",
          "body": "${name.value} has sent a message to the chat assistant.",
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
          "body": "${name.value} has sent a message to the chat assistant.",
          "image": "${image.value}",
        },
        "apns": {
          "payload": {
            "aps": {
              "sound": "default",
              'badge':1,
              "alert":{
                "title": "New chat assistant message",
                "body": "${name.value} has sent a message to the chat assistant.",
                "image": "${image.value}",
              }
            }
          },
          "headers": {
            "apns-priority": "5"
          },
        },
        "token": "${sec_token.data()?['token']}"
      }
    };
    http.post(Uri.parse(sendNotificationUrl),headers: headers,body: jsonEncode(body));
  }

  void handleBackPress() {
    if(listVisitedPage.length>1){
      listVisitedPage.clear();
      listVisitedPage.add(0);
      selectTab("page1", 0, 1);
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
              "The Night Watch Admin app needs photos permission to set your profile image."),
            barrierDismissible: false
          ).then((onValue) async {
               // log("message then value ${onValue}");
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
              "The Night Watch Admin app needs storage permission to set your profile image.")).then((onValue) async {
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
            "The Night Watch Admin app needs photos permission to set your profile image.")).then((onValue) async {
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
  getProfileImage() async{
    try {
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        cropProfileImage(pickedFile.path);

      } else {
        Utils.toastMessage("No image selected.");
      }
    }on PlatformException catch(e){
      //log("$e");
    }
  }
  cropProfileImage(filePath) async {
    CroppedFile? croppedImage = await ImageCropper().cropImage(
      sourcePath: filePath,
    );
    if (croppedImage != null) {
      file.value=File(croppedImage.path);
      update();
      CollectionReference users = FirebaseFirestore.instance.collection('security');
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
                Utils.snackBar("Message", "Updated profile image");
              }).catchError((onError){
                Utils.snackBar("Error", "Updated profile image failed");
              });
            });
            break;
        }
      });
    }
  }
  setLocationEnabled() async{
    Get.dialog(Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(15.0),

        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20)
        ),
        margin: EdgeInsets.symmetric(horizontal: getDeviceType()=="ipad"?ScreenUtil().screenWidth*0.3:0),
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment:
            CrossAxisAlignment.center,
            children: [
              "Location Permission Required".apply(
                  fontWeight: FontWeight.w500,
                  color:
                  AppColor.primaryColor,
                  fontSize: 14),
              Utils.height(15),
              "The Night Watch Admin App requires access to your location to respond to emergencies and enhance your security. Please enable location services for full functionality."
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
                          Get.back(result: true);
                        }, loading: false, btnName: 'Continue', btnColor: AppColor.primaryColor, elevation: 10, txtColor: AppColor.whiteColor,
                      )
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    )).then((onValue) async {

      if(onValue==true){
        bool serviceEnabled;
        LocationPermission permission;

        // Test if location services are enabled.
        serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (!serviceEnabled) {
          // Location services are not enabled don't continue
          // accessing the position and request users of the
          // App to enable the location services.
          Utils.toastMessage("Location services are disabled.");
          return;
        }
        permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
          if (permission == LocationPermission.denied) {
            // Permissions are denied, next time you could try
            // requesting permissions again (this is also where
            // Android's shouldShowRequestPermissionRationale
            // returned true. According to Android guidelines
            // your App should show an explanatory UI now.
            Utils.toastMessage("Location permissions are denied");
            return;
          }
        }
        if (permission == LocationPermission.deniedForever) {
          // Permissions are denied forever, handle appropriately.
          Utils.toastMessage("Location permissions are permanently denied, we cannot request permissions.");
          return ;
        }

        _listenLocation();
      }
      if(onValue==false){
        setLocationEnabled();
      }
    });




  }
  updateToken()async{
    await FirebaseMessaging.instance.subscribeToTopic("security");
    await FirebaseMessaging.instance.subscribeToTopic("alert");
    await FirebaseMessaging.instance.subscribeToTopic("community");
    var token=await FirebaseMessaging.instance.getToken()??"";
    FirebaseFirestore.instance.collection("security").doc(FirebaseAuth.instance.currentUser?.uid).update(
        {"token":token});
  }
  Timer? _timer;

  checkLocation() async{
    LocationPermission  permission = await Geolocator.checkPermission();


    if (permission == LocationPermission.denied||permission ==LocationPermission.deniedForever) {
      setLocationEnabled();
    }
    else{
      //locationEnabled(true);
      _listenLocation();


    }
  }
  double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    if (lat1 == 0.0 && lon1 == 0.0) return 0.0; // Ignore first-time invalid values

    const double R = 6371000; // Earth's radius in meters
    double dLat = (lat2 - lat1) * pi / 180;
    double dLon = (lon2 - lon1) * pi / 180;

    double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1 * pi / 180) * cos(lat2 * pi / 180) *
            sin(dLon / 2) * sin(dLon / 2);

    double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return R * c; // Distance in meters
  }
  List<double> lastDistances = [];
  double getStableDistance(double newDistance) {
    lastDistances.add(newDistance);
    if (lastDistances.length > 5) {
      lastDistances.removeAt(0); // Keep only last 5 values
    }
    lastDistances.sort(); // Sort values
    return lastDistances[lastDistances.length ~/ 2]; // Return median
  }
  StreamSubscription<Position>? positionStream;
  Future<void> _listenLocation() async {
    await Geolocator.requestPermission();
    //await Geolocator.requestTemporaryFullAccuracy(purposeKey: 'hhhhh');

    positionStream?.cancel();
    final LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.bestForNavigation,  // Use best accuracy for navigation
      distanceFilter: 1
    );
    positionStream = Geolocator.getPositionStream(locationSettings: locationSettings).listen(
          (Position position) {
            // if (position.accuracy > 4.0) {
            //   return;
            // }
        double newLat = position.latitude;
        double newLng = position.longitude;

            double distance = calculateDistance(lat.value, lng.value, newLat, newLng);
            distance = getStableDistance(distance); // Smooth the value


              lat.value = newLat;
              lng.value = newLng;
              checkNearbyHomes(lat.value, lng.value);

      },
      onError: (error) {
        Utils.snackBar("Error","Location stream error: $error");
      },
    );

    // Position position = await Geolocator.getCurrentPosition(
    //   desiredAccuracy: LocationAccuracy.high,
    // );
    // lat.value = position.latitude;
    // lng.value = position.longitude;
    // log("message strem position ${lat.value} ${lng.value}");
    // Utils.snackBar("Lat", "${lat.value}");
    //
    // // Call your function to check for nearby homes or alerts
    // checkNearbyHomes(lat.value, lng.value);

  }
  Future<void> checkNearbyHomes(double lat, double lng) async {
        FirebaseFirestore.instance.collection("security").doc(FirebaseAuth.instance.currentUser?.uid).update({
          "lat":lat,
          "lng":lng,
        });
        FirebaseFirestore.instance.collection("alert").where("sec_uid",isEqualTo: FirebaseAuth.instance.currentUser?.uid).where("status",isEqualTo: "Accepted").get().then((onValue){
          if(onValue.docs.isNotEmpty){
            var d =onValue.docs[0];
            FirebaseFirestore.instance.collection("alert").doc(d.id).update({
              "sec_lat":lat,
              "sec_lng":lng,
            });
          }
        });
    FirebaseFirestore.instance.collection("homes").where("status", isEqualTo: "Complete").get().then((onValue) {
      if (onValue.docs.isNotEmpty) {
        for (var homeDoc in onValue.docs) {
          var homeData = homeDoc.data();
          int hasEmergency = homeData['has_emergency'];
          bool arrived = homeData['arrived'] ?? false;
          bool near = homeData['near'] ?? false;

          // Skip if home has been processed already
          //if (arrived || hasEmergency == 0) continue;



          double distance = calculateDistance(lat, lng, homeData['lat'], homeData['lng']);
          distance = getStableDistance(distance); // Smooth the value
        //  log("message distance ${distance}");
          Utils.snackBar("distance", "${distance}");
          if (hasEmergency == 1 &&!near && distance < 100) {
            // Security is near the property
            FirebaseFirestore.instance.collection("homes").doc(homeDoc.id).update({"near": true});
            sendNotification1(homeData, "Security personnel is near to your property");
          }
         else if (hasEmergency == 1 && !arrived && distance < 50) {
              // Security arrived
              FirebaseFirestore.instance.collection("homes").doc(homeDoc.id).update({"arrived": true});
              sendNotification1(homeData, "Security just arrived at your property");
            }
         else if (hasEmergency == 0 && !arrived && distance < 150) {
              // Night Watch patrolled the property
              FirebaseFirestore.instance.collection("homes").doc(homeDoc.id).update({"arrived": true});
              sendNotification1(homeData, "Night Watch Security has just patrolled your property.");
            } else if (hasEmergency == 0 && arrived && distance > 150) {
              // Reset arrived status if security has moved far away
              FirebaseFirestore.instance.collection("homes").doc(homeDoc.id).update({"arrived": false});
              FirebaseFirestore.instance.collection("homes").doc(homeDoc.id).update({"near": false});
          }
        }
      }
    });
  }
  Future<void> sendNotification1(Map<String, dynamic> homeData, String body) async {
    String token = await accessTokenFirebase.getAccessToken();
       Map<String, String> headers = {
         HttpHeaders.contentTypeHeader: 'application/json',
         HttpHeaders.authorizationHeader: 'Bearer ${token}'
       };
    Map<String, dynamic> notification = {
      "type": "alert",
      "title": "ALERT🚨",
      "body": body,
      "image": "",
      "time": Timestamp.now().millisecondsSinceEpoch,
      "securityId": "",
      "securityName": "",
      "securityImage": "",
      "userImage": "",
      "userName": "",
      "userId": "",
      "uid": homeData['uid']
    };

    FirebaseFirestore.instance.collection('notification').add(notification);

    var notificationBody = {
      "message": {
        "notification": {
          "title": "ALERT🚨",
          "body": body,
          "image": "",
        },
        "data": {
          "type": "alert",
          "title": "ALERT🚨",
          "body": body,
          "image": "",
          "securityId": "",
          "securityName": "",
          "securityImage": "",
          "userImage": "",
          "userName": "",
          "userId": "",
          "uid": homeData['uid']
        },
        "apns": {
          "payload": {
            "aps": {
              "sound": "default",
              "badge": 1,
              "alert": {
                "title": "ALERT🚨",
                "body": body,
                "image": "",
              }
            }
          },
          "headers": {"apns-priority": "5"},
        },
        "token": "${homeData['token']}",
      }
    };

    var res = await http.post(Uri.parse(sendNotificationUrl), headers: headers, body: jsonEncode(notificationBody));
    print("Notification response: ${res.body}");
  }

  String getShiftDate(DateTime now) {
    if (now.hour >= 18) {
      // Shift starts at 6 PM today
      return DateFormat('yyyy-MM-dd').format(now);
    } else {
      // Shift counts for the previous day
      return DateFormat('yyyy-MM-dd').format(now.subtract(Duration(days: 1)));
    }
  }
  Future<void> incrementVisit(String homeId) async {
    final firestore = FirebaseFirestore.instance;
    final now = DateTime.now();
    final shiftDate = now.hour < 6
        ? now.subtract(Duration(days: 1))
        : now;

    final shiftDateString = "${shiftDate.year}-${shiftDate.month.toString().padLeft(2, '0')}-${shiftDate.day.toString().padLeft(2, '0')}";

    // Reference to the daily visit document for the shift date

    final dailyVisitRef = firestore
        .collection('homes')
        .doc(homeId)
        .collection('dailyVisits')
        .doc(shiftDateString);

    await firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(dailyVisitRef);
      final currentCount = snapshot.exists ? snapshot.get('visitCount') : 0;

      transaction.set(dailyVisitRef, {
        'visitCount': currentCount + 1,
        'date': Timestamp.fromDate(shiftDate),
      });
    });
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
        child: Padding(
          padding: const EdgeInsets.all(15.0),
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

  var communityFile=File("");
  final entryController = TextEditingController();
  final adminFocus=FocusNode();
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
  checkSubscription(){
        firebaseFirestore.collection('subscription').where("status",isEqualTo: "Complete").get().then((onValue){

          for (var action in onValue.docs) {
            var d=action.data()??<String, dynamic>{};
            var time=d['start_time'];
            var l=d['home_ids'] as List;
            if(d['type']=="1 month"){
              DateTime expireDate = Timestamp.fromMillisecondsSinceEpoch(time).toDate().add(const Duration(days: 31));
              DateTime today=Timestamp.now().toDate();
              var remainingDay=expireDate.difference(today).inDays;
              if(remainingDay.isNegative){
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
              }
            }
            else if(d['type']=="12 month") {
              DateTime expireDate = Timestamp.fromMillisecondsSinceEpoch(time)
                  .toDate()
                  .add(const Duration(days: 366));
              DateTime today = Timestamp.now().toDate();
              var remainingDay = expireDate
                  .difference(today)
                  .inDays;
              if (remainingDay.isNegative) {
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
              }

            }

          }


        },onError: (e){
        //  log("message errrt $e");
        }).onError((e,s){
         // log("message errrt $e");
        });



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
     // log("$e");
    }
  }

  var enableSendButton=true.obs;
  var loadingSendButton=false.obs;
  var image="".obs;
  var name="".obs;
  var email="".obs;
  var editedGroupKey="".obs;
  var address="".obs;

  var userTypeId=0.obs;

  setUserTypeId(int val){
    userTypeId.value=val;
  }
  RxBool enableSendEmail = true.obs;
  void getProfileData() {
    try {
      firebaseFirestore.collection("security").doc(
          firebaseAuth.currentUser?.uid).get().then((onValue) {
        var d = onValue.data() ?? <String, dynamic>{};
        email.value = d['email'] ?? "";
        emailController.text=email.value;
        image.value = d['image'] ?? "";
        name.value = d['name'] ?? "";
        firstNameController.text=name.value;
        address.value = d['address'] ?? "";
        addressController.text=address.value;
        update();
      });
    }catch(e){

    }
  }

  updateProfile(){
    if(firstNameController.text.isEmpty||emailController.text.isEmpty||addressController.text.isEmpty){
      Utils.snackBar("Message", "Please fill all fields");
      return;
    }
    CollectionReference users = FirebaseFirestore.instance.collection('security');
    users.doc(FirebaseAuth.instance.currentUser!.uid).update({
      "name":firstNameController.text,
      "email":emailController.text,
      "address":addressController.text,
    }).then((value) {
      Utils.snackBar("Message", "Profile info updated");
    }).catchError((onError){
      Utils.snackBar("Message", "Profile info updated failed");
    });
  }

  sendGroupMessage() async {
    if(entryController.text.isEmpty&&communityFile.path.isEmpty){
      return;
    }
    enableSendButton(false);
    loadingSendButton(true);
    update();
    var filePath="";
    var fcmToken="";
    if(mentionKey.value.isNotEmpty){

      var sec_token=await FirebaseFirestore.instance.collection("security").doc(mentionKey.value).get();
      if(sec_token.exists){
        fcmToken=sec_token.data()!['token'];
      }else{
        var user_token=await FirebaseFirestore.instance.collection("user").doc(mentionKey.value).get();
        //log("message user token ${user_token.data()} ${user_token.exists} ${user_token.id}");
        fcmToken=user_token.data()!['token'];
      }

     // log("message token ${fcmToken}");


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
            "title": "${name.value} has mention you in your community message",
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
            "title": "${name.value} has mention you in your community message",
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
                'badge':1,
                "alert":{
                  "title": "${name.value} has mention you in your community message",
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
        "title": "${name.value} has mention you in your community message",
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
    //  log("message $body");
    }
    if(communityFile.path.isNotEmpty){
      final storageRef = FirebaseStorage.instance.ref("images/${communityFile.path.split("/").last}");

      final uploadTask = storageRef.putFile(communityFile);
      uploadTask.snapshotEvents.listen((TaskSnapshot taskSnapshot) async {
        switch (taskSnapshot.state) {
          case TaskState.running:
            final progress =
                100.0 * (taskSnapshot.bytesTransferred / taskSnapshot.totalBytes);
            //print("Upload is $progress% complete.");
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
             // log("message ${map}");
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
        "file":filePath,
        "link":url,
        "from_id":firebaseAuth.currentUser?.uid,
        "from_name":name.value,
        "from_image":image.value,
      };
    //  log("message ${map}");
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
          "title": "New message from community room",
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
  var style=MapType.hybrid.obs;

  setGoogleMapStyle(MapType mapTYpe){
    style.value=mapTYpe;
    update();
  }

  setEditGroupMessage(String key,String message){
    editedGroupKey.value=key;
    entryController.text=message;
    setUpdateCommunity();
  }

  setBlockUser(String userUID,String name,String image){
    firebaseFirestore.collection("block").doc(userUID).set({
      "name":name,
      "image":image,
    });
    Utils.snackBar("Message", "This users blocked successfully for community chat room");
  }

  editGroupMessage(){
    if(entryController.text.isEmpty){
      Utils.snackBar("Message", "Please write something");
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
              //log("message ${map}");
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
      //log("message ${map}");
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

  var firedAlert=true;


  deleteCommunityMessage(String kk){
    firebaseFirestore.collection("group").doc(kk).delete();
  }

  // Future<void> getDistance(double value, double value2, d, d2,String uid) async {
  //  var distance= FlutterMapMath().distanceBetween(value, value2, d, d2, "meters");
  //  await Future.delayed(const Duration(milliseconds: 50));
  //  if(distance<15&&firedAlert){
  //    firedAlert=false;
  //    Map<String,dynamic> map={
  //      "type":"alert",
  //      "title": "ALERT🚨",
  //      "body": "Night Watch Security has just patrolled your property.",
  //      "image": "${image.value}",
  //      "time":Timestamp.now().millisecondsSinceEpoch,
  //      "securityId":"",
  //      "securityName":"",
  //      "securityImage":"",
  //      "userImage":"",
  //      "userName":"",
  //      "userId":"",
  //      "uid":uid
  //    };
  //    FirebaseFirestore.instance.collection('notification').add(map);
  //    var sec_token=await FirebaseFirestore.instance.collection("user").doc(uid).get();
  //    AccessTokenFirebase accessTokenFirebase = AccessTokenFirebase();
  //    String token = await accessTokenFirebase.getAccessToken();
  //    Map<String, String> headers = {
  //      HttpHeaders.contentTypeHeader: 'application/json',
  //      HttpHeaders.authorizationHeader: 'Bearer ${token}'
  //    };
  //    var body=
  //    {
  //      "message":{
  //        "notification": {
  //          "title": "ALERT🚨",
  //          "body": "Night Watch Security has just patrolled your property.",
  //          "image": "${image.value}",
  //        },
  //
  //        "android": {
  //          "notification": {
  //            "sound": "default",
  //            "channel_id": "nightwatch"
  //          }
  //        },
  //        "data":{
  //          "type":"alert",
  //          "title": "ALERT🚨",
  //          "body": "Night Watch Security has just patrolled your property.",
  //          "image": "${image.value}",
  //          "securityId":"",
  //          "securityName":"",
  //          "securityImage":"",
  //          "userImage":"",
  //          "userName":"",
  //          "userId":"",
  //          "uid":uid
  //        },
  //        "apns": {
  //          "payload": {
  //            "aps": {
  //              "sound": "default",
  //              'badge':1,
  //              "alert":{
  //                "title": "ALERT🚨",
  //                "body": "Night Watch Security has just patrolled your property.",
  //                "image": "${image.value}",
  //              }
  //            }
  //          },
  //          "headers": {
  //            "apns-priority": "5"
  //          },
  //        },
  //        "token": "${sec_token.data()!['token']}"
  //      }
  //    };
  //
  //  http.post(Uri.parse(sendNotificationUrl),headers: headers,body: jsonEncode(body));
  //
  //  }
  // }

  void listenUser() {
    firebaseFirestore.collection("security").doc(firebaseAuth.currentUser?.uid).snapshots().listen((onData){
      if(onData.exists){

      }else{
        showAppLockFreezeDialog(1);
      }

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
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              "Alert!".apply(
                  fontWeight: FontWeight.bold,
                  spacing: -1.5,
                  color: AppColor.primaryColor,
                  fontSize: 18),
              Utils.height(15),
              "*Please note that your account has been ${from==1?"deleted":"freeze"}. Please contact support.".apply(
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
                        Get.offAll(()=>const LoginView());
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










}
