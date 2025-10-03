
import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../res/colors/app_color.dart';
import '../../../utils/utils.dart';
import '../../../view_models/controller/login/login_view_model.dart';

class InputPasswordWidget extends StatelessWidget {
  final TextEditingController controller;
  final Widget suffixIcon;
  final Function(String)? onChanged;
  final String hint;
  final String label;
  final bool obscure;
  const InputPasswordWidget({super.key,required this.controller,required this.suffixIcon,required this.onChanged,required this.label,required this.hint,required this.obscure});

  @override
  Widget build(BuildContext context) {
    return  TextFormField(
      obscureText: obscure,
      controller: controller,
      keyboardType: TextInputType.visiblePassword,
      style: GoogleFonts.plusJakartaSans(textStyle:  TextStyle(
        color: AppColor.blackColor,
        fontWeight: FontWeight.w400,
        fontSize: getDeviceType()=="ipad"?15:12,
      ),),
      scrollPadding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      decoration: InputDecoration(
          labelStyle: GoogleFonts.plusJakartaSans(textStyle: const TextStyle(
            color: AppColor.blackColor,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),),
          hintStyle: GoogleFonts.plusJakartaSans(textStyle: TextStyle(
            color: AppColor.blackColor,
            fontWeight: FontWeight.w400,
            fontSize:  getDeviceType()=="ipad"?15:12,
          ),),
          floatingLabelStyle: GoogleFonts.plusJakartaSans(textStyle: TextStyle(
            color: AppColor.blackColor,
            fontWeight: FontWeight.w600,
            fontSize: getDeviceType()=="ipad"?15:16,
          ),),
          labelText: label,
          hintText: hint,
          contentPadding: EdgeInsets.symmetric(vertical: 10,horizontal: 20),
          floatingLabelBehavior: FloatingLabelBehavior.always,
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
              minHeight: 20,
              minWidth: 55
          ),

          suffixIcon: suffixIcon


      ),
    );
  }
}
