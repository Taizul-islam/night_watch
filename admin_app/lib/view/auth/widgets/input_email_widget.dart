

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../res/colors/app_color.dart';
import '../../../utils/utils.dart';
import '../../../view_models/controller/login/login_view_model.dart';

class InputEmailWidget extends StatelessWidget {
   final TextEditingController controller;
   final Widget suffixIcon;
   final Function(String)? onChanged;
   final String hint;
   final String label;
   final TextInputType textInputType;
   final bool? enabled;
   final bool readOnly;
   const InputEmailWidget({super.key,required this.controller,required this.suffixIcon,required this.onChanged,
   required this.label,required this.hint,required this.textInputType,this.enabled,required this.readOnly});



  @override
  Widget build(BuildContext context) {
    return  TextFormField(
      controller: controller,
      keyboardType: textInputType,
      enabled: enabled,
      readOnly: readOnly,
      style: GoogleFonts.plusJakartaSans(textStyle: TextStyle(
        color: AppColor.blackColor,
        fontWeight: FontWeight.w400,
        fontSize: getDeviceType()=="ipad"?15:12,
      ),),
      onChanged: onChanged,
      decoration: InputDecoration(
          labelText: label,
          floatingLabelStyle: GoogleFonts.plusJakartaSans(textStyle: TextStyle(
            color: AppColor.blackColor,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),),
          labelStyle: GoogleFonts.plusJakartaSans(textStyle: TextStyle(
            color: AppColor.blackColor,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),),
          hintStyle: GoogleFonts.plusJakartaSans(textStyle: TextStyle(
            color: AppColor.blackColor,
            fontWeight: FontWeight.w400,
            fontSize: getDeviceType()=="ipad"?15:12,
          ),),
          hintText: hint,
          floatingLabelBehavior: FloatingLabelBehavior.always,
          contentPadding: EdgeInsets.symmetric(vertical: 10,horizontal: 20),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide(color: AppColor.blackColor,width: 0.5)
          ),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide(color: AppColor.blackColor,width: 0.5)
          ),
          errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide(color: AppColor.blackColor,width: 0.5)
          ),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide(color: AppColor.blackColor,width: 0.5)
          ),
          suffixIconConstraints: BoxConstraints(
              minHeight: 18,
              minWidth: 55
          ),
          suffixIcon:suffixIcon

      ),
    );
  }
}
