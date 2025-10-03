
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nightwatchadmin/res/colors/app_color.dart';
import 'package:shimmer/shimmer.dart';
import 'package:voice_message_package/voice_message_package.dart';



// for showing single message details
class MessageCard extends StatefulWidget {
  const MessageCard({super.key, required this.message,required this.securityId});

  final DocumentSnapshot message;
  final String securityId;

  @override
  State<MessageCard> createState() => _MessageCardState();
}

class _MessageCardState extends State<MessageCard> {
  FirebaseFirestore firestore = FirebaseFirestore.instance;
  FirebaseStorage storage = FirebaseStorage.instance;
  String getConversationID(String userId,String securityId) => securityId.hashCode <= userId.hashCode
      ? '${securityId}_$userId'
      : '${userId}_${securityId}';
  Future<void> updateMessageReadStatus(DocumentSnapshot message, String securityId) async {
    try {
      await firestore
          .collection('chats/${getConversationID(message['fromId'], securityId)}/messages/')
          .doc(message['sent'].toString())
          .update({'read': DateTime.now().millisecondsSinceEpoch.toString()});
    } catch (e) {
      // Handle Firestore errors
      print('Error updating message read status: $e');
      // Optionally rethrow the error if you need to handle it at a higher level
      // rethrow;
    }
  }
  @override
  Widget build(BuildContext context) {
    bool isMe = FirebaseAuth.instance.currentUser!.uid == widget.message['fromId'];
    return InkWell(
        onLongPress: () {
          // _showBottomSheet(isMe);
        },
        child: isMe ? _greenMessage() : _blueMessage());
  }

