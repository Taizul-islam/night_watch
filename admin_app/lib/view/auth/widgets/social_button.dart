
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:nightwatchadmin/utils/extensions.dart';

import '../../../res/colors/app_color.dart';
import '../../../utils/utils.dart';

class SocialButton extends StatelessWidget {
  final String iconName;
  final String name;
  final bool loading;
  const SocialButton({super.key,required this.name,required this.iconName,required this.loading});

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      padding: EdgeInsets.symmetric(vertical: 8.h),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15.r),
          border: Border.all(color: AppColor.dark7Color,width: 0.5)
      ),
      child:loading?SizedBox(height: 25,width: 25,child: CircularProgressIndicator(),): Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(iconName),
          Utils.width(10.w),
          name.apply(fontWeight: FontWeight.w400,
              color: AppColor.dark7Color, fontSize: 12.sp)
        ],
      ),
    );
  }
}
