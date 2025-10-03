import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nightwatch/res/colors/app_color.dart';
import 'package:nightwatch/res/routes/routes.dart';

import '../../../res/assets/image_assets.dart';
import '../../../res/routes/routes_name.dart';

class IntroController extends GetxController{
  var controller = PageController();
  var currentPage = 0.obs;
  var selectedButton=1.obs;

  var imageList=[
    //ImageAssets.intro1Image,
    ImageAssets.intro2Image,
    //ImageAssets.intro3Image,
  ];
  var titleList=[
    //"Night Watch Responders",
    "Night Watch Responders App",
    //"Night Watch Responders Service",
  ];
  var subtitleList=[
   // "We are a tech based company creating a faster, more efficient way of locating and catering to our members during emergency situations. At the touch of a button, our members will have armed guards who are trained in first aid, which will arrive in minutes, possibly seconds.",
    "One button emergency and locating service.\n\nDesignated Patrol Units in selected neighbourhoods.\n\nArmed Guards and First Aid Responders at the touch of a button.\n\nAutomatic Notifications when a patrol unit has driven by your home.\n\nLive chat with Patrol units, Management and community members.",
    //"When you are sleeping, we are awake.\nPatrolling your neighbourhood and all that's at stake.\nIf you're in trouble, just press that button.\nLook out your window cause Night Watch is coming",
  ];

  AnimatedContainer buildDots({int? index}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(
          Radius.circular(5),
        ),
        color: currentPage.value == index ? AppColor.primaryColor:const Color(0xFFD9D9D9),
      ),
      margin: const EdgeInsets.only(right: 6),
      height: 10,
      curve: Curves.easeIn,
      width: 34,
    );
  }

  setPagePage(int index){
    currentPage.value=index;
    update();
  }
  setIncrement(){
    currentPage.value++;
    update();
  }
  handleSelectedButton(int value){
    selectedButton.value=value;
    update();
    Future.delayed(Duration(milliseconds: 100)).then((onValue){
      if(value==1){
        Get.toNamed(RouteName.loginView);
      }else{
        Get.toNamed(RouteName.registerView);
      }
    });



  }
  
}