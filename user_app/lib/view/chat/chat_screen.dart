import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/animation.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nightwatch/res/colors/app_color.dart';
import 'package:nightwatch/view/chat/widget/message_card.dart';
import 'package:nightwatch/view_models/controller/main/main_view_controller.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:http/http.dart' as http;
import '../../utils/access_token_firebase.dart';
import '../../utils/utils.dart';


class ChatScreen extends StatefulWidget {
  final String call;
  final String securityId;
  final String securityName;
  final String securityImage;
  const ChatScreen({super.key, required this.securityId,required this.call,required this.securityImage,required this.securityName});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {

  final mainController=Get.put(MainViewController());

  RecorderController controller = RecorderController();

  var mdataBase=FirebaseFirestore.instance;
  FirebaseStorage storage = FirebaseStorage.instance;

  final _textController = TextEditingController();
  Stream<QuerySnapshot<Map<String, dynamic>>> getAllMessages(String userId,String securityId) {
    return mdataBase
        .collection('chats/${getConversationID(userId,securityId)}/messages/')
        .orderBy('sent', descending: true)
        .snapshots();
  }
  upload_image_to_firebase(File file) async{
    try{
      var storage=FirebaseStorage.instance.ref().child(DateTime.now().millisecondsSinceEpoch.toString());

      await storage.putFile(file);

      String path=await storage.getDownloadURL();

      return path;
    }
    catch(r)
    {
      return r;
    }
  }

  String getConversationID(String userId,String securityId) => securityId.hashCode <= userId.hashCode
      ? '${securityId}_$userId'
      : '${userId}_${securityId}';
  Future<void> sendMessage1(String securityId, String msg, String type) async {
//message sending time (also used as id)

    Map<String,dynamic> messageData={
      "toId":securityId,
      "msg":msg,
      "read":"",
      "type":"text",
      "fromId":FirebaseAuth.instance.currentUser?.uid,
      "sent":Timestamp.now().millisecondsSinceEpoch,
    };



    try {
      mdataBase.collection('chats/${getConversationID(FirebaseAuth.instance.currentUser!.uid, securityId)}/messages/').add(messageData);
      var sec_token=await FirebaseFirestore.instance.collection("security").doc(securityId).get();
      AccessTokenFirebase accessTokenFirebase = AccessTokenFirebase();
      String token = await accessTokenFirebase.getAccessToken();
      Map<String, String> headers = {
        HttpHeaders.contentTypeHeader: 'application/json',
        HttpHeaders.authorizationHeader: 'Bearer ${token}'
      };
      var body=
      {
        "message":{
          "notification": {
            "title": "${mainController.name.value} has sent a message.",
            "body": "$msg",
            "image": "${mainController.image.value}",
          },
          "android": {
            "notification": {
              "sound": "default",
              "channel_id": "nightwatch"
            }
          },
          "data":{
            'type':"chat",
            "title": "${mainController.name.value} has sent a message.",
            "body": "$msg",
            "image": "${mainController.image.value}",
            "securityId":"$securityId",
            "securityName":"",
            "securityImage":"",
            "userImage":"${mainController.image.value}",
            "userName":"${mainController.name.value}",
            "userId":"${FirebaseAuth.instance.currentUser?.uid}",
          },
          "apns": {
            "payload": {
              "aps": {
                "sound": "default",
                "badge": 1,
                "alert":{
                  "title": "${mainController.name.value} has sent a message",
                  "body": "$msg",
                  "image": "${mainController.image.value}",
                }
              }
            },
            "headers": {
              "apns-priority": "5"
            },
          },
          "token": "${sec_token.data()!['token']}"
        }
      };

       http.post(Uri.parse(sendNotificationUrl),headers: headers,body: jsonEncode(body));

      Map<String,dynamic> map={
        "type":"chat",
        "title": "${mainController.name.value} has sent a message",
        "body": "$msg",
        "image": "${mainController.image.value}",
        "time":Timestamp.now().millisecondsSinceEpoch,
        "securityId":"",
        "securityName":"",
        "securityImage":"",
        "userImage":"",
        "userName":"",
        "userId":"",
        "uid":securityId
      };
      FirebaseFirestore.instance.collection('notification').add(map);
      log("message $body");
    } catch (e) {
      // Handle Firestore errors
      print('Error sending message: $e');
      // Optionally rethrow the error if you need to handle it at a higher level
      // rethrow;
    }
  }

  Future<void> sendChatImage(String securityId,  File file, String call) async {
    try {
      final ext = file.path.split('.').last;
      final ref = storage.ref().child('images/${getConversationID(FirebaseAuth.instance.currentUser!.uid, securityId)}/${DateTime.now().millisecondsSinceEpoch}.$ext');
      final uploadTask = ref.putFile(file, SettableMetadata(contentType: 'image/$ext'));

      await uploadTask.whenComplete(() async {
        final imageUrl = await ref.getDownloadURL();
        if (call == "user") {
          await sendMessage1(securityId, imageUrl, "image");
        }
      });
    } catch (e) {
      // Handle storage or Firestore errors
      print('Error sending image: $e');
      // Optionally rethrow the error if you need to handle it at a higher level
      // rethrow;
    }
  }


  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: FocusScope.of(context).unfocus,
      child: Scaffold(

        backgroundColor:Colors.white,

        appBar: AppBar(
          backgroundColor: Colors.white,
          shadowColor: AppColor.primaryColor,
          elevation: 2,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(20)
            )
          ),
          leading: IconButton(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: Icon(Icons.arrow_back_ios,color: AppColor.primaryColor,)
          ),
          title: Row(
            children: [
              CachedNetworkImage(
                imageUrl: widget.securityImage,
                height: 40,
                width: 40,
                imageBuilder: (context, imageProvider) {
                  return Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      image: DecorationImage(image: imageProvider,fit: BoxFit.cover),
                    ),
                  );
                },
                errorWidget: (e,a,c){
                  return Image.asset("assets/images/avater.png");
                },
              ),
              const SizedBox(width: 10,),
              Text("${widget.securityName}",style: TextStyle(color: AppColor.primaryColor,fontWeight: FontWeight.w700),)
            ],
          ),

        ),

        //body
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: StreamBuilder(
                  stream: getAllMessages(FirebaseAuth.instance.currentUser!.uid,widget.securityId),
                  builder: (context, snapshot) {
                    switch (snapshot.connectionState) {
                      //if data is loading
                      case ConnectionState.waiting:
                      case ConnectionState.none:
                        return const SizedBox();

                      //if some or all data is loaded then show it
                      case ConnectionState.active:
                      case ConnectionState.done:


                          return ListView.builder(
                              reverse: true,
                              itemCount: snapshot.data!.docs.length,
                              padding: EdgeInsets.only(top: Get.height * .01),
                              physics: const BouncingScrollPhysics(),
                              itemBuilder: (context, index) {
                                return MessageCard(message: snapshot.data!.docs[index], securityId: widget.securityId,);
                              });

                    }
                  },
                ),
              ),


              _chatInput(),

            ],
          ),
        ),
      ),
    );
  }

  // app bar widget


  // bottom chat input field
  Widget _chatInput() {
    return Padding(
      padding: EdgeInsets.symmetric(
          vertical: Get.height * .01, horizontal: Get.width * .025),
      child: Row(
        children: [
          //input field & buttons
          Expanded(
            child: Card(
              color: Colors.white,
              elevation: 5,
              shadowColor: AppColor.primaryColor,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15)),
              child: Row(
                children: [

                  const SizedBox(width: 15,),
                  Visibility(
                    visible: !controller.isRecording,
                    child: Expanded(
                        child: TextField(
                      controller: _textController,
                      keyboardType: TextInputType.multiline,
                      maxLines: null,
                      decoration:  InputDecoration(
                          hintText: 'Type Something...',
                          hintStyle: TextStyle(color: AppColor.primaryColor),
                          border: InputBorder.none),
                    )),
                  ),

                  Visibility(
                    visible: controller.isRecording,
                    child: Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: AudioWaveforms(
                          size: Size(Get.width, 10),
                          recorderController: controller,
                          enableGesture: true,
                          waveStyle: WaveStyle(
                            waveColor: Colors.black,
                            showDurationLabel: true,
                            spacing: 8.0,
                            showBottom: false,
                            extendWaveform: true,
                            showMiddleLine: false,
                            gradient: ui.Gradient.linear(
                              const Offset(70, 50),
                              Offset(MediaQuery.of(context).size.width / 2, 0),
                              [Colors.red, Colors.green],
                            ),

                          ),
                        ),
                      ),
                    ),
                  ),

                  IconButton(
                      onPressed: () async {

                        if(controller.isRecording){
                          final path = await controller.stop();                      // Stop recording and get the path
                          controller.refresh();

                          print(path);

                          File file=File(path.toString());
                          String location=await upload_image_to_firebase(file);


                          print(location);
                          if(widget.call=="user"){
                            sendMessage1(
                                widget.securityId, location, "voice");
                          }


                          setState(() {

                          });
                        }
                        else{
                          final hasPermission = await controller.checkPermission();
                          if(hasPermission){
                            final directory = await getApplicationDocumentsDirectory();
                            final path = '${directory.path}/myFile.mp3';
                            await controller.record(path: path);
                            setState(() {

                            });
                          }else{
                            Permission.microphone.request();
                          }

                        }

                      },
                      icon:  Icon(controller.isRecording?Icons.stop_circle:Icons.mic,color: AppColor.primaryColor,size: 26,)
                  ),


                  //pick image from gallery button
                  IconButton(
                      onPressed: () async {
                        final ImagePicker picker = ImagePicker();

                        // Picking multiple images
                        final List<XFile> images =
                            await picker.pickMultiImage(imageQuality: 70);

                        // uploading & sending image one by one
                        for (var i in images) {
                          log('Image Path: ${i.path}');
                          await sendChatImage(widget.securityId, File(i.path),widget.call);

                        }
                      },
                      icon:  Icon(Icons.image,
                          color: AppColor.primaryColor, size: 26)
                  ),

                  //take image from camera button
                  IconButton(
                      onPressed: () async {
                        final ImagePicker picker = ImagePicker();

                        // Pick an image
                        final XFile? image = await picker.pickImage(
                            source: ImageSource.camera, imageQuality: 70);
                        if (image != null) {
                          log('Image Path: ${image.path}');


                          await sendChatImage(
                              widget.securityId, File(image.path),widget.call);

                        }
                      },
                      icon:  Icon(Icons.camera_alt_rounded,
                          color: AppColor.primaryColor, size: 26)),

                  //adding some space
                  SizedBox(width: Get.width * .02),
                ],
              ),
            ),
          ),

          //send message button
          MaterialButton(
            onPressed: () {
              if (_textController.text.isNotEmpty) {
                if(widget.call=="user"){
                  sendMessage1(
                      widget.securityId, _textController.text, "text");
                }
                _textController.text = '';
              }
            },
            minWidth: 0,
            padding:
                const EdgeInsets.only(top: 10, bottom: 10, right: 5, left: 10),
            shape: const CircleBorder(),
            color: AppColor.primaryColor,
            child: const Icon(Icons.send, color: Colors.white, size: 28),
          )
        ],
      ),
    );
  }






}
