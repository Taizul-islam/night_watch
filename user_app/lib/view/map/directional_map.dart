import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map_math/flutter_geo_math.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:google_map_polyline_new/google_map_polyline_new.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart' as loc;
import 'dart:ui' as ui;

import '../../res/assets/image_assets.dart';
import '../../res/colors/app_color.dart';
import '../../view_models/controller/main/main_view_controller.dart';

class DirectionalMap extends StatefulWidget {
  final String userImage;
  final String userName;
  final String docID;



  const DirectionalMap({super.key, required this.userImage, required this.userName, required this.docID});
  @override
  DirectionalMapState createState() => DirectionalMapState();
}

class DirectionalMapState extends State<DirectionalMap> {
  final loc.Location location = loc.Location();
  late GoogleMapController _controller;
  bool _added = false;
  final control=Get.put(MainViewController());
  BitmapDescriptor bitmapDescriptor1=BitmapDescriptor.defaultMarker;
  BitmapDescriptor bitmapDescriptor2=BitmapDescriptor.defaultMarker;

  @override
  void initState() {
    getMarkers();
    super.initState();
  }
  getMarkers() async{
   bitmapDescriptor1=await getBitmapDescriptorFromAssetBytes("assets/images/security_marker.png", 40);
   bitmapDescriptor2=await getBitmapDescriptorFromAssetBytes("assets/images/home_emer_marker.png", 40);
   setState(() {

   });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: StreamBuilder(
          stream: FirebaseFirestore.instance.collection("alert").where("user_uid",isEqualTo: FirebaseAuth.instance.currentUser?.uid).where("status",isEqualTo: "Accepted").snapshots(),
          builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
            if (_added) {
              mymap(snapshot);
            }
            if (!snapshot.hasData) {
              return Center(child: CircularProgressIndicator());
            }
            return Column(
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      GetBuilder<MainViewController>(
                        builder: (con) {
                          return GoogleMap(
                            mapType: MapType.satellite,
                            polylines: Set<Polyline>.of(polylines.values),
                            markers: Set<Marker>.of(markers.values),
                            initialCameraPosition: CameraPosition(
                                target: LatLng(
                                  snapshot.data!.docs[0]['home_lat'],
                                  snapshot.data!.docs[0]['home_lng'],
                                ),
                                zoom: 14.47),
                            onMapCreated: (GoogleMapController controller) async {

                                _controller = controller;
                                _added = true;

                             // await _controller.setMapStyle(mapStyle);
                              getPolylinesWithLocation(
                                  snapshot.data!.docs[0]['sec_lat'],
                                  snapshot.data!.docs[0]['sec_lng'],
                                  snapshot.data!.docs[0]['home_lat'],
                                  snapshot.data!.docs[0]['home_lng'],
                                  snapshot.data!.docs[0]['user_uid'],
                                  snapshot.data!.docs[0]['sec_uid'],
                                 );
                              getDistance(snapshot.data!.docs[0]['sec_lat'],
                                  snapshot.data!.docs[0]['sec_lng'],
                                  snapshot.data!.docs[0]['home_lat'],
                                  snapshot.data!.docs[0]['home_lng']);

                            },
                          );
                        }
                      ),
                      Positioned(
                        top:MediaQuery.of(context).viewPadding.top+10,
                        left: 24,
                        child: CircleAvatar(
                          child: IconButton(
                            onPressed: (){
                              Navigator.pop(context);
                            },
                            icon: SvgPicture.asset(ImageAssets.arrowBackIcon),
                          ),
                        ),
                      ),
                      Positioned(
                        top:MediaQuery.of(context).viewPadding.top+10,
                        right: 24,
                        child: CircleAvatar(
                          child: SizedBox(
                            child: PopupMenuButton<int>(
                              iconSize: 20,
                              itemBuilder: (context) => [
                                // popupmenu item 1
                                PopupMenuItem(
                                    value: 1,
                                    // row has two child icon and text.
                                    child:  Text("None")

                                ),
                                // popupmenu item 2
                                PopupMenuItem(
                                    value: 2,
                                    // row has two child icon and text
                                    child: Text("Normal")
                                ),
                                PopupMenuItem(
                                    value: 3,
                                    // row has two child icon and text
                                    child:  Text("Satellite")
                                ),
                                PopupMenuItem(
                                    value: 4,
                                    // row has two child icon and text
                                    child: Text("Terrain")
                                ),
                                PopupMenuItem(
                                    value: 5,
                                    // row has two child icon and text
                                    child: Text("Hybrid")
                                ),
                              ],
                              offset: Offset(0, 20),
                              color: Colors.white,
                              elevation: 4,
                              onSelected: (val){
                                if(val==1){
                                  control.setGoogleMapStyle(MapType.none);

                                }
                                if(val==2){
                                  control.setGoogleMapStyle(MapType.normal);

                                }
                                if(val==3){
                                  control.setGoogleMapStyle(MapType.satellite);

                                }
                                if(val==4){
                                  control.setGoogleMapStyle(MapType.terrain);

                                }if(val==5){
                                  control.setGoogleMapStyle(MapType.hybrid);

                                }




                              },
                            ),
                          ),
                        ),
                      )
                    ],
                  ),
                ),

