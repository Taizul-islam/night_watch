

import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../res/colors/app_color.dart';
const sendNotificationUrl = "https://fcm.googleapis.com/v1/projects/night-watch-app-1d9bd/messages:send";
const themeColor1=  Color(0xff3d2f90);
const themeColor2=Color(0xffe11f7b);

getAgoTimeFCM(int createdAt) {
  DateTime tempDate = Timestamp.fromMillisecondsSinceEpoch(createdAt).toDate();
  return timeago.format(tempDate,locale: "en_short");
}
class Utils {


    static void fieldFocusChange(BuildContext context , FocusNode current , FocusNode  nextFocus ){
      current.unfocus();
      FocusScope.of(context).requestFocus(nextFocus);
    }


    static toastMessage(String message){
      Fluttertoast.showToast(
          msg: message ,
        backgroundColor: AppColor.blackColor ,
        textColor: AppColor.whiteColor,
        gravity: ToastGravity.BOTTOM,
        toastLength: Toast.LENGTH_LONG,


      );
    }

    static width(double width){
      return SizedBox(width: width,);
    }

    static height(double height){
      return SizedBox(height: height,);
    }


    static toastMessageCenter(String message){
      Fluttertoast.showToast(
        msg: message ,
        backgroundColor: AppColor.blackColor ,
        gravity: ToastGravity.CENTER,
        toastLength: Toast.LENGTH_LONG,
        textColor: AppColor.whiteColor,
      );
    }

    static snackBar(String title, String message){
      Get.snackbar(
          title,
          message ,
        snackPosition: SnackPosition.TOP
      );
    }
    static Future<bool> checkPermissionForAndroid13andUpper() async {
      Map<Permission, PermissionStatus> statues = await [
        Permission.photos
      ].request();
      PermissionStatus? statusPhotos = statues[Permission.photos];
      bool isGranted = statusPhotos == PermissionStatus.granted;
      if (isGranted) {
        return true;
      }
      bool isPermanentlyDenied = statusPhotos == PermissionStatus.permanentlyDenied;
      if (isPermanentlyDenied) {
        return false;
      }{
        return true;
      }
    }
    static Future<bool> checkPermissionBellow13() async {
      Map<Permission, PermissionStatus> statues = await [
        Permission.storage,
        Permission.photos
      ].request();
      PermissionStatus? statusStorage = statues[Permission.storage];
      PermissionStatus? statusPhotos = statues[Permission.photos];
      bool isGranted =
          statusStorage == PermissionStatus.granted &&
              statusPhotos == PermissionStatus.granted;
      if (isGranted) {
        return true;
      }
      bool isPermanentlyDenied =

          statusStorage == PermissionStatus.permanentlyDenied ||
              statusPhotos == PermissionStatus.permanentlyDenied;
      if (isPermanentlyDenied) {
        return false;
      }{
        return true;
      }
    }

}



showCircle(BuildContext context){
  AlertDialog alert = AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
      insetPadding: EdgeInsets.zero,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      content: Container(
          height: 70,
          width: 70,
          alignment: Alignment.center,
          decoration:
          const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
          child: SizedBox(
              height: 60,
              width: 60,
              child: CircularProgressIndicator())));
  showDialog(
    barrierDismissible: false,
    useRootNavigator: true,
    context: context,
    builder: (BuildContext context) {
      return alert;
    },
  );
}

String getDeviceType() {
  final data = ScreenUtil().screenWidth;
  return data<600?"phone":"ipad";
}