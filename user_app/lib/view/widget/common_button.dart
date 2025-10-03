
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nightwatch/utils/extensions.dart';
import 'package:nightwatch/utils/utils.dart';

import '../../res/colors/app_color.dart';

class CommonButton extends StatelessWidget {
  final bool loading;
  final Function()? onPressed;
  final String btnName;
  final Color btnColor;
  final double elevation;
  final Color txtColor;

  const CommonButton({super.key,required this.onPressed,required this.loading,required this.btnName,required this.btnColor,required this.elevation,
  required this.txtColor});

  @override
  Widget build(BuildContext context) {
    return  ElevatedButton(
        style: ElevatedButton.styleFrom(
            backgroundColor: btnColor,
            elevation: 0,
            minimumSize: Size(ScreenUtil().screenWidth, 49),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8)
            )
        ),
        onPressed: onPressed,
        child: loading?const SizedBox(height: 25,width: 25,child: CircularProgressIndicator(color: Colors.white,),):btnName.apply(
            fontWeight: FontWeight.w600,
            color: txtColor,
            fontSize: getDeviceType()=="ipad"?20:15
        ));
  }
}

