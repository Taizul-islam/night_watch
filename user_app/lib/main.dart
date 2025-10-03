import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:nightwatch/res/getx_loclization/languages.dart';
import 'package:nightwatch/res/routes/routes.dart';



void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge,overlays: [SystemUiOverlay.top]);
  await Firebase.initializeApp(
    options: Platform.isAndroid?const FirebaseOptions(
      apiKey: "AIzaSyDCodpTnR8VJMsXpkGJFKHhn-QOcQcyaZQ",
      appId: "1:175126251855:android:6584d8755d72a957ba5d3a",
      messagingSenderId: "175126251855",
      projectId: "night-watch-app-1d9bd",
      storageBucket:"night-watch-app-1d9bd.firebasestorage.app"
    ):const FirebaseOptions(
      apiKey: "AIzaSyBRl7NaCK7mbFCv9gGGAOe5vs8LRUjeRbc",
      appId: "1:175126251855:ios:7e93985aeff5a48aba5d3a",
      messagingSenderId: "175126251855",
      projectId: "night-watch-app-1d9bd",
        storageBucket:"night-watch-app-1d9bd.firebasestorage.app"
    ),
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      minTextAdapt: true,
      designSize: const Size(375, 812),
      splitScreenMode: false,
      child: GetMaterialApp(
        title: 'Night Watch Responders',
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
        getPages: AppRoutes.appRoutes(),
      ),
    );
  }
}

