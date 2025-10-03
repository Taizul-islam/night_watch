import 'dart:developer';

import 'package:any_link_preview/any_link_preview.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:detectable_text_field/detector/sample_regular_expressions.dart';
import 'package:detectable_text_field/widgets/detectable_text.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nightwatch/res/colors/app_color.dart';
import 'package:nightwatch/utils/extensions.dart';
import 'package:nightwatch/utils/utils.dart';
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../utils/dot_group_action.dart';


class OtherWidget extends StatelessWidget {
  final DocumentSnapshot dataModel;
  final int index;
  final int from;
  const OtherWidget({super.key,required this.dataModel,required this.index,required this.from});

  @override
  Widget build(BuildContext context) {

    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
     // mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: CachedNetworkImage(
            height: 42,
            width: 42,
            fit: BoxFit.cover,
            imageUrl:  "${dataModel['from_image']}",
            placeholder: (context, url) => Shimmer.fromColors(child: Container(
              height: 42,
              width: 42,
              decoration: BoxDecoration(
                color: Color(0xFFF0F0F0).withOpacity(0.5),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
                baseColor: Color(0xFFF0F0F0).withOpacity(0.5),
                highlightColor: Colors.grey[500]!
            ),
            errorWidget: (context, url, error) =>
                Image.asset("assets/images/avater.png"),
          ),
        ),
        Utils.width(15),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [

                  (dataModel['from_name']).toString().apply(
                      fontWeight: FontWeight.w600,
                      spacing: -1,
                      color:  AppColor.primaryColor,
                      fontSize: 15),
                  Utils.width(6),
                  // Padding(
                  //   padding: const EdgeInsets.only(top: 3),
                  //   child: SvgPicture.asset(
                  //    "assets/icons/check.svg",
                  //     width: 12,
                  //
                  //     height: dataModel.user?.userTypeId==3?12:0,
                  //   ),
                  // ),
          
                ],
              ),
              Utils.height(7),

              Flexible(
                child: Container(
                  padding: EdgeInsets.only(left: 13,right: 5,bottom: 13,top: 13),
                  margin: EdgeInsets.only(right: 0),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.only(topLeft: Radius.circular(0),topRight: Radius.circular(12),bottomLeft: Radius.circular(12),bottomRight: Radius.circular(12)),
                      color: Colors.white),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Flexible(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            dataModel['link'].isNotEmpty?Padding(
                              padding: const EdgeInsets.only(left: 0,top: 8,right: 0,bottom: 8),
                              child: AnyLinkPreview(
                                link: dataModel['link'],
                                displayDirection: UIDirection.uiDirectionVertical,
                                bodyMaxLines: 5,
                                backgroundColor:  Colors.white,
                                bodyTextOverflow: TextOverflow.ellipsis,
                                titleStyle: GoogleFonts.openSans(textStyle:TextStyle(fontWeight: FontWeight.w600, color:  Color(0xFF292929),
                                    fontSize: 14)),
                                bodyStyle: GoogleFonts.openSans(textStyle:TextStyle(fontWeight: FontWeight.w600,
                                    color:  Color(0xFF292929),
                                    fontSize: 12)),
                              ),
                            ):SizedBox(),

                            DetectableText(
                              text: "${dataModel['message']}",
                              detectionRegExp: detectionRegExp()??RegExp(""),
                              detectedStyle:GoogleFonts.openSans(textStyle: TextStyle(
                                color:  Colors.blue,
                                fontWeight: FontWeight.w600,
                                fontSize: 14.sp,
                              )),
                              moreStyle: GoogleFonts.openSans(textStyle: TextStyle(
                                color:  Colors.teal,
                                fontWeight: FontWeight.w600,
                                fontSize:  getDeviceType()=="ipad"?18:15.sp,
                              )),
                              lessStyle: GoogleFonts.openSans(textStyle: TextStyle(
                                color:  Colors.teal,
                                fontWeight: FontWeight.w600,
                                fontSize:  getDeviceType()=="ipad"?18:15.sp,
                              )),
                              basicStyle:GoogleFonts.openSans(textStyle: TextStyle(
                                color:  Color(0xFF292929),
                                fontWeight: FontWeight.w600,
                                fontSize:  getDeviceType()=="ipad"?18:15.sp,
                              )),
                              onTap: (tappedText){
                                try {
                                  launchUrl(Uri.parse(tappedText));
                                }catch(e){

                                }
                              },
                            ),
                            dataModel['file'].toString().isEmpty?SizedBox.shrink():
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: CachedNetworkImage(
                                  fit: BoxFit.cover,
                                  imageUrl:  "${dataModel['file']}",
                                  placeholder: (context, url) => Shimmer.fromColors(child: Container(
                                    height: 100,
                                    width: ScreenUtil().screenWidth,
                                    decoration: BoxDecoration(
                                      color: Color(0xFFF0F0F0).withOpacity(0.5),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                      baseColor: Color(0xFFF0F0F0).withOpacity(0.5),
                                      highlightColor: Colors.grey[500]!
                                  ),
                                  errorWidget: (context, url, error) =>
                                  const Icon(Icons.error),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Utils.width(15),
                      Padding(
                        padding: const EdgeInsets.only(top: 2.5),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [

                            "${getAgoTimeFCM(dataModel['timestamp']).toString().trim()}".apply(
                                fontWeight: FontWeight.w500,
                                color:const Color(0xFF777777),
                                fontSize: 11),
                            SizedBox(
                              height: 20,
                              width: 20,
                              child: IconButton(onPressed: (){
                                DotActionTradingUtil(doc: dataModel, from: from).showBottomSheet();
                              }, icon: SvgPicture.asset(
                                "assets/icons/menu-dots-vertical.svg",
                                height: 10,
                                colorFilter: ColorFilter.mode(
                                   Color(0xFF1c1c1c), BlendMode.srcIn),
                              ),
                                padding: EdgeInsets.zero,),
                            )


                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ],
          ),
        )
      ],
    );
  }
}
