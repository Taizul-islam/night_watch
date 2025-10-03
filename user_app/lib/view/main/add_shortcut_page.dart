import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:nightwatch/utils/extensions.dart';
import 'package:siri_shortcuts/siri_shortcuts.dart';

import '../../res/assets/image_assets.dart';
import '../../res/colors/app_color.dart';
import '../../utils/utils.dart';
import '../home/home_view.dart';

class AddShortcutPage extends StatefulWidget {
  const AddShortcutPage({super.key});

  @override
  State<AddShortcutPage> createState() => _AddShortcutPageState();
}

class _AddShortcutPageState extends State<AddShortcutPage> {
  List<Homes> list=[];
  List<ShortcutOptions> listCommand=[];
  bool load=true;
  final _siriShortcutsPlugin = SiriShortcuts();
  @override
  void initState() {
    getHomeData();
    super.initState();
  }

  void getHomeData() {
    list.clear();
    load=true;
    setState(() {

    });
    FirebaseFirestore.instance.collection('homes')
        .where("uid",isEqualTo: FirebaseAuth.instance.currentUser!.uid).get().then((onValue){
          int j=0;
      for(var h=0;h<onValue.docs.length;h++){
        j=h+1;
        for(int i=0;i<4;i++){
         ShortcutOptions shortcutOptions= ShortcutOptions(
            activityType: 'com.nightwatch.user.${onValue.docs[h].id.substring(0,3)}$i',
            title: 'Send ${i==0?"fire alert":i==1?"medical emergency":i==2?"suspicious vehicle":i==3?"suspicious person":""} for home ${j}',
            suggestedInvocationPhrase: 'Send ${i==0?"fire alert":i==1?"medical emergency":i==2?"suspicious vehicle":i==3?"suspicious person":""} for home ${j}',
            userInfo: {
              'message': 'Send ${i==0?"fire alert":i==1?"medical emergency":i==2?"suspicious vehicle":i==3?"suspicious person":""} for home ${j}',
            },
          );
         listCommand.add(shortcutOptions);
        }
      }
      load=false;
      setState(() {

      });


    });
  }
  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion(
      value:  SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: AppColor.whiteColor,
          systemNavigationBarDividerColor: AppColor.whiteColor,
          systemNavigationBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
          statusBarIconBrightness: Brightness.dark),
      child: Scaffold(
          backgroundColor: AppColor.whiteColor,
          appBar: AppBar(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            elevation: 0,
            foregroundColor: Colors.white,
            shadowColor: Colors.transparent,
            automaticallyImplyLeading: false,
            title: "Add Siri voice commands".apply(fontWeight: FontWeight.w400, color: AppColor.primaryColor, fontSize: 22),
            actions: [
              InkWell(
                onTap: (){
                  Get.back();
                },
                child: SvgPicture.asset(ImageAssets.closeIcon,height: 20.h,width: 20.h,color: Colors.black,),
              ),

              Utils.width(24)
            ],
          ),
          body: load?Center(
            child: CircularProgressIndicator(),
          ):ListView.separated(itemBuilder: (context,index){
            return ListTile(
              leading: Icon(Icons.keyboard_voice),
              title: Text("Voice command for Siri",style: TextStyle(fontSize: getDeviceType()=="ipad"?20:12),),
              subtitle: Text("Hi Siri, ${listCommand[index].title}",style: TextStyle(fontSize: getDeviceType()=="ipad"?16:13),),
              trailing: IconButton(
                onPressed: ()async{
                  final result = await _siriShortcutsPlugin.createShortcut(
                    listCommand[index]
                  );
                },
                icon: Icon(Icons.add),
              ),
            );
          }, separatorBuilder: (context,index){
             return Divider();
          }, itemCount: listCommand.length)
      ),

    );
  }
}
