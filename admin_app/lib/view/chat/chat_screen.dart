import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nightwatchadmin/res/colors/app_color.dart';
import 'package:nightwatchadmin/view/chat/widget/message_card.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:http/http.dart' as http;
import 'package:shimmer/shimmer.dart';
import '../../utils/access_token_firebase.dart';
import '../../utils/utils.dart';
import '../../view_models/controller/main/main_view_controller.dart';



class ChatScreen extends StatefulWidget {
  final String call;
  final String userImage;
  final String userName;
  final String userId;
  final String securityId;
  const ChatScreen({super.key,required this.call,required this.securityId,required this.userId,required this.userName,required this.userImage});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  //for storing all messages
  final mainController=Get.put(MainViewController());

  var firestore=FirebaseFirestore.instance;
  RecorderController controller = RecorderController();



  //for handling message text changes
  final _textController = TextEditingController();
  String getConversationID(String userId,String securityId) => securityId.hashCode <= userId.hashCode
      ? '${securityId}_$userId'
      : '${userId}_${securityId}';


  Stream<QuerySnapshot<Map<String, dynamic>>> getAllMessages(String userId,String securityId) {
    return firestore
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

  Future<void> sendMessage(String userId,  String msg, String type) async {
    final time = DateTime.now().millisecondsSinceEpoch.toString();
    Map<String,dynamic> messageData={
      "toId":userId,
      "msg":msg,
      "read":"",
      "type":type,
      "fromId":FirebaseAuth.instance.currentUser?.uid,
      "sent":Timestamp.now().millisecondsSinceEpoch,
    };

    try {
     firestore.collection('chats/${getConversationID(userId, FirebaseAuth.instance.currentUser!.uid)}/messages/').add(messageData);
     var sec_token=await FirebaseFirestore.instance.collection("user").doc(userId).get();
     AccessTokenFirebase accessTokenFirebase = AccessTokenFirebase();
     String token = await accessTokenFirebase.getAccessToken();
     Map<String, String> headers = {
       HttpHeaders.contentTypeHeader: 'application/json',
       HttpHeaders.authorizationHeader: 'Bearer ${token}'
     };
     var body= {
       "message":{
         "notification": {
           "title": "${mainController.name.value} has sent a message",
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
           "title": "${mainController.name.value}",
           "body": "$msg",
           "image": "${mainController.image.value}",
           "securityId":"${FirebaseAuth.instance.currentUser?.uid}",
           "securityName":"${mainController.name.value}",
           "securityImage":"${mainController.image.value}",
           "userImage":"",
           "userName":"",
           "userId":"${userId}",
         },
         "apns": {
           "payload": {
             "aps": {
               "sound": "default",
               'badge':1,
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
       "securityId":"${FirebaseAuth.instance.currentUser?.uid}",
       "securityName":"${mainController.name.value}",
       "securityImage":"${mainController.image.value}",
       "userImage":"",
       "userName":"",
       "userId":"${userId}",
       "uid":userId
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

  Future<void> sendChatImage(String userId,  File file, String call) async {
    try {
      final ext = file.path.split('.').last;
      final ref = FirebaseStorage.instance.ref().child('images/${getConversationID(userId, FirebaseAuth.instance.currentUser!.uid)}/${DateTime.now().millisecondsSinceEpoch}.$ext');
      final uploadTask = ref.putFile(file, SettableMetadata(contentType: 'image/$ext'));

      await uploadTask.whenComplete(() async {
        final imageUrl = await ref.getDownloadURL();
        await sendMessage(userId, imageUrl, "image");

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
          shadowColor: AppColor.primaryColor.withOpacity(0.3),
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
                imageUrl: widget.userImage,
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
                placeholder: (context, url) => Shimmer.fromColors(baseColor: Color(0xFFF0F0F0).withOpacity(0.5),
                    highlightColor: Colors.grey[500]!, child: Container(
                      height: 40,
                      width: 40,
                      decoration: BoxDecoration(
                          color: Color(0xFFF0F0F0).withOpacity(0.5),
                          shape: BoxShape.circle
                      ),
                    )
                ),
                errorWidget: (e,a,c){
                  return Image.asset("assets/images/avater.png");
                },
              ),
              const SizedBox(width: 10,),
              Text(widget.userName,style: TextStyle(color: AppColor.primaryColor,fontWeight: FontWeight.w700),)
            ],
          ),

        ),

        //body
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: StreamBuilder(
                  stream: getAllMessages(widget.userId,widget.securityId),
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
                                return MessageCard(message:snapshot.data!.docs[index], securityId: widget.securityId,);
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

                            sendMessage(
                                widget.userId, location, "voice");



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
                          await sendChatImage(widget.userId, File(i.path),widget.call);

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
                              widget.userId, File(image.path),widget.call);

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

                    sendMessage(
                        widget.userId, _textController.text, "text");

                }
                _textController.text = '';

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
