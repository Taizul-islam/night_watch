
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_dynamic_icon_plus/flutter_dynamic_icon_plus.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';



import 'dart:developer';
import 'package:http/http.dart' as http;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:nightwatch/utils/utils.dart';
import 'package:nightwatch/view/intro/intro_view.dart';
import 'package:nightwatch/view/main/main_view.dart';
import 'package:nightwatch/view/splash_screen.dart';
import 'package:nightwatch/view_models/controller/main/main_view_controller.dart';
import 'package:path_provider/path_provider.dart';

import '../view/chat/chat_screen.dart';
import '../view/chat/chat_with_admin_view.dart';
import '../view/map/directional_map.dart';


@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

class NotificationAPI {
  static FirebaseMessaging firebaseMessaging = FirebaseMessaging.instance;
  static final _notifications = FlutterLocalNotificationsPlugin();
  static DarwinInitializationSettings initializationSettingsDarwin =
  const DarwinInitializationSettings(requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true);
  static DarwinNotificationDetails darwinNotificationDetails =
  const DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      interruptionLevel: InterruptionLevel.timeSensitive);

  static Future showSimpleNotification(
      {int id = 0, String? title, String? body, String? payload}) async {
    _notifications.show(id, title, body, await _notificationDetails(body!),
        payload: payload);
  }

  static Future _notificationDetails(String txt) async {


    BigTextStyleInformation bigTextStyleInformation =
    BigTextStyleInformation(
      '$txt',
      htmlFormatBigText: false,
      htmlFormatContentTitle: false,
      htmlFormatSummaryText: false,
    );

    final AndroidNotificationDetails androidNotificationDetails = AndroidNotificationDetails(
        "night", "Notification",
        channelDescription: 'night',
        priority: Priority.max,
        importance: Importance.high,
        channelShowBadge: false,

        styleInformation: bigTextStyleInformation);


    return NotificationDetails(android: androidNotificationDetails,iOS: darwinNotificationDetails);

  }
 static Future<String> _downloadAndSaveFile(String url, String fileName) async {
    if(url.isEmpty){
      return "";
    }
    final Directory directory = await getApplicationDocumentsDirectory();
    final String filePath = '${directory.path}/$fileName';
    final http.Response response = await http.get(Uri.parse(url));
    final File file = File(filePath);
    await file.writeAsBytes(response.bodyBytes);
    return filePath;
  }

  static Future init({bool initScheduled = false}) async {
    const android =
    AndroidInitializationSettings("@mipmap/ic_launcher");
    final setting = InitializationSettings(
        android: android, iOS: initializationSettingsDarwin);
    await _notifications.initialize(setting,
        onDidReceiveNotificationResponse: (payload) {});
  }

  static Future cancelNotification() async {
    await _notifications.cancel(1);
  }

  static firebaseMessagingInit() async {
   await firebaseMessaging.requestPermission(
     alert: true,
     announcement: true,
     badge: true,
     carPlay: false,
     criticalAlert: false,
     provisional: false,
     sound: true,
   );
   await firebaseMessaging.setForegroundNotificationPresentationOptions(
     alert: true,
     badge: true,
     sound: true,
   );
   FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
   FirebaseMessaging.instance.getInitialMessage().then((event) {
      if (event != null) {
        openAppPage(event);
      }
    });


    FirebaseMessaging.onMessage.listen((event) {
      log("message notification ${event.data} }");
      if (event.data.isNotEmpty) {
        final control=Get.put(MainViewController());
        if(event.data['type']=="community_message"&&control.currentPage.value=="page4"){

        }else{
          showSimpleNotification(title: event.data['title'],body: event.data['body']);
        }

      }

    });

    FirebaseMessaging.onMessageOpenedApp.listen((event) {
      if(FirebaseAuth.instance.currentUser==null){
        Get.to(const SplashScreen());
      }else{
        openAppPage(event);
      }
    });
  }

  static void openAppPage(RemoteMessage event) async{
    final controller=Get.put(MainViewController());
    try{
      int number= await FlutterDynamicIconPlus.applicationIconBadgeNumber;
      if(Platform.isAndroid){
        await FlutterDynamicIconPlus.setApplicationIconBadgeNumber(number!=0?number-1:0);
      }else{
        await FlutterDynamicIconPlus.setApplicationIconBadgeNumber(number!=0?number-1:0);
      }

    }catch(e){
      log("message platform not support");
    }
    var type=event.data['type'];
    if (type ==
        "admin") {
      Utils.snackBar("Message",
          "This message was from admin to you");
    }
    else if(type=="community_message"){
      controller.selectTab("page4", 3, 1, 0);
    }
    else if (type ==
        "community") {
      controller.selectTab("page4", 3, 1, 0);
    } else if (type ==
        "admin_login") {
      await FirebaseAuth.instance.signOut();
      Get.offAll(IntroView(),
          transition: Transition.fade);
    } else if (type ==
        "notice") {
      controller.selectTab("page5", 4, 1, 0);
    } else if (type ==
        "complete") {
      controller.selectTab("page3", 2, 2, 2);
    } else if (type ==
        "chat") {
      Get.to(ChatScreen(
          securityId: event.data['securityId'],
          call: "user",
          securityImage: event.data['securityImage'],
          securityName: event.data['securityName']
      ));
    } else if (type ==
        "alert_accept") {
      controller.selectTab("page3", 2, 2, 1);
      Get.to(DirectionalMap(
          userImage: "",
          userName: "",
          docID: ""));
    } else if (type ==
        "payment_request") {
      await FirebaseAuth.instance.signOut();
      Get.offAll(IntroView(),
          transition: Transition.fade);
    } else if (type ==
        "chat_assistant") {
      Get.to(ChatWithAdminView(),
          transition: Transition.rightToLeft);
    } else if (type ==
        "alert") {
      controller.selectTab("page3", 2, 2, 1);
    }
    else if (type ==
        "back_deleted_home") {
      Get.to(MainView(),transition: Transition.fade);
    }
  }





}
