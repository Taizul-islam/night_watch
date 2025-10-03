
import 'dart:async';
import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:badges/badges.dart' as badges;
import 'dart:ui' as ui;
import 'package:image/image.dart' as image;
import 'package:flutter/services.dart';
import 'package:flutter_animarker/flutter_map_marker_animation.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image/image.dart';
import 'package:nightwatchadmin/view/main/main_view.dart';
import 'package:nightwatchadmin/view_models/controller/main/main_view_controller.dart';
class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final control=Get.put(MainViewController());
  bool _added = false;
  Map<MarkerId, Marker> markers = {};
  BitmapDescriptor bitmapDescriptor2=BitmapDescriptor.defaultMarker;
  BitmapDescriptor bitmapDescriptor1=BitmapDescriptor.defaultMarker;
  BitmapDescriptor bitmapDescriptor3=BitmapDescriptor.defaultMarker;
  CameraPosition _lastCameraPosition = CameraPosition(
    target: LatLng(17.0748043, -61.8216604), // Default camera position
    zoom: 15.47,
  );
  @override
  void initState() {
    getMapStyle();
    getMarkerIcons();
    super.initState();
  }
  var mapStyle = "";
  void getMapStyle() {
    rootBundle.loadString('assets/style.json').then((string) {
      mapStyle = string;
    });
  }
  @override
  Widget build(BuildContext context) {
    return  StreamBuilder(
      stream: FirebaseFirestore.instance.collection("homes").where("status",isEqualTo: "Complete").snapshots(),
      builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
        return StreamBuilder(
          stream: FirebaseFirestore.instance.collection("security").where("type",isEqualTo: 2).where("status",isEqualTo: "Complete").snapshots(),
          builder: (context, snapshot1) {

            if(snapshot.connectionState==ConnectionState.waiting||snapshot1.connectionState==ConnectionState.waiting){
              return Center(
                child: CircularProgressIndicator(),
              );
            }

            if (_added) {
              mymap(snapshot,snapshot1);
            }
            if (!snapshot1.hasData&&!snapshot.hasData) {
              return Center(child: CircularProgressIndicator());
            }
            return GetBuilder<MainViewController>(
              builder: (control) {
                return Stack(
                  children: [
                    GoogleMap(
                      mapType: control.style.value,
                      initialCameraPosition: _lastCameraPosition,
                      //initialCameraPosition: kSantoDomingo,
                      markers:  Set<Marker>.of(markers.values),
                      onCameraMove: (CameraPosition position) {
                        // Update the last camera position on camera move
                        _lastCameraPosition = position;
                      },
                      onMapCreated: (GoogleMapController controlle) async {

                        _added = true;

                        // await controlle.animateCamera(CameraUpdate.newCameraPosition(CameraPosition(target: LatLng(
                        //   17.0748043,
                        //   -61.8216604,),
                        //     zoom: 15.5)));




                        //await _controller.setMapStyle(mapStyle);
                         getMarkers(snapshot.data!.docs,snapshot1.data!.docs);

                      },
                    ),
                    Positioned(
                      top: 110,
                      right: 20,
                      child: CircleAvatar(
                        backgroundColor: Colors.grey.withOpacity(0.4),
                        child: IconButton(
                          onPressed: (){
                            Get.offAll(MainView(userType: control.userTypeId.value),transition: Transition.fade,duration: Duration(milliseconds: 10));
                          },
                          icon: Icon(Icons.refresh),
                        ),
                      ),
                    )
                  ],
                );
              }
            );
          }
        );
      },
    );
  }

  Future<void> mymap(AsyncSnapshot<QuerySnapshot> snapshot,AsyncSnapshot<QuerySnapshot> snapshot1) async {
    // await _controller.animateCamera(CameraUpdate.newCameraPosition(CameraPosition(target: LatLng(
    //   control.lat.value,
    //   control.lng.value,),zoom: 14.5)));
    getMarkers(snapshot.data!.docs,snapshot1.data!.docs);
  }

  getMarkerIcons() async{
    bitmapDescriptor1=await getBitmapDescriptorFromAssetBytes("assets/images/security_marker.png", 40);
    bitmapDescriptor2=await getBitmapDescriptorFromAssetBytes("assets/images/home_emer_marker.png", 40);
    bitmapDescriptor3=await getBitmapDescriptorFromAssetBytes("assets/images/home_marker.png", 40);
    setState(() {

    });

  }


  void getMarkers(List<QueryDocumentSnapshot<Object?>> docs,List<QueryDocumentSnapshot<Object?>> docs1) async{
    final now = DateTime.now();
    final shiftDate = now.hour < 6
        ? now.subtract(const Duration(days: 1))
        : now;

    final shiftDateString = "${shiftDate.year}-${shiftDate.month.toString().padLeft(2, '0')}-${shiftDate.day.toString().padLeft(2, '0')}";
    for(var doc in docs){
      final data = doc.data() as Map<String, dynamic>;
      if(data.containsKey("has_emergency")){
        MarkerId markerId = MarkerId(doc.id);
        // final dailyVisitDoc = await FirebaseFirestore.instance
        //     .collection('homes')
        //     .doc(doc.id)
        //     .collection('dailyVisits')
        //     .doc(shiftDateString)
        //     .get();
        // var count=dailyVisitDoc.exists ? dailyVisitDoc.get('visitCount') : 0;

        final Uint8List markerIcon = await createCustomMarker("$count");
        if(doc['has_emergency']==1){
          Marker marker = Marker(
              markerId: markerId,
              infoWindow: InfoWindow(
                  title: doc['client'],
                  snippet: doc['name']
              ),
              icon: bitmapDescriptor2,
              position: LatLng(doc['lat'].toDouble(),doc['lng'].toDouble()));
          markers[markerId] = marker;
        }
        // else if(count==0){
        //   Marker marker = Marker(
        //       markerId: markerId,
        //       infoWindow: InfoWindow(
        //           title: doc['client'],
        //           snippet: doc['name']
        //       ),
        //       icon: bitmapDescriptor3,
        //       position: LatLng(doc['lat'].toDouble(),doc['lng'].toDouble()));
        //   markers[markerId] = marker;
        // }
        else{
          Marker marker = Marker(
              markerId: markerId,
              infoWindow: InfoWindow(
                title: doc['client'],
                snippet: doc['name'],
              ),
              icon: bitmapDescriptor3,
              position: LatLng(doc['lat'].toDouble(),doc['lng'].toDouble()));

          markers[markerId] = marker;
        }
      }



    }
    for(var doc in docs1){
        MarkerId markerId = MarkerId(doc.id);
        Marker marker = Marker(
            markerId: markerId,
            infoWindow: InfoWindow(
                title: doc['name']
            ),
            icon: bitmapDescriptor1,
            position: LatLng(doc['lat'].toDouble(),doc['lng'].toDouble()));

        markers[markerId] = marker;
      }


  }


  Future<Uint8List> getBytesFromAsset(String path, int width) async {
    ByteData data = await rootBundle.load(path);
    ui.Codec codec = await ui.instantiateImageCodec(data.buffer.asUint8List(),
        targetWidth: width);
    ui.FrameInfo fi = await codec.getNextFrame();
    return (await fi.image.toByteData(format: ui.ImageByteFormat.png))!
        .buffer
        .asUint8List();
  }

  Future<BitmapDescriptor> getBitmapDescriptorFromAssetBytes(
      String path, int width) async {
    final Uint8List imageData = await getBytesFromAsset(path, width);
    return BitmapDescriptor.bytes(imageData);
  }

  Future<Uint8List> createCustomMarker(String count) async {
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder);
    const double size = 50.0; // Overall marker size

    final Paint paintPurple = Paint()..color = Colors.purple; // Purple background
    final Paint paintWhite = Paint()..color = Colors.white;   // White foreground

    // Draw the purple background circle
    canvas.drawCircle(
      Offset(size / 2, size / 2 - 5), // Center for purple circle
      18, // Larger radius for purple background
      paintPurple,
    );
    final Path path = Path();
    path.moveTo(size / 2 - 17, size / 2 - 5); // Left point of triangle
    path.lineTo(size / 2 + 17, size / 2 - 5); // Right point of triangle
    path.lineTo(size / 2, size + 10);         // Bottom point of triangle (adjusted for size)
    path.close();
    canvas.drawPath(path, paintPurple);
    // Draw the white circle on top, slightly smaller with margin
    canvas.drawCircle(
      Offset(size / 2, size / 2 - 5), // Same center for white circle
      16, // Smaller radius for white circle
      paintWhite,
    );

    // Draw the number text on top of the white circle
    final TextPainter textPainter = TextPainter(
      text: TextSpan(
        text: count,
        style: const TextStyle(
          color: Colors.black, // Text color for visibility on white
          fontSize: 18,        // Font size adjusted for the smaller circle
          fontWeight: FontWeight.bold,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(size / 2 - textPainter.width / 2, size / 2 - textPainter.height / 2 - 5));

    // Adjusted triangle dimensions for bottom


    // Convert to image
    final ui.Picture picture = recorder.endRecording();
    final ui.Image image = await picture.toImage(size.toInt(), size.toInt() + 20); // Adjusted height for the triangle
    final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }



}



