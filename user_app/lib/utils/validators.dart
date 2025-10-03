

import 'dart:developer';


class Validator {
  static String? validateFullName(String val) {
    const regex = r'^[A-Z a-z,.\-]+$';
    RegExp regExp = RegExp(regex);
    if (val.isEmpty) {
      return "Please enter your full name";
    }
    if (!regExp.hasMatch(val)) {
      return "Full name is wrong format";
    } else {
      return null;
    }
  }

  static String? validateEmail(String val) {
    const regex =
        r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+";
    RegExp regExp = RegExp(regex);
    if (val.isEmpty) {
      return "Please enter your email address";
    }

    if (!regExp.hasMatch(val)) {
      return "Incorrect email address";
    } else {
      return null;
    }
  }
  static String? validateEmail1(String val) {
    const regex =
        r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+";
    RegExp regExp = RegExp(regex);
    if (val.isEmpty) {
      return "Please enter an email address";
    }

    if (!regExp.hasMatch(val)) {
      return "Incorrect email address";
    } else {
      return null;
    }
  }
  static String? validatePassword(String val) {

    if (val.isEmpty) {
      return "Please enter your password";
    }
    if(val.length<8){
      return "Password length must be 8 characters or more";
    }
    else {
      return null;
    }
  }

  static String? validateAnswer(String val) {

    if (val.isEmpty) {
      return "Answer is required";
    }

    else {
      return null;
    }
  }
  static String? validateDate(String val) {

    if (val.isEmpty) {
      return "Date of Birth is required";
    }
    else {
      return null;
    }
  }
  static String? validateOTP(String val) {

    if (val.isEmpty) {
      return "Enter your OTP";
    }
    if (val.length<=3) {
      return "Please enter 4 digit OTP";
    }
    else {
      return null;
    }
  }
  static String? validateSubject(String val) {

    if (val.isEmpty) {
      return "Subject is required";
    }
    else {
      return null;
    }
  }
  static String? validateMessage(String val) {

    if (val.isEmpty) {
      return "Message is required";
    }
    else {
      return null;
    }
  }
  static String? validateGender(String val) {

    if (val.isEmpty) {
      return "Gender is required";
    }
    else {
      return null;
    }
  }
  static String? validateUserName(String val) {
    const regex =
        r"^[a-zA-Z0-9a-zA-Z0-9]";
    RegExp regExp = RegExp(regex);
    if (val.isEmpty) {
      return "Enter a username";
    }
    if (!regExp.hasMatch(val)) {
      return "Username is wrong";
    } else {
      return null;
    }
  }

  static String? validatePhone(String val) {


    if (val.isEmpty) {
      return 'Please enter mobile number';
    }
    // else if (!regExp.hasMatch(val)) {
    //   return 'Please enter valid mobile number';
    // }

    if(val.length<10){
      return "Please enter valid mobile number";
    }
    // else if (!isValidPhoneNumber(val)) {
    //   return 'Please enter valid mobile number';
    // }
    return null;
  }
}
