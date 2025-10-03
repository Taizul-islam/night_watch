import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:nightwatch/res/colors/app_color.dart';
import 'package:nightwatch/utils/extensions.dart';
import 'package:nightwatch/utils/utils.dart';
import 'package:nightwatch/view/widget/common_button.dart';

import '../../res/routes/routes_name.dart';
import '../../utils/notification_api.dart';
import '../../view_models/controller/intro/intro_controller.dart';


class IntroView extends StatefulWidget {
  const IntroView({super.key});

  @override
  State<IntroView> createState() => _IntroViewState();
}

class _IntroViewState extends State<IntroView> {
  final controller=Get.put(IntroController());
  @override
  void initState() {
    NotificationAPI.init();
    NotificationAPI.firebaseMessagingInit();
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion(
      value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarBrightness: Brightness.light,
          statusBarIconBrightness: Brightness.dark,
          systemNavigationBarColor: Color(0xFFF0F9FF)
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF0F9FF),
        body: Column(
          children: [
            Expanded(child: PageView.builder(
                controller: controller.controller,
                onPageChanged: (val){
                  controller.setPagePage(val);
                },
                itemCount: controller.imageList.length,
                itemBuilder: (context,index){
                  return SafeArea(
                    child: Center(
                      child: SingleChildScrollView(
                        child: Padding(
                          padding:  EdgeInsets.symmetric(horizontal: 24),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              //SizedBox(height: MediaQuery.of(context).viewPadding.top+10),
                              Image.asset(controller.imageList[index],height: ScreenUtil().screenHeight*0.22,fit: BoxFit.cover,),
                              SizedBox(height: 24.h,),
                              controller.titleList[index].apply(fontWeight: FontWeight.w700, color: Colors.black, fontSize: getDeviceType()=="ipad"?45:20,textAlign: TextAlign.center),
                              SizedBox(height: 24.h,),
                              controller.subtitleList[index].apply(fontWeight: FontWeight.w400, color: Colors.black, fontSize: getDeviceType()=="ipad"?22:9,textAlign: TextAlign.justify),
                      
                      
                      
                      
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),),
            // SizedBox(height: 20.h,),
            // GetBuilder<IntroController>(builder: (control){
            //   return Row(
            //     mainAxisAlignment: MainAxisAlignment.center,
            //     children: List.generate(
            //       controller.imageList.length,
            //           (int index) => controller.buildDots(index: index),
            //     ),
            //   );
            // }),
            
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Row(
                children: [
                  Expanded(child: GetBuilder<IntroController>(
                    builder: (control) {
                      return CommonButton(onPressed: () {
                        control.handleSelectedButton(1);

                      }, loading: false,
                        btnName: 'Login',
                        btnColor: control.selectedButton.value==1?AppColor.primaryColor:Colors.transparent,
                        elevation: 10,
                        txtColor: control.selectedButton.value==1?Colors.white:Colors.black,

                      );
                    }
                  )),
                  Expanded(child: GetBuilder<IntroController>(
                    builder: (control) {
                      return CommonButton(onPressed: () {
                        control.handleSelectedButton(2);
                      }, loading: false,
                        btnName: 'Register',
                        btnColor: control.selectedButton.value==2?AppColor.primaryColor:Colors.transparent,
                        elevation: 10,
                        txtColor: control.selectedButton.value==2?Colors.white:Colors.black,

                      );
                    }
                  )),
                ],
              ),
            ),
            SizedBox(height: 40.h,),
          ],
        ),
      ),
    );
  }
}
