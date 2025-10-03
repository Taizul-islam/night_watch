import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:nightwatchadmin/res/assets/image_assets.dart';
import 'package:nightwatchadmin/res/colors/app_color.dart';
import 'package:nightwatchadmin/utils/extensions.dart';

import '../utils/utils.dart';
import '../view_models/services/splash_services.dart';


class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {

  SplashServices splashScreen = SplashServices();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    splashScreen.isLogin();

  }

  @override
  Widget build(BuildContext context) {
    return  AnnotatedRegion(
      value: const SystemUiOverlayStyle(
        systemNavigationBarColor: AppColor.whiteColor,
        statusBarColor: AppColor.whiteColor
      ),
      child: Scaffold(
        backgroundColor: AppColor.whiteColor,
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Center(child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset("assets/images/logo.png",width: ScreenUtil().screenWidth*0.6,),
              "Armed Neighbourhood Security and First Aid Patrol".apply(fontSize: getDeviceType()=="ipad"?25:20,fontWeight: FontWeight.bold,color: Colors.black,textAlign: TextAlign.center)
            ],
          )),
        ),
      ),
    );
  }
}
