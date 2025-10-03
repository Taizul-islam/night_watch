import 'dart:convert';
import 'dart:io';



import 'package:firebase_auth/firebase_auth.dart';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';



import 'dart:developer';
import 'package:http/http.dart' as http;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:nightwatchadmin/utils/utils.dart';
import 'package:nightwatchadmin/view/auth/login_view.dart';
import 'package:path_provider/path_provider.dart';

import '../view/admin/support/support_page.dart';
import '../view/chat/chat_screen.dart';
import '../view/chat/chat_with_admin_view.dart';
import '../view_models/controller/main/main_view_controller.dart';



Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

class NotificationAPI {
  static FirebaseMessaging firebaseMessaging = FirebaseMessaging.instance;
  static final _notifications = FlutterLocalNotificationsPlugin();
  static DarwinInitializationSettings initializationSettingsDarwin =
  const DarwinInitializationSettings();
  static DarwinNotificationDetails darwinNotificationDetails =
  const DarwinNotificationDetails(
      interruptionLevel: InterruptionLevel.timeSensitive);

  static Future showSimpleNotification(
      {int id = 0, String? title, String? body, String? image}) async {
    _notifications.show(id, title, body, await _notificationDetails(image,body!),
        payload: "");
  }

  static Future _notificationDetails(String? url,String txt) async {
    final String largeIconPath =
    await _downloadAndSaveFile(url??"", 'largeIcon');
    BigTextStyleInformation bigTextStyleInformation =
    BigTextStyleInformation(
      '$txt',
      htmlFormatBigText: false,
      htmlFormatContentTitle: false,
      htmlFormatSummaryText: false,
    );

    final AndroidNotificationDetails androidNotificationDetails = AndroidNotificationDetails(
        "nightwatch", "Notification",
        channelDescription: 'nightwatch',
        priority: Priority.max,
        channelShowBadge: true,
        playSound: true,
        largeIcon: FilePathAndroidBitmap(largeIconPath),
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

    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'nightwatch', // id
      'Wave messages and updates', // title
      description: 'Primary channel for notifications and messages in wave app',
      importance: Importance.max,
    );

    // channel for custom sound
    const AndroidNotificationChannel channelAudio = AndroidNotificationChannel(
      'nightwatch_sound', // id
      'Wave messages and updates on priority', // title
      description: 'Primary channel for notifications and messages in wave app',
      sound: RawResourceAndroidNotificationSound('alert'),
      importance: Importance.max,
    );


    // if you use flutter_local_notification

    await _notifications
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    await _notifications
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channelAudio);
  }

  static Future cancelNotification() async {
    await _notifications.cancel(1);
  }

  static Future _notificationDetailsForSound(String url,String txt) async {

    final String largeIconPath =
    await _downloadAndSaveFile(url, 'largeIcon');
    BigTextStyleInformation bigTextStyleInformation =
    BigTextStyleInformation(
      '$txt',
      htmlFormatBigText: false,
      htmlFormatContentTitle: false,
      htmlFormatSummaryText: false,
    );

    final AndroidNotificationDetails androidNotificationDetails = AndroidNotificationDetails(
        "nightwatch_sound", "Notification",
        channelDescription: 'nightwatch_sound fgf',
        priority: Priority.max,
        channelShowBadge: true,
        sound: const RawResourceAndroidNotificationSound("alert"),
        largeIcon: FilePathAndroidBitmap(largeIconPath),

        styleInformation: bigTextStyleInformation);

    var iOSPlatformChannelSpecifics = const DarwinNotificationDetails(
      sound: 'alert.caf',
    );


    return NotificationDetails(android: androidNotificationDetails,iOS: iOSPlatformChannelSpecifics);

  }

  static firebaseMessagingInit() async {
   await firebaseMessaging.requestPermission();
   FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
   FirebaseMessaging.instance.getInitialMessage().then((event) {
      if (event != null) {
        openAppPage(event);
      }
    });


    FirebaseMessaging.onMessage.listen((event) async {
      log("message notification ${event.data} }");
      if (event.data.isNotEmpty) {
        if(event.data['type']=="alert_request"){
          log("message hit this portion");
          _notifications.show(0, event.data['title'], event.data['body'], await _notificationDetailsForSound(event.data['image'],event.data['body']), payload: "");
        }
        else if(event.data['type']=="community_message"){

        }
        else{
          showSimpleNotification(title: event.data['title'],body: event.data['body'],image: event.data['image']);
        }

      }

    });

    FirebaseMessaging.onMessageOpenedApp.listen((event) {

      openAppPage(event);


    });
  }

  static void openAppPage(RemoteMessage event) async{
    final controller=Get.put(MainViewController());
    // try{
    //   int number= await FlutterDynamicIcon.getApplicationIconBadgeNumber();
    //   await FlutterDynamicIcon.setApplicationIconBadgeNumber(number!=0?number-1:0);
    // }catch(e){
    //   log("message platform not support");
    // }

    var type=event.data['type'];

    if(type=="payment_request"){
      controller.selectTab("page2", 1,2);
    }
    else if(type=="community_message"){
      controller.selectTab("page4", 3, 1,);
    }
    else if(type=="chat_assistant"){
      Get.to(ChatWithAdminView(uid: event.data['userId'], token: "",));
    }
    else if(type=="support"){
      Get.to(const AllFeedbackPage())!.then((onValue){
      });
    }
    else if(type=="alert_request"){
      controller.selectTab("page2", 1,2);
    }
    else if(type=="chat"){
      Get.to(ChatScreen(
        securityId: event.data['securityId'],
        call: "sec",
        userId: event.data['userId'],
        userName: event.data['userName'],
        userImage: event.data['userImage'],
      ));
    }
    else if (type ==
        "admin_login") {
      await FirebaseAuth.instance.signOut();
      Get.offAll(LoginView(),
          transition: Transition.fade);
    }
    else if(type=="admin"){
      Utils.snackBar("Message", "This message was from admin to you");
    }
    else  if(type=="community"){
      controller.selectTab("page4", 3,1);
    }
  }



}