                Container(
                  height: 80,
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(onPressed: (){}, icon: Icon(Icons.add_circle,color: Colors.transparent,)),
                      Text("Distance : ${distance.toInt()} Meters",style: TextStyle(color: AppColor.primaryColor,fontSize: 20,fontWeight: FontWeight.bold),),
                      IconButton(onPressed: (){
                        setState(() {

                        });
                      }, icon: Icon(Icons.refresh,color: Colors.black,)),
                    ],
                  ),
                )
              ],
            );
          },
        ));
  }

  var distance=0.0;


  getDistance(double lat1, double lng1, double lat2, double lng2){
    distance= FlutterMapMath().distanceBetween(lat1, lng1, lat2, lng2, "meters");
  }

  Future<void> mymap(AsyncSnapshot<QuerySnapshot> snapshot) async {
    getPolylinesWithLocation(
        snapshot.data!.docs[0]['sec_lat'],
        snapshot.data!.docs[0]['sec_lng'],
        snapshot.data!.docs[0]['home_lat'],
        snapshot.data!.docs[0]['home_lng'],
      snapshot.data!.docs[0]['user_uid'],
      snapshot.data!.docs[0]['sec_uid'],);

    getDistance(snapshot.data!.docs[0]['sec_lat'],
        snapshot.data!.docs[0]['sec_lng'],
        snapshot.data!.docs[0]['home_lat'],
        snapshot.data!.docs[0]['home_lng']);
  }
  var mapStyle = "";
  void getMapStyle() {
    rootBundle.loadString('assets/style.json').then((string) {
      mapStyle = string;
    });
  }

  List<Marker> marker = [];
  Map<MarkerId, Marker> markers = {};
  Map<PolylineId, Polyline> polylines = <PolylineId, Polyline>{};
  GoogleMapPolyline googleMapPolyline =
  GoogleMapPolyline(apiKey: "AIzaSyCEKvayFxhKmgCTnmh4EP1qTl2nxzsUsog");

  getPolylinesWithLocation(double salonlat, double salonLng, double userLat, double userLng,String markerIdOfSec,String markerIdOfHome) async {
    _addMarker(
        LatLng(salonlat, salonLng), markerIdOfSec,bitmapDescriptor1);

    _addMarker(LatLng(userLat, userLng), markerIdOfHome,
        bitmapDescriptor2);
    List<LatLng>? _coordinates =
    await googleMapPolyline.getCoordinatesWithLocation(
        origin: LatLng(userLat, userLng),
        destination: LatLng(salonlat, salonLng),
        mode: RouteMode.driving);


      polylines.clear();

    List<LatLng> list = [];
    final LatLng shopLatLng = LatLng(userLat, userLng);
    list.add(shopLatLng);
    final LatLng customer = LatLng(salonlat, salonLng);
    list.add(customer);
    LatLngBounds bound = boundsFromLatLngList(list);

    CameraUpdate u2 = CameraUpdate.newLatLngBounds(bound, 100);
    _controller.animateCamera(u2);
    _addPolyline(_coordinates);
  }
  List<List<PatternItem>> patterns = <List<PatternItem>>[
    <PatternItem>[], //line
    <PatternItem>[PatternItem.dash(30.0), PatternItem.gap(20.0)], //dash
    <PatternItem>[PatternItem.dot, PatternItem.gap(10.0)], //dot
    <PatternItem>[
      //dash-dot
      PatternItem.dash(30.0),
      PatternItem.gap(30.0),
      PatternItem.dot,
      PatternItem.gap(30.0)
    ],
  ];
  int _polylineCount = 1;
  _addPolyline(List<LatLng>? _coordinates) {
    PolylineId id = PolylineId("poly$_polylineCount");
    Polyline polyline = Polyline(
        polylineId: id,
        patterns: patterns[0],
        color: Colors.red,
        points: _coordinates!,
        width: 4,
        onTap: () {});


      polylines[id] = polyline;
      _polylineCount++;

      if(mounted){
        setState(() {

        });
      }

  }

  LatLngBounds boundsFromLatLngList(List<LatLng> list) {
    double? x0, x1, y0, y1;
    for (LatLng latLng in list) {
      if (x0 == null || x1 == null || y0 == null || y1 == null) {
        x0 = x1 = latLng.latitude;
        y0 = y1 = latLng.longitude;
      } else {
        if (latLng.latitude > x1) x1 = latLng.latitude;
        if (latLng.latitude < x0) x0 = latLng.latitude;
        if (latLng.longitude > y1) y1 = latLng.longitude;
        if (latLng.longitude < y0) y0 = latLng.longitude;
      }
    }

    return LatLngBounds(
        northeast: LatLng(x1!, y1!), southwest: LatLng(x0!, y0!));
  }

  _addMarker(LatLng position, String id, BitmapDescriptor bit) async {
    MarkerId markerId = MarkerId(id);
    Marker marker = Marker(
        markerId: markerId,
        icon: bit,
        position: position);

      markers[markerId] = marker;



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




}