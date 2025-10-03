import 'dart:async';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';
import '../../res/assets/image_assets.dart';
import '../../res/colors/app_color.dart';
import '../../utils/extensions.dart';
import '../../utils/utils.dart';
import '../../view_models/controller/main/main_view_controller.dart';
import '../widget/mine_widget.dart';
import '../widget/other_widget.dart';
import '../widget/reply_widget.dart';

class ChatWithAdminView extends StatefulWidget {
  final String uid;
  final String token;
  const ChatWithAdminView({super.key,required this.uid,required this.token});

  @override
  State<ChatWithAdminView> createState() => _ChatWithAdminViewState();
}

class _ChatWithAdminViewState extends State<ChatWithAdminView> {
  int _limit = 20;
  final _limitIncrement = 20;
  final _listScrollController = ScrollController();
  List<QueryDocumentSnapshot> _listMessage = [];
  final node=FocusNode();
  late StreamSubscription<bool> keyboardSubscription;
  final cont=Get.put(MainViewController());

  @override
  void initState() {
    super.initState();
    var keyboardVisibilityController = KeyboardVisibilityController();

    keyboardSubscription = keyboardVisibilityController.onChange.listen((bool visible) {
      if(visible==false){
        node.unfocus();
      }
    });
    _listScrollController.addListener(_scrollListener);
  }
  void _scrollListener() {
    if (!_listScrollController.hasClients) return;
    if (_listScrollController.offset >= _listScrollController.position.maxScrollExtent &&
        !_listScrollController.position.outOfRange &&
        _limit <= _listMessage.length) {
      setState(() {
        _limit += _limitIncrement;
      });
    }
  }
  Stream<QuerySnapshot> getChatStream(int limit) {
    return FirebaseFirestore.instance
        .collection("user").doc(widget.uid).collection("chat_admin")
        .orderBy("timestamp", descending: true)
        .limit(limit)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.whiteColor,
        surfaceTintColor: AppColor.whiteColor,
        centerTitle: true,
        title: "Chat with Assistant".apply(fontWeight: FontWeight.w400, color: AppColor.primaryColor, fontSize: 18),
        leading: IconButton(
          onPressed: (){
            Navigator.pop(context);
          },
          icon: SvgPicture.asset(ImageAssets.arrowBackIcon),
        ),

        actions: [
          IconButton(onPressed: (){
            showDialog(
                context: context,

                builder: (context) {
                  return Dialog(
                    backgroundColor: Colors.transparent,
                    child: Container(
                      padding: const EdgeInsets.all(15.0),

                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20)
                      ),
                      margin: EdgeInsets.symmetric(horizontal: getDeviceType()=="ipad"?ScreenUtil().screenWidth*0.3:0),
                      child: SingleChildScrollView(
                        child: Padding(
                          padding: const EdgeInsets.all(15),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment:
                            CrossAxisAlignment.center,
                            children: [
                              "Alert!".apply(
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black,
                                  fontSize: getDeviceType()=="ipad"?20:14),
                              Utils.height(15.h),
                              "Are you sure you want to delete this Chat?"
                                  .apply(
                                  fontWeight: FontWeight.w400,
                                  color:  Colors.black,
                                  textAlign: TextAlign.center,
                                  fontSize: getDeviceType()=="ipad"?18:12),
                              Utils.height(20.h),
                              Row(
                                children: [
                                  Expanded(
                                      child: FilledButton(onPressed: () {
                                        Navigator.pop(context);

                                      }, child: "No".apply(fontWeight: FontWeight.w500, color: Colors.black, fontSize: 18),

                                        style: FilledButton.styleFrom(
                                            backgroundColor: Colors.grey
                                        ),

                                      )
                                  ),
                                  Utils.width(20.w),
                                  Expanded(
                                      child: FilledButton(onPressed: () async{
                                        cont.deleteCollection(widget.uid);
                                        FirebaseFirestore.instance.collection("user").doc(widget.uid).update(
                                            {"ad_chat":0});
                                        Navigator.pop(context);
                                        Navigator.pop(context);
                                        }, child: "Yes".apply(fontWeight: FontWeight.w500, color: Colors.white, fontSize: 18),
                                        style: FilledButton.styleFrom(
                                            backgroundColor: AppColor.primaryColor
                                        ),
                                      )
                                  ),
                                ],
                              )
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                });
          }, icon: Icon(Icons.delete_forever))
        ],

      ),
      body: GestureDetector(
        onTap: (){
          FocusScope.of(context).unfocus();
        },
        child: ColoredBox(
          color: Color(0xFFf0f0f0).withOpacity(0.5),
          child: Column(
            children: [
              Expanded(child: StreamBuilder<QuerySnapshot>(
                  stream: getChatStream(_limit),
                builder: (_,snapshot) {
                  if (snapshot.hasData) {
                    _listMessage = snapshot.data!.docs;
                    if (_listMessage.isNotEmpty) {
                      return ListView.builder(
                        padding: const EdgeInsets.all(10),
                        itemBuilder: (_, index){
                          if(_listMessage[index]['mention_id'].toString().isNotEmpty){
                            return Container(
                              margin: const EdgeInsets.only(bottom: 13),
                              child: ReplyWidget(
                                  dataModel: _listMessage[index], index: index, from: 2,),
                            );
                          }
                          if(_listMessage[index]['from_id']==FirebaseAuth.instance.currentUser?.uid){
                            return Container(
                              margin: const EdgeInsets.only(bottom: 13),
                              child: MineWidget(
                                  dataModel: _listMessage[index], from: 2,),
                            );
                          }

                          else {
                            return Container(
                              margin: EdgeInsets.only(bottom: 13),
                              child: OtherWidget(
                                dataModel: _listMessage[index], index: index, from: 2,),
                            );
                          }
                        },
                        itemCount: snapshot.data?.docs.length,
                        reverse: true,
                        controller: _listScrollController,
                      );
                    } else {
                      return  Center(child: Text("No message here yet...",style: TextStyle(fontSize:  getDeviceType()=="ipad"?20:15),));
                    }
                  } else {
                    return const Center(
                      child: CircularProgressIndicator(
                      ),
                    );
                  }
                }
              )),
              Container(
                padding: const EdgeInsets.only(bottom: 20,left: 15,right: 15,top: 10),
                decoration: BoxDecoration(
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                        color: Colors.grey.withOpacity(0.5),
                        blurRadius: 10,
                        offset: Offset(0.0, 0.2)
                    )
                  ],

                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),

                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    GetBuilder<MainViewController>(
                      builder: (control) {
                        return Visibility(
                          visible: control.communityFile.path.isNotEmpty,
                          child: Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.file(
                                  control.communityFile,
                                  height: 70,
                                  width: 70,
                                ),
                              ),
                              Positioned(
                                  top: 5,
                                  right: 0,
                                  child: InkWell(
                                    onTap: () {
                                      control.cancelImage();
                                    },
                                    child: Container(
                                      height: 20,
                                      width: 20,
                                      child: Icon(
                                        Icons.close,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                    ),
                                  ))
                            ],
                          )
                        );
                      },
                    ),
                    GetBuilder<MainViewController>(
                      builder: (control) {
                        return Visibility(
                            visible: control.mentionName.isNotEmpty,
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    "Replying to ".apply(
                                        fontWeight: FontWeight.w400,
                                        color: AppColor.primaryColor.withOpacity(0.6),
                                        fontSize:  getDeviceType()=="ipad"?18:11),
                                    "${control.mentionName}".apply(
                                        fontWeight: FontWeight.w500,
                                        color:  AppColor.primaryColor,
                                        fontSize:  getDeviceType()=="ipad"?18:12),
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: CircleAvatar(
                                        backgroundColor:  AppColor.primaryColor,
                                        radius: 2,
                                      ),
                                    ),
                                    InkWell(onTap: () {
                                      control.cancelMentionId();
                                    }, child: "Cancel".apply(
                                        fontWeight: FontWeight.w900,
                                        color:  AppColor.primaryColor,
                                        fontSize:  getDeviceType()=="ipad"?18:11),)

                                  ],
                                ),
                                Utils.height(10),
                              ],
                            ));
                      },
                    ),
                    GetBuilder<MainViewController>(
                      builder: (control) {
                        return Visibility(
                            visible: control.updateCommunityMessage.isTrue,
                            child: Column(
                              children: [
                                Align(alignment: Alignment.centerLeft,child: Row(
                                  children: [
                                    "Editing".apply(
                                        fontWeight: FontWeight.w400,
                                        color: AppColor.primaryColor.withOpacity(0.6),
                                        fontSize:  getDeviceType()=="ipad"?18:11),
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: CircleAvatar(
                                        backgroundColor:  AppColor.primaryColor,
                                        radius: 2,
                                      ),
                                    ),
                                    InkWell(onTap: () {
                                      control.cancelUpdateCommunity();
                                    }, child: "Cancel".apply(
                                        fontWeight: FontWeight.w900,
                                        color:  AppColor.primaryColor,
                                        fontSize:  getDeviceType()=="ipad"?18:11),)

                                  ],
                                ),),
                                Utils.height(10),

                              ],
                            ));
                      },
                    ),

                    GetBuilder<MainViewController>(
                      builder: (control) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            GetBuilder<MainViewController>(
                              builder: (control) {

                                return ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: CachedNetworkImage(
                                    height: 45,
                                    width: 45,
                                    imageUrl: "${control.image.value}",
                                    placeholder: (context, url) => Shimmer.fromColors(child: Container(
                                      height: 45,
                                      width: 45,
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
                                );
                              },
                            ),


                            Expanded(child: GetBuilder<MainViewController>(
                              builder: (control) {
                                return TextField(
                                  maxLines: 5,
                                  minLines: 1,
                                  textInputAction: TextInputAction.newline,
                                  controller: control.entryController,
                                  focusNode: node,
                                  keyboardType: TextInputType.multiline,
                                  style: GoogleFonts.openSans(
                                      textStyle: TextStyle(
                                          color:  Color(0xFF1c1c1c),
                                          fontWeight: FontWeight.w400,
                                          fontSize:  getDeviceType()=="ipad"?18:12.sp)),
                                  decoration: InputDecoration(
                                      hintMaxLines: 1,
                                      filled: true,
                                      contentPadding: EdgeInsets.only(left: 10),
                                      fillColor:  Colors.white,
                                      hintText: "Write message...",
                                      hintStyle: GoogleFonts.openSans(
                                          textStyle: TextStyle(
                                              color: Color(0xFF1c1c1c),
                                              fontWeight: FontWeight.w400,
                                              fontSize:  getDeviceType()=="ipad"?18:12)),
                                      border: InputBorder.none),

                                );
                              }
                            )),

                            SizedBox(
                              height: 35,
                              width: 35,
                              child: IconButton(
                                  onPressed: () {

                                    control.getSelectedImage(context);
                                  },
                                  icon: SvgPicture.asset(
                                    "assets/icons/add-image.svg",
                                    width:  getDeviceType()=="ipad"?20:14,

                                  )),
                            ),
                            Utils.width(5),
                            SvgPicture.asset(
                              "assets/icons/line.svg",
                              color: Colors.grey.withOpacity(0.4),
                              height: 45,
                              width: 1,
                            ),
                            Utils.width(12),
                            Container(
                              height: 40,
                              width: 40,
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  color:  Colors.black12),
                              child: SizedBox(
                                height: 28,
                                width: 28,
                                child: GetBuilder<MainViewController>(
                                  builder: (control) {
                                    return IconButton(

                                        onPressed: control.enableSendButton.isTrue
                                            ? () {
                                          node.unfocus();
                                          FirebaseFirestore.instance.collection("block").doc(FirebaseAuth.instance.currentUser?.uid).get().then((onValue){
                                            if(onValue.exists){
                                              Utils.snackBar("Message", "Sorry! Your chat privileges have been restricted. Please contact support for assistance.");
                                            }else{
                                              if(control.editedGroupKey.value.isNotEmpty){
                                                control.editAdminMessage(widget.uid,widget.token);
                                              }else{
                                                control.sendAdminMessage(widget.uid,widget.token);
                                              }
                                            }
                                          });







                                        }
                                            : null,
                                        icon: control.loadingSendButton.value
                                            ? SizedBox(
                                          height: 20,
                                          width: 20,
                                          child: CircularProgressIndicator(),
                                        )
                                            : SvgPicture.asset(
                                            "assets/icons/paper-plane-top.svg",
                                            width: 14,
                                            colorFilter: ColorFilter.mode(Colors.white, BlendMode.srcIn)));
                                  },
                                ),
                              ),
                            )
                          ],
                        );
                      }
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }


}


