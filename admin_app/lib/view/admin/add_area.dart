
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nightwatchadmin/models/boundaries_data.dart';
import 'package:nightwatchadmin/res/colors/app_color.dart';
import 'package:nightwatchadmin/utils/extensions.dart';
import 'package:nightwatchadmin/utils/utils.dart';

import '../../res/assets/image_assets.dart';
import 'package:http/http.dart' as http;
import '../../utils/access_token_firebase.dart';
import '../auth/widgets/input_email_widget.dart';

class MapInteractivePoints extends StatefulWidget {
  @override
  _MapInteractivePointsState createState() => _MapInteractivePointsState();
}

class _MapInteractivePointsState extends State<MapInteractivePoints> {

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion(
      value: const SystemUiOverlayStyle(
          statusBarColor: AppColor.whiteColor,
          systemNavigationBarColor: AppColor.whiteColor,
          systemNavigationBarDividerColor: AppColor.whiteColor,
          systemNavigationBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.light,
          statusBarIconBrightness: Brightness.dark),
      child: Scaffold(
        backgroundColor: AppColor.whiteColor,
        appBar: AppBar(
          backgroundColor: AppColor.whiteColor,
          foregroundColor: AppColor.whiteColor,
          centerTitle: true,
          title: const Text("Add Service Area",style: TextStyle(color: AppColor.primaryColor,fontWeight: FontWeight.bold,fontSize: 18),),
          leading: IconButton(
            onPressed: (){
              Navigator.pop(context);
            },
            icon: SvgPicture.asset(ImageAssets.arrowBackIcon),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20,vertical: 10),
          child: Column(
            children: [
              Expanded(child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection("area").snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Text('Error: ${snapshot.error}');
                  }
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasData && snapshot.data!.docs.isEmpty) {
                    return const Center(
                        child: Text(
                          "No Service Area",
                          style:
                          TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                        ));
                  }
                  return SingleChildScrollView(
                    child: Wrap(
                      children: List.generate(snapshot.data!.docs.length, (index){
                        return Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: Chip(label: Text("${snapshot.data!.docs[index]['name']}",style: TextStyle(color: Colors.white),),
                            avatar: Icon(Icons.add_location,color:Colors.white,),
                            backgroundColor: AppColor.primaryColor.withOpacity(0.8),
                            deleteIcon: Icon(Icons.close,size: 20,color: Colors.white,),
                            deleteIconColor: Colors.white,
                            onDeleted: (){
                             FirebaseFirestore.instance.collection("area").doc(snapshot.data!.docs[index].id).delete();
                            },
                          ),
                        );
                      }),
                    ),
                  );
                }
              )),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(onPressed: () {
          TextEditingController searchController = TextEditingController();
          showDialog(
              context: context,

              builder: (context) {
                return Dialog(
                  backgroundColor: Colors.white,
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(15),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment:
                        CrossAxisAlignment.center,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IconButton(onPressed: (){}, icon: Icon(Icons.add,color: Colors.transparent,)),
                              "Add Service Area".apply(
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black,
                                  fontSize: 14),
                              IconButton(onPressed: (){
                                Navigator.pop(context);
                              }, icon: Icon(Icons.close,color: Colors.black,)),
                            ],
                          ),
                          "Please carefully write down the exact location name of your service area, if any spelling mistake user may not find the location"
                              .apply(
                              fontWeight: FontWeight.w400,
                              color:  Colors.black,
                              textAlign: TextAlign.center,
                              fontSize: 12),
                          Utils.height(20.h),
                          InputEmailWidget(
                            controller: searchController,
                            suffixIcon: Icon(Icons.add_circle,color: Colors.transparent,),
                            onChanged: (val){

                            },
                            label: "Service Area ",
                            hint: "Enter the service area", textInputType: TextInputType.text, readOnly: false,
                          ),
                          Utils.height(20.h),
                          Row(
                            children: [

                              Expanded(
                                  child: FilledButton(onPressed: () async{
                                    if(searchController.text.isEmpty){
                                      Utils.snackBar("Message", "Please enter the service area name");
                                      return;
                                    }

                                    FirebaseFirestore.instance.collection("area").add(
                                      {
                                        "name":searchController.text
                                      }
                                    ).then((onValue){
                                      Utils.snackBar("Message", "Added");
                                      Navigator.pop(context);
                                    }).onError((a,b){
                                      Utils.snackBar("Error", a.toString());
                                    });



                                  }, child: "Okay".apply(fontWeight: FontWeight.w500, color: Colors.white, fontSize: 18),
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
                );
              });



        },
          backgroundColor: AppColor.primaryColor,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(100)
          ),
          child: const Icon(Icons.add_location,color: Colors.white,),
        ),
      ),
    );
  }


  // Perform a search using the Geocoding API and mark the area
  // Future<void> _searchArea(String query) async {
  //   try {
  //     final LatLng? latLng = await _getLatLngFromAddress(query);
  //
  //     if (latLng != null) {
  //       // Add a marker at the search location
  //       _markers.clear();
  //       _markers.add(Marker(
  //         markerId: MarkerId(query),
  //         position: latLng,
  //         infoWindow: InfoWindow(title: query),
  //       ));
  //
  //       // Optionally add a boundary (polygon)
  //       _addBoundaryPolygon(latLng);
  //
  //       // Update the camera position to the searched location
  //       _controller?.animateCamera(CameraUpdate.newLatLngZoom(latLng, 14));
  //
  //       setState(() {});
  //     }
  //   } catch (e) {
  //     print("Error searching area: $e");
  //   }
  // }

  // Get LatLng from an address using the Geocoding API
  Future<LatLng?> _getLatLngFromAddress(String address) async {
    final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/geocode/json?address=$address&key=AIzaSyDSLRVbdacJjaRszO3pJm9h92PBKctrLU0');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      if (data['results'].isNotEmpty) {
        final location = data['results'][0]['geometry']['location'];
        final lat = location['lat'];
        final lng = location['lng'];

        return LatLng(lat, lng);
      }
    }

    return null;
  }

  // Optionally add a boundary polygon to mark the searched area


  Future<void> getGeoCodingData() async {
    String url="https://maps.googleapis.com/maps/api/geocode/json?address=CROSBIES+Antigua&key=AIzaSyDSLRVbdacJjaRszO3pJm9h92PBKctrLU0";
    final response = await http.get(Uri.parse(url)).timeout(
      const Duration(seconds: 60),
    );
    if (response.statusCode == 200) {
      var map = json.decode(response.body);
      BoundariesModel model=BoundariesModel.fromJson(map);
      log("message hmmmm ${model.results?.first.geometry?.bounds?.southwest?.lat}");
      calculateGridPoints(
          LatLng(
              model.results!.first.geometry!.viewport!.northeast!.lat??0.0,
              model.results!.first.geometry!.viewport!.northeast!.lng??0.0),

          LatLng(
              model.results!.first.geometry!.viewport!.southwest!.lat??0.0,
              model.results!.first.geometry!.viewport!.southwest!.lng??0.0), 0.001);
    } else if (response.statusCode == 404) {
      throw Exception("Not found");
    } else {
      throw Exception("Cannot get data");
    }
  }

   calculateGridPoints(LatLng northeast, LatLng southwest, double stepSize) {


    for (double lat = southwest.latitude; lat <= northeast.latitude; lat += stepSize) {
      for (double lng = southwest.longitude; lng <= northeast.longitude; lng += stepSize) {
       // _points.add(LatLng(lat, lng));
        log("message ${lat}");
      }
    }

   // _setPolygon();

  }
}

