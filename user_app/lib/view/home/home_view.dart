
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:badges/badges.dart' as badges;
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:flutter_tts/flutter_tts.dart';
import 'package:get/get.dart';
import 'package:nightwatch/res/colors/app_color.dart';
import 'package:nightwatch/utils/extensions.dart';
import 'package:nightwatch/utils/utils.dart';
import 'package:nightwatch/view/main/add_shortcut_page.dart';
import 'package:nightwatch/view_models/controller/main/main_view_controller.dart';
import 'package:http/http.dart' as http;
import 'package:siri_shortcuts/siri_shortcuts.dart';
import '../../utils/access_token_firebase.dart';

class Homes{
  double lat;
  double lng;
  String address;
  String name;
  String uid;
  String k;

  Homes(this.lat, this.lng, this.address, this.name, this.uid,this.k);
}
class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> with WidgetsBindingObserver, SingleTickerProviderStateMixin{
  late AnimationController _animationController;
  late Animation _animation;
  static const platform = MethodChannel('alert_channel');
  dynamic selectedHome;

  List<Homes> list=[];
  final _siriShortcutsPlugin = SiriShortcuts();
  final controller=Get.put(MainViewController());
  FirebaseFirestore firebaseFirestore=FirebaseFirestore.instance;
  var reason="";
  int home=0;
  late FlutterTts flutterTts;
  String? language;
  String? engine;
  double volume = 0.5;
  double pitch = 1.0;
  double rate = 0.5;
  bool isCurrentLanguageInstalled = false;
  bool get isIOS => Platform.isIOS;
  bool get isAndroid => Platform.isAndroid;
  @override
  void initState() {
    WidgetsBinding.instance.addObserver(this);
    if(Platform.isAndroid){
      handleGoogleAssistant();
    }
    if(Platform.isIOS){
      _getSavedWeightNote();
    }

     getHomeData(1,1);
     initTts();
     // if(Platform.isIOS){
     //   handleSiriShortcuts();
     // }

    _animationController = AnimationController(vsync:this,duration: Duration(seconds: 2));
    _animationController.repeat(reverse: true);
    _animation =  Tween(begin: 2.0,end: 15.0).animate(_animationController)..addListener((){
      setState(() {

      });
    });
    super.initState();
  }

  handleGoogleAssistant(){
    platform.setMethodCallHandler((call) async {
      if (call.method == "onFireAlert") {
        handleFireAlert(call.arguments);
      }
    });
  }

  void handleFireAlert(String data) {
    log("Fire Alert Triggered with Data: $data");
   // Utils.snackBar("Incoming data ", "$data");
    if(data.toLowerCase().contains("fire_alert")){
      reason="Fire Alert";
    }
    if(data.toLowerCase().contains("medical_emergency")){
      reason="Medical Emergency";
    }
    if(data.toLowerCase().contains("suspicious_vehicle")){
      reason="Suspicious Vehicle";
    }
    if(data.toLowerCase().contains("suspicious_person")){
      reason="Suspicious Person";
    }
    home=0;
    getHomeData(home, 2);
  }


  dynamic initTts() {
    flutterTts = FlutterTts();

    _setAwaitOptions();

    if (isAndroid) {
      _getDefaultEngine();
      _getDefaultVoice();
    }

  }
  Future<void> _getDefaultEngine() async {
    var engine = await flutterTts.getDefaultEngine;
    if (engine != null) {
      print(engine);
    }
  }

  Future<void> _getDefaultVoice() async {
    var voice = await flutterTts.getDefaultVoice;
    if (voice != null) {
      print(voice);
    }
  }
  Future<void> _setAwaitOptions() async {
    await flutterTts.awaitSpeakCompletion(true);
  }
  Future<void> _speak(String text) async {
    await flutterTts.setVolume(volume);
    await flutterTts.setSpeechRate(rate);
    await flutterTts.setPitch(pitch);
    await flutterTts.speak(text);
  }

