import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';

import '../../utils/utils.dart';
class ProfileShimmer extends StatelessWidget {
  const ProfileShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Shimmer.fromColors(child: Container(
          height: 80.h,
          width: 80.h,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFFF0F0F0).withOpacity(0.5),
          ),
        ),
            baseColor: Color(0xFFF0F0F0).withOpacity(0.5),
            highlightColor: Colors.grey[500]!
        ),
        Utils.width(15.w),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Shimmer.fromColors(child: Container(
                height: 18.h,
                width: ScreenUtil().screenWidth*0.7,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Color(0xFFF0F0F0).withOpacity(0.5),
                ),
              ),
                  baseColor: Color(0xFFF0F0F0).withOpacity(0.5),
                  highlightColor: Colors.grey[500]!
              ),
              Utils.height(0.h),
              Shimmer.fromColors(child: Container(
                height: 12.h,
                width: ScreenUtil().screenWidth*0.7,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Color(0xFFF0F0F0).withOpacity(0.5),
                ),
              ),
                  baseColor: Color(0xFFF0F0F0).withOpacity(0.5),
                  highlightColor: Colors.grey[500]!
              ),

            ],
          ),
        )
      ],
    );
  }
}