  // sender or another user message
  Widget _blueMessage() {
    //update last read message if sender and receiver are different
    if (widget.message['read'].toString().isEmpty) {
      updateMessageReadStatus(widget.message,widget.securityId);
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        //message content
        Flexible(
          child: Container(
            padding: EdgeInsets.all(widget.message['type'] == "image"
                ? Get.width * .03
                : Get.width * .04),
            margin: EdgeInsets.symmetric(
                horizontal: Get.width * .04, vertical: Get.height * .01),
            decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.white70),
                //making borders curved
                boxShadow: [
                  BoxShadow(
                    color: AppColor.primaryColor.withOpacity(0.3),
                    spreadRadius: 1,
                    blurRadius: 2,
                    offset: const Offset(-1, 3), // changes position of shadow
                  ),
                ],
                borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                    bottomRight: Radius.circular(30))),
            child: widget.message['type'] == "text"
                ?
                //show text
                Text(
                    widget.message['msg'],
                    style: const TextStyle(fontSize: 15, color: Colors.black87),
                  ): widget.message['type']=='voice' ?  VoiceMessageView(
              controller: VoiceController(
                audioSrc: widget.message['msg'],
                maxDuration: const Duration(minutes: 5),
                isFile: false,
                onComplete: () {

                },
                onPause: () {

                },
                onPlaying: () {

                },
              ),
            )
                :
                //show image
                ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: CachedNetworkImage(
                      imageUrl: widget.message['msg'],
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Shimmer.fromColors(baseColor: Color(0xFFF0F0F0).withOpacity(0.5),
                          highlightColor: Colors.grey[500]!, child: Container(
                            height: 200,
                            decoration: BoxDecoration(
                                color: Color(0xFFF0F0F0).withOpacity(0.5),
                                shape: BoxShape.circle
                            ),
                          )
                      ),
                      errorWidget: (context, url, error) =>
                          const Icon(Icons.image, size: 70),
                    ),
                  ),
          ),
        ),

        //message time
        Padding(
          padding: EdgeInsets.only(right: Get.width * .04),
          child: Text(
            getFormattedTime(
                context: context, time: widget.message['sent'].toString()),
            style: const TextStyle(fontSize: 13, color: Colors.black54),
          ),
        ),
      ],
    );
  }

  // our or user message
  Widget _greenMessage() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        //message time
        Row(
          children: [
            //for adding some space
            SizedBox(width: Get.width * .04),

            //double tick blue icon for message read
            if (widget.message['read'].toString().isNotEmpty)
              const Icon(Icons.done_all_rounded, color: Colors.blue, size: 20),

            //for adding some space
            const SizedBox(width: 2),

            //sent time
            Text(
              getFormattedTime(
                  context: context, time: widget.message['sent'].toString()),
              style: const TextStyle(fontSize: 13, color: Colors.black54),
            ),
          ],
        ),

        //message content
        Flexible(
          child: Container(
            padding: EdgeInsets.all(widget.message['type'] == "image"
                ? Get.width * .03
                : Get.width * .04),
            margin: EdgeInsets.symmetric(
                horizontal: Get.width * .04, vertical: Get.height * .01),
            decoration: BoxDecoration(
                color:AppColor.primaryColor,
                border: Border.all(color: Colors.white70),
                //making borders curved
                boxShadow: [
                  BoxShadow(
                    color: AppColor.primaryColor.withOpacity(0.3),
                    spreadRadius: 1,
                    blurRadius: 2,
                    offset: const Offset(-1, 3,), // changes position of shadow
                  ),
                ],
                borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                    bottomLeft: Radius.circular(30))),
            child: widget.message['type'] == "text"
                ?
                //show text
                Text(
                  widget.message['msg'],
                    style: const TextStyle(fontSize: 15, color: Colors.white),
                  ): widget.message['type']=='voice' ?  VoiceMessageView(
              controller: VoiceController(
                audioSrc: widget.message['msg'],
                maxDuration: const Duration(minutes: 5),
                isFile: false,
                onComplete: () {

                },
                onPause: () {

                },
                onPlaying: () {

                },
              ),
            )
                :
                //show image
                ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: CachedNetworkImage(
                      imageUrl: widget.message['msg'],

                      placeholder: (context, url) => Shimmer.fromColors(baseColor: Color(0xFFF0F0F0).withOpacity(0.5),
                          highlightColor: Colors.grey[500]!, child: Container(
                            height: 150,
                            decoration: BoxDecoration(
                                color: Color(0xFFF0F0F0).withOpacity(0.5),
                                shape: BoxShape.circle
                            ),
                          )
                      ),
                      errorWidget: (context, url, error) =>
                          const Icon(Icons.image, size: 70),
                    ),
                  ),
          ),
        ),
      ],
    );
  }

   String getFormattedTime(
      {required BuildContext context, required String time}) {
    final date = DateTime.fromMillisecondsSinceEpoch(int.parse(time));
    return TimeOfDay.fromDateTime(date).format(context);
  }

  // for getting formatted time for sent & read
   String getMessageTime(
      {required BuildContext context, required String time}) {
    final DateTime sent = DateTime.fromMillisecondsSinceEpoch(int.parse(time));
    final DateTime now = DateTime.now();

    final formattedTime = TimeOfDay.fromDateTime(sent).format(context);
    if (now.day == sent.day &&
        now.month == sent.month &&
        now.year == sent.year) {
      return formattedTime;
    }

    return now.year == sent.year
        ? '$formattedTime - ${sent.day} ${_getMonth(sent)}'
        : '$formattedTime - ${sent.day} ${_getMonth(sent)} ${sent.year}';
  }

  //get last message time (used in chat user card)
   String getLastMessageTime(
      {required BuildContext context,
        required String time,
        bool showYear = false}) {
    final DateTime sent = DateTime.fromMillisecondsSinceEpoch(int.parse(time));
    final DateTime now = DateTime.now();

    if (now.day == sent.day &&
        now.month == sent.month &&
        now.year == sent.year) {
      return TimeOfDay.fromDateTime(sent).format(context);
    }

    return showYear
        ? '${sent.day} ${_getMonth(sent)} ${sent.year}'
        : '${sent.day} ${_getMonth(sent)}';
  }

  //get formatted last active time of user in chat screen
   String getLastActiveTime(
      {required BuildContext context, required String lastActive}) {
    final int i = int.tryParse(lastActive) ?? -1;

    //if time is not available then return below statement
    if (i == -1) return 'Last seen not available';

    DateTime time = DateTime.fromMillisecondsSinceEpoch(i);
    DateTime now = DateTime.now();

    String formattedTime = TimeOfDay.fromDateTime(time).format(context);
    if (time.day == now.day &&
        time.month == now.month &&
        time.year == time.year) {
      return 'Last seen today at $formattedTime';
    }

    if ((now.difference(time).inHours / 24).round() == 1) {
      return 'Last seen yesterday at $formattedTime';
    }

    String month = _getMonth(time);

    return 'Last seen on ${time.day} $month on $formattedTime';
  }

  // get month name from month no. or index
   String _getMonth(DateTime date) {
    switch (date.month) {
      case 1:
        return 'Jan';
      case 2:
        return 'Feb';
      case 3:
        return 'Mar';
      case 4:
        return 'Apr';
      case 5:
        return 'May';
      case 6:
        return 'Jun';
      case 7:
        return 'Jul';
      case 8:
        return 'Aug';
      case 9:
        return 'Sept';
      case 10:
        return 'Oct';
      case 11:
        return 'Nov';
      case 12:
        return 'Dec';
    }
    return 'NA';
  }

}

