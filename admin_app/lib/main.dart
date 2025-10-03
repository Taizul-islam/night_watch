import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:nightwatchadmin/res/getx_loclization/languages.dart';
import 'package:nightwatchadmin/utils/notification_api.dart';
import 'package:nightwatchadmin/view/splash_screen.dart';




void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge,overlays: [SystemUiOverlay.top]);

  await Firebase.initializeApp(
    options: Platform.isAndroid?const FirebaseOptions(
        apiKey: "AIzaSyDSYsGvo4InEV3r6_ZiCtOXkHRy094dLmQ",
        appId: "1:175126251855:android:332526ead2664edcba5d3a",
        messagingSenderId: "175126251855",
        projectId: "night-watch-app-1d9bd",
        storageBucket:"night-watch-app-1d9bd.firebasestorage.app"
    ):const FirebaseOptions(
      apiKey: "AIzaSyBxnzUQ7EC5QMSzvuIB7v-8WGQEupDnVuo",
      appId: "1:175126251855:ios:e1910bd5ed5506a0ba5d3a",
      messagingSenderId: "175126251855",
      projectId: "night-watch-app-1d9bd",
      storageBucket: "night-watch-app-1d9bd.firebasestorage.app",
    ),
  );
  NotificationAPI.init();
  NotificationAPI.firebaseMessagingInit();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      minTextAdapt: true,
      designSize: const Size(375, 812),
      splitScreenMode: false,
      child: GetMaterialApp(
        title: 'Night Watch Admin',
        debugShowCheckedModeBanner: false,
        translations: Languages(),
        locale: const Locale('en' ,'US'),
        fallbackLocale: const Locale('en' ,'US'),
        theme: ThemeData(
          primarySwatch: Colors.blue,
        ),
        builder: (context, widget) {
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.0)),
            child: widget!,
          );
        },
        home: const SplashScreen(),
      ),
    );
  }
}

