import 'package:any_link_preview/any_link_preview.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:detectable_text_field/detector/sample_regular_expressions.dart';
import 'package:detectable_text_field/widgets/detectable_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nightwatchadmin/utils/extensions.dart';
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../utils/dot_group_action.dart';
import '../../utils/utils.dart';

class MineWidget extends StatelessWidget {
  final DocumentSnapshot dataModel;
  final int from;
  const MineWidget({super.key,required this.dataModel,required this.from});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Flexible(
                  child: Container(
                    margin: EdgeInsets.only(right: 5),
                    padding: const EdgeInsets.only(left: 12,right: 5,bottom: 12,top: 12),
                    decoration: BoxDecoration(
                        borderRadius: const BorderRadius.only(topLeft: Radius.circular(12),topRight: Radius.circular(0),bottomLeft: Radius.circular(12),bottomRight: Radius.circular(12)),
                        color:  Color(0xFF0243e6).withOpacity(0.8)),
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
                                  //link: "https://www.applegadgetsbd.com/product/pixel-7-pro",
                                  displayDirection: UIDirection.uiDirectionVertical,
                                  bodyMaxLines: 5,
                                  backgroundColor:  Colors.white,
                                  bodyTextOverflow: TextOverflow.ellipsis,
                                  titleStyle: GoogleFonts.openSans(textStyle:TextStyle(fontWeight: FontWeight.w600,
                                      color: Color(0xFF292929),
                                      fontSize: getDeviceType() == "ipad"?18:14)),
                                  bodyStyle: GoogleFonts.openSans(textStyle:TextStyle(fontWeight: FontWeight.w600,
                                      color:  Color(0xFF292929),
                                      fontSize: getDeviceType() == "ipad"?17:12)),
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
                                    fit: BoxFit.fill,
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
                                  color:  Colors.white,
                                  fontSize: getDeviceType() == "ipad"?16:11),
                              SizedBox(
                                height: 20,
                                width: 20,
                                child: IconButton(onPressed: (){
                                  DotActionTradingUtil( context: context,doc: dataModel).showBottomSheet();
                                }, icon: SvgPicture.asset(
                                  "assets/icons/menu-dots-vertical.svg",
                                  height: 10,
                                  colorFilter: ColorFilter.mode(Colors.white, BlendMode.srcIn),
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
          ),
          Utils.width(6),
          ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: CachedNetworkImage(
              height: 42,
              width: 42,
              fit: BoxFit.fill,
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

        ],
      ),
    );
  }
}