  Future _getSavedWeightNote() async {

    String? sharedData = await const MethodChannel('samples.flutter.dev/battery').invokeMethod("intentCall");
    if(sharedData==null){
      return;
    }
    if(sharedData=="true"){
      return;
    }
    if(sharedData.isEmpty){
      return;
    }

    log("message log log ${sharedData}");
    Utils.snackBar("Message", sharedData);

    if(sharedData.toLowerCase().contains("fire")){
      reason="Fire Alert";
    }
    if(sharedData.toLowerCase().contains("medical")){
      reason="Medical Emergency";
    }
    if(sharedData.toLowerCase().contains("vehicle")){
      reason="Suspicious Vehicle";
    }
    if(sharedData.toLowerCase().contains("person")){
      reason="Suspicious Person";
    }

    if(sharedData.toLowerCase().contains("one")||sharedData.toLowerCase().contains("1")){
      home=0;
    }
    if(sharedData.toLowerCase().contains("two")||sharedData.toLowerCase().contains("2")){
      home=1;
    }
    if(sharedData.toLowerCase().contains("three")||sharedData.toLowerCase().contains("3")){
      home=2;
    }
    if(sharedData.toLowerCase().contains("four")||sharedData.toLowerCase().contains("4")){
      home=3;
    }
    if(sharedData.toLowerCase().contains("five")||sharedData.toLowerCase().contains("5")){
      home=4;
    }
    if(sharedData.toLowerCase().contains("six")||sharedData.toLowerCase().contains("6")){
      home=5;
    }
    if(sharedData.toLowerCase().contains("seven")||sharedData.toLowerCase().contains("7")){
      home=6;
    }
    if(sharedData.toLowerCase().contains("eight")||sharedData.toLowerCase().contains("8")){
      home=7;
    }
    if(sharedData.toLowerCase().contains("nine")||sharedData.toLowerCase().contains("9")){
      home=7;
    }
    if(reason.isEmpty){
      return;
    }
    getHomeData(home, 2);




  }
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      if(Platform.isAndroid){
        handleGoogleAssistant();
      }else{
        _getSavedWeightNote();
      }

    }
  }
  @override
  void dispose() {
    _animationController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    flutterTts.stop();
    super.dispose();
  }
  void getHomeData(int index,int from) {
    list.clear();
    FirebaseFirestore.instance.collection('homes')
        .where("uid",isEqualTo: FirebaseAuth.instance.currentUser!.uid).where("status",isEqualTo: "Complete").snapshots().listen((onValue){
          list.clear();
          for(var e in onValue.docs){
            Homes homes=Homes(e['lat'], e['lng'], e['address'], e['name'], e['uid'],e.id);
            list.add(homes);
          }
          if(list.isEmpty){
            setState(() {});
            return;
          }

          if(list.length==1){
            selectedHome=list[0].name;
          }

          if(from==2){
            var any=list.elementAtOrNull(index);
            if(any!=null){
              selectedHome=list[index].name;
            }else{
              selectedHome=list[0].name;
            }
            if(reason.isNotEmpty){
              sendSecurityAlert(context,reason,2);
            }

          }
          setState(() {});



    });
  }
  @override
  Widget build(BuildContext context) {
    return  Stack(
      alignment: Alignment.center,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 24,right: 24,top: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              list.isEmpty?Center(
                child: "Sorry, you don't have any approved homes at the moment.".apply(fontWeight: FontWeight.bold, color: Colors.black, fontSize: getDeviceType()=="ipad"?20:14,textAlign: TextAlign.center),
              ):
              list.length==1?Container(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                      radius:  getDeviceType()=="ipad"?40:30,
                      child: Icon(Icons.home,size: 50,)),
                  title: "${list[0].name.toString().trim()}".apply(fontWeight: FontWeight.bold, color: Colors.black, fontSize: getDeviceType()=="ipad"?20:14),
                  subtitle: "${list[0].address.toString().trim()}".apply(fontWeight: FontWeight.bold, color: Colors.black, fontSize: getDeviceType()=="ipad"?18:12),
                  trailing: CircleAvatar(
                    radius: 15,
                    backgroundColor: Colors.green,
                    child: Icon(Icons.check,color: Colors.white,),
                  ),
                ),
              ):
              DropdownButtonFormField(
                  decoration: InputDecoration(
                      hintText: "Select Home",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5),
                        borderSide: BorderSide(color: Colors.black,width: 0.5)
                      )
                  ),
                  value: selectedHome,
                  items: list.map((e)=>DropdownMenuItem(child: "${e.name}".apply(fontWeight: FontWeight.w500, color: Colors.black, fontSize: 13),value: "${e.name}",)).toList(),
                  onChanged: (val){
                    setState(() {
                      selectedHome=val;
                    });


                  }),

              GestureDetector(
                onTap: (){
                  if(selectedHome==null){
                    Utils.snackBar("Message", "Please select a home to send an emergency.");
                    return;
                  }
                  alertDialog(context);
                },
                child: Container(

                  padding: EdgeInsets.all(50.w),
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.red,
                      boxShadow: [BoxShadow(
                          color: Color.fromARGB(130, 237, 125, 58),
                          blurRadius: _animation.value,
                          spreadRadius: _animation.value
                      )]
                  ),
                  child: Column(
                    children: [
                      Image.asset("assets/images/alert_icon.png",height: 150.h,width: 150.h,fit: BoxFit.cover,),
                      Utils.height(20),
                      "EMERGENCY".apply(fontWeight: FontWeight.bold,fontSize: 14,color: Colors.white)
                    ],
                  ),
                ),
              ),
              SizedBox(height: 10,),

            ],
          ),
        ),
        Positioned(bottom: 10,right: 10,child: Platform.isIOS?FloatingActionButton.extended(onPressed: (){
             Get.to(const AddShortcutPage());
        }, label: Text("Add Siri voice commands",style: TextStyle(color: Colors.white,fontSize: getDeviceType()=="ipad"?20:13),),
    icon: const Icon(Icons.add,color: Colors.white,),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(5),

        ),
        elevation: 1,
        backgroundColor: AppColor.primaryColor,):SizedBox(),)
      ],
    );
  }

  void registerSiriShortcut() async{
    final result = await _siriShortcutsPlugin.createShortcut(
      ShortcutOptions(
        activityType: 'com.nightwatch.user.openapp2',
        title: 'Send Medical Alert home 1',
        suggestedInvocationPhrase: 'send medical alert home 1',
        userInfo: {
          'message': 'send medical alert home 1',
        },
      ),
    );

    print(result.status);
    print(result.phrase);
  }

  Future alertDialog(BuildContext context){
    return showDialog(
      context: Get.context!,
      builder: (context) {
        return AlertDialog(
          contentPadding: const EdgeInsets.all(20),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                  alignment: Alignment.topRight,
                  child: GestureDetector(
                      onTap: () {
                        Get.back();
                      },
                      child: Image.asset("assets/images/close.png",height: 20,width: 20,)
                  )
              ),
              const SizedBox(height: 20,),

              Align(
                  alignment: Alignment.topLeft,
                  child: Text("Security Alert",style: TextStyle(color: AppColor.primaryColor,fontWeight: FontWeight.w800,fontSize: 16),)),

              const SizedBox(height: 20,),
              Row(
                children: [

                  Expanded(
                      child: GestureDetector(
                          onTap: () async{

                            Get.back();
                            sendSecurityAlert(context,"Fire Alert",1);


                          },
                          child: Image.asset("assets/images/fire_alert.png")
                      )
                  ),
                  const SizedBox(width: 20,),
                  Expanded(
                      child: GestureDetector(
                          onTap: () async{
                            Get.back();
                            sendSecurityAlert(context,"Medical Emergency",1);

                          },
                          child: Image.asset("assets/images/medical_emergency.png")
                      )
                  ),


                ],
              ),

              const SizedBox(height: 20,),

              Row(
                children: [

                  Expanded(
                      child: GestureDetector(
                          onTap: () async{
                            Get.back();
                            sendSecurityAlert(context,"Suspicious Vehicle",1);
                          },
                          child: Image.asset("assets/images/sus_vehicle.png")
                      )
                  ),
                  const SizedBox(width: 20,),
                  Expanded(
                      child: GestureDetector(
                          onTap: () async{
                            Get.back();
                            sendSecurityAlert(context,"Suspicious Person",1);
                          },
                          child: Image.asset("assets/images/sus_person.png")
                      )
                  ),


                ],
              ),

              const SizedBox(height: 20,),
            ],
          ),
        );
      },
    );
  }

  void sendSecurityAlert(BuildContext context,String reason,int from) {
    var home=list.firstWhere((test)=>test.name==selectedHome);
    Map<String,dynamic> map={
      "status":"Pending",
      "user_image":controller.image.value,
      "user_name":controller.name.value,
      "request_time":Timestamp.now().millisecondsSinceEpoch,
      "address":home.address,
      "home_lat":home.lat,
      "home_lng":home.lng,
      "home_name":home.name,
      "home_id":home.k,
      "reason":reason,
      "sec_lat":0,
      "sec_lng":0,
      "sec_uid":"",
      "user_uid":FirebaseAuth.instance.currentUser?.uid,
      "accepted_time":0,
      "completed_time":0,
      "sec_image":"",
      "sec_name":"",
      "sec_address":"",
      "sec_email":"",
    };
    firebaseFirestore.collection("alert").where("user_uid",isEqualTo: FirebaseAuth.instance.currentUser?.uid).where("status",isEqualTo: "Pending").get().then((onValue){
      if(onValue.docs.isNotEmpty){
        Utils.snackBar("Message", "Your first request is still pending.");

      }else{
        firebaseFirestore.collection("homes").doc(home.k).update(
            {
              "has_emergency":1
            });
        firebaseFirestore.collection("alert").add(map).then((value) async {
          Utils.snackBar("Message", "Alert request has been sent successfully.");
          AccessTokenFirebase accessTokenFirebase = AccessTokenFirebase();
          String token = await accessTokenFirebase.getAccessToken();
          log("message token fcm $token");
          Map<String, String> headers = {
            HttpHeaders.contentTypeHeader: 'application/json',
            HttpHeaders.authorizationHeader: 'Bearer ${token}'
          };

          var pushNotificiations1 = await FirebaseFirestore.instance.collection(
              'security').where("type", isEqualTo: 2).where(
              "status", isEqualTo: "Complete").get();
          for (var doc in pushNotificiations1.docs) {
            Map<String, dynamic> map = {
              "type": "alert_request",
              "title": "ALERT🚨",
              "body": "${controller.name.value} sent a $reason",
              "image": "${controller.image.value}",
              "time": Timestamp
                  .now()
                  .millisecondsSinceEpoch,
              "securityId": "",
              "securityName": "",
              "securityImage": "",
              "userImage": "",
              "userName": "",
              "userId": "",
              "uid": doc.id
            };
            FirebaseFirestore.instance.collection('notification').add(map);
            dynamic count;
            try{
              count= await FirebaseFirestore.instance.collection('notification').where("uid",isEqualTo: doc.id).get();
              count=count.size+1;
            }catch(e){
              count=0;
            }
            var body = {
              "message": {
                "notification": {
                  "title": "ALERT🚨",
                  "body": "${controller.name.value} sent a $reason",
                  "image": "${controller.image.value}",

                },
                "android": {
                  "notification": {
                    "sound": "alert.mp3",
                    "channel_id": "nightwatch_sound"
                  }
                },
                "data": {
                  'type': "alert_request",
                  "title": "ALERT🚨",
                  "body": "${controller.name.value} sent a $reason",
                  "image": "${controller.image.value}",
                },
                "apns": {
                  "payload": {
                    "aps": {
                      "sound": "alert.caf",
                      'badge':count,
                      "alert": {
                        "title": "ALERT🚨",
                        "body": "${controller.name.value} sent a $reason",
                        "image": "${controller.image.value}",
                      }
                    }
                  },
                  "headers": {
                    "apns-priority": "5"
                  },
                },
                "token": "${doc['token']}"
              }
            };

        var res=await  http.post(
                Uri.parse(sendNotificationUrl), headers: headers,
                body: jsonEncode(body));
        log("message noti res ${res.body}");
          }
        });

        if(from==2){
          _speak("Hello ${controller.name.value} I have sent your alert");
        }
        
      }
    });



  }



  void setShortcutItems() {


    // FlutterShortcut.pushShortcutItems(shortcutList: [
    //   const ShortcutItem(
    //     id: "send_fire_alert",
    //     action: 'send_fire_alert',
    //     shortLabel: 'Send Fire Alert',
    //     longLabel: 'Send a Fire Alert via Night Watch Responders',
    //     icon: "assets/images/fire_alert.png",
    //     conversationShortcut: true,
    //     isBot: true,
    //     isImportant: true,
    //     shortcutIconAsset: ShortcutIconAsset.flutterAsset,
    //   ),
    //   const ShortcutItem(
    //     id: "send_medical_emergency_alert",
    //     action: 'send_medical_emergency_alert',
    //     shortLabel: 'Send Medical Emergency',
    //     longLabel: 'Send a Medical Emergency Alert via Night Watch Responders',
    //     icon: "assets/images/medical_emergency.png",
    //     conversationShortcut: true,
    //     isBot: true,
    //     isImportant: true,
    //     shortcutIconAsset: ShortcutIconAsset.flutterAsset,
    //   ),
    //   const ShortcutItem(
    //     id: "send_suspicious_vehicle_alert",
    //     action: 'send_suspicious_vehicle_alert',
    //     shortLabel: 'Send Suspicious Vehicle Alert',
    //     longLabel: 'Send Suspicious Vehicle Alert via Night Watch Responders',
    //     icon: "assets/images/sus_vehicle.png",
    //     conversationShortcut: true,
    //     isBot: true,
    //     isImportant: true,
    //     shortcutIconAsset: ShortcutIconAsset.flutterAsset,
    //   ),
    //   const ShortcutItem(
    //     id: "send_suspicious_person_alert",
    //     action: 'send_suspicious_person_alert',
    //     shortLabel: 'Send Suspicious Person Alert',
    //     longLabel: 'Send Suspicious Person Alert via Night Watch Responders',
    //     icon: "assets/images/sus_person.png",
    //     conversationShortcut: true,
    //     isBot: true,
    //     isImportant: true,
    //     shortcutIconAsset: ShortcutIconAsset.flutterAsset,
    //   ),
    // ]);
  }


}
