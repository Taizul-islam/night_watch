import 'dart:async';
import 'dart:convert';
import 'dart:developer';


import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:geolocator/geolocator.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'package:http/http.dart' as http;
import 'package:nightwatch/res/colors/app_color.dart';
import 'package:nightwatch/utils/extensions.dart';
import 'package:nightwatch/utils/utils.dart';
import 'package:nightwatch/view/widget/common_button.dart';
import 'package:sliding_up_panel/sliding_up_panel.dart';

import '../../../custom_package/map_picker/map_picker.dart';
import '../../../models/final_lat_lng.dart';
import '../../../models/google_data.dart';
import '../../../models/place_data.dart';
import '../../../res/assets/image_assets.dart';

class MapPage extends StatefulWidget {
  final String? kk;
  final String? name;
  final double? lat;
  final double? lng;
  final String? area;
  const MapPage({super.key,this.name,this.kk,this.lng,this.lat,this.area});

  @override
  AddAddressFromMapState createState() => AddAddressFromMapState();
}

class AddAddressFromMapState extends State<MapPage> {
  PanelController panelController=PanelController();
  MapPickerController mapPickerController = MapPickerController();
  Completer<GoogleMapController> mapController = Completer();

  GoogleMapController? googleMapController;
  String address = "";
  String lebel="";
  var location="";
  var apartment="";
  var note="";
  bool correctAddress=false;
  bool loading=false;
  bool enabled=true;
  double minHeight=170.0;
  bool willApear=false;
  Position? currentPosition;
  var geoLocator=Geolocator();
  var style=MapType.satellite;
 late CameraPosition cameraPosition;
  bool show_dialog=false;
  bool serviceEnabled=false;
  final noteController=TextEditingController();
  final apartmentController=TextEditingController();
  void locatePosition() async{

    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      //showToast("location_service".tr);
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        //showToast("location_denied".tr);
      }
    }

    if (permission == LocationPermission.deniedForever) {
      //showToast("location_permanent".tr);
    }
    Position position=await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
    currentPosition=position;
    LatLng latLngPosition=LatLng(position.latitude, position.longitude);
    CameraPosition cameraPosition= CameraPosition(target: latLngPosition,zoom: 17);
     googleMapController!.animateCamera(CameraUpdate.newCameraPosition(cameraPosition));
    noteController.text=widget.name??"";
    setState(() {

    });
  }
  Future<void> goToPlace(FinalLatLng placeID)async{
    googleMapController!.animateCamera(CameraUpdate.newCameraPosition(CameraPosition(target: LatLng(placeID.geometryHmm!.place!.lat!,placeID.geometryHmm!.place!.lng!),zoom: 17)));
  }
  double _panelHeightOpen = 0;
  double _panelHeightClosed = 120.0;
  final focusNode=FocusNode();
  @override
  void initState() {
    super.initState();
    setValue();

  }
  setValue(){
    cameraPosition = CameraPosition(
      target: LatLng(widget.lat==null?17.107241:widget.lat??0.0,widget.lng==null?-61.819479:widget.lng??0.0),
      zoom: 17,
    );
    noteController.text=widget.name??"";
    if(widget.lat==null){
      locatePosition();
    }
    setState(() {

    });


  }

  @override
  Widget build(BuildContext context) {
    _panelHeightOpen = getDeviceType()=="ipad"?400:350;
    return  AnnotatedRegion(
      value: SystemUiOverlayStyle(
          statusBarBrightness: Brightness.dark,
          statusBarColor: Colors.transparent
      ),
      child: Scaffold(
        body: Stack(
          children: [
            SlidingUpPanel(
              controller: panelController,
              parallaxEnabled: true,
              parallaxOffset: 0.5,
              maxHeight: _panelHeightOpen,
              minHeight: _panelHeightClosed,
              panelBuilder: (sc) => Scaffold(body: _panel(sc)),
              borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(18.0),
                  topRight: Radius.circular(18.0)),
              body: MapPicker(
                iconWidget: Image.asset("assets/images/home_marker.png",height: 40,),
                showDialog: show_dialog,
                mapPickerController: mapPickerController,
                child: GoogleMap(
                  mapType: style,
                  myLocationButtonEnabled: true,
                  zoomControlsEnabled: true,
                  mapToolbarEnabled: true,
                  initialCameraPosition: cameraPosition,
                  onMapCreated: (GoogleMapController controller) async {
                    mapController.complete(controller);
                    googleMapController=controller;
                    //locatePosition();
                  },
                  onCameraMoveStarted: () {
                    mapPickerController.mapMoving!();


                  },
                  onCameraMove: (cameraPosition) {
                    this.cameraPosition = cameraPosition;
                  },
                  onCameraIdle: () async {
                    mapPickerController.mapFinishedMoving!();

                    setState(() {
                      loading=true;
                    });
                    address = await getGeoCodingData(cameraPosition.target.latitude, cameraPosition.target.longitude);
                    log("message address ${address} ${widget.area}");
                    setState(()  {
                      show_dialog=false;
                      apartmentController.text=address;
                      loading=false;
                      _panelHeightOpen=getDeviceType()=="ipad"?450:400;
                      panelController.open();
                      correctAddress=true;
                      enabled=true;
                    });
                    // if(address.toLowerCase().contains("cedar")){
                    //   setState(()  {
                    //     show_dialog=false;
                    //     apartmentController.text=address;
                    //     loading=false;
                    //     _panelHeightOpen=400;
                    //     panelController.open();
                    //     correctAddress=true;
                    //     enabled=true;
                    //   });
                    // }else{
                    //   show_dialog=false;
                    //   address="Out of service area";
                    //   apartmentController.text="Out of service area";
                    //   loading=false;
                    //   _panelHeightOpen=400;
                    //   panelController.open();
                    //   correctAddress=true;
                    //   enabled=false;
                    //   setState(() {
                    //
                    //   });
                    // }





                  },
                ),
              ),
            ),
            Positioned(
                top: MediaQuery.of(context).viewPadding.top+10,
                left: 15,
                right: 15,
                child: Container(
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: Colors.white
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: (){
                          Navigator.pop(context);
                        },
                        icon: SvgPicture.asset(ImageAssets.arrowBackIcon),
                      ),
                      Expanded(child: TypeAheadField(
                        hideOnLoading: true,
                        focusNode: focusNode,
                        controller: TextEditingController(),
                        builder: (context, controller, focusNode) => TextField(
                          controller: controller,
                          focusNode: focusNode,
                          autofocus: false,
                          onTap: (){
                            panelController.close();
                          },

                          style: DefaultTextStyle.of(context)
                              .style
                              .copyWith(fontStyle: FontStyle.normal),
                          decoration:  InputDecoration(
                              border: InputBorder.none,
                              hintText: "Search location",
                              hintStyle: GoogleFonts.inter(textStyle:TextStyle(fontSize: getDeviceType()=="ipad"?20:12,fontStyle: FontStyle.normal)),
                              contentPadding: EdgeInsets.symmetric(horizontal: 20)
                          ),
                        ),


                        decorationBuilder: (context, child) => Material(
                          type: MaterialType.card,
                          elevation: 4,
                          borderRadius: BorderRadius.circular(10),
                          child: child,
                        ),
                        itemBuilder: (context, PlaceSearch? suggestion) => ListTile(
                          title: Text("${suggestion!.description}"),
                        ), onSelected: (PlaceSearch? suggestion) async{
                          focusNode.unfocus();

                        FinalLatLng finallatlng= await getPlace(suggestion!.placeId!);
                        await goToPlace(finallatlng);

                      }, suggestionsCallback: (String search) async {
                        return await getAutocompleteData(search);
                      },

                      )),

                      IconButton(onPressed: (){

                          locatePosition();

                      }, icon: Icon(Icons.my_location)),
                      PopupMenuButton<int>(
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
                              child: Text("normal")
                          ),
                          PopupMenuItem(
                              value: 3,
                              // row has two child icon and text
                              child:  Text("satellite")
                          ),
                          PopupMenuItem(
                              value: 4,
                              // row has two child icon and text
                              child: Text("terrain")
                          ),
                          PopupMenuItem(
                              value: 5,
                              // row has two child icon and text
                              child: Text("hybrid")
                          ),
                        ],
                        offset: Offset(0, 20),
                        color: Colors.white,
                        elevation: 4,
                        onSelected: (val){
                          if(val==1){
                            style=MapType.none;

                          }
                          if(val==2){
                            style=MapType.normal;

                          }
                          if(val==3){
                            style=MapType.satellite;

                          }
                          if(val==4){
                            style=MapType.terrain;

                          }if(val==5){
                            style=MapType.hybrid;

                          }

                          setState(() {

                          });



                        },
                      ),



                    ],
                  ),
                ))
          ],
        ),
      ),
    );

  }


  Future<List<PlaceSearch>> getAutocompleteData(String search) async {
    String url="https://maps.googleapis.com/maps/api/place/autocomplete/json?input=$search&components=country:atg&types=geocode&key=AIzaSyCeEwDmbNF6cQhQE8-EGpSxybw_xfm4XE4";
    final response = await http.get(Uri.parse(url)).timeout(
      const Duration(seconds: 60),
    );
    if (response.statusCode == 200) {
      var json = jsonDecode(response.body);
      var jsonResults=json['predictions'] as List;
      return jsonResults.map((e) => PlaceSearch.fromJson(e)).toList();
    } else if (response.statusCode == 404) {
      throw Exception("Not found");
    } else {
      throw Exception("Cannot get data");
    }
  }
  Future<FinalLatLng> getPlace(String placeID) async {
    String url="https://maps.googleapis.com/maps/api/place/details/json?place_id=$placeID&key=AIzaSyCeEwDmbNF6cQhQE8-EGpSxybw_xfm4XE4";
    final response = await http.get(Uri.parse(url)).timeout(
      const Duration(seconds: 60),
    );
    if (response.statusCode == 200) {
      var json = jsonDecode(response.body);
      var jsonResults=json['result'] as Map<String,dynamic>;
      return FinalLatLng.fromJson(jsonResults);
    } else if (response.statusCode == 404) {
      throw Exception("Not found");
    } else {
      throw Exception("Cannot get data");
    }
  }
  Future<String> getGeoCodingData(double lat,double lng) async {
    String url="https://maps.googleapis.com/maps/api/geocode/json?latlng=$lat,$lng&key=AIzaSyDSLRVbdacJjaRszO3pJm9h92PBKctrLU0&sensor=false";
    final response = await http.get(Uri.parse(url)).timeout(
      const Duration(seconds: 60),
    );
    if (response.statusCode == 200) {
      var map = json.decode(response.body);

      log("message address ${map}");
      String _formattedAddress = map["results"][0]["formatted_address"];
      GoogleData modelObject = GoogleData.fromJson(map);
      return _formattedAddress;
    } else if (response.statusCode == 404) {
      throw Exception("Not found");
    } else {
      throw Exception("Cannot get data");
    }
  }
  Widget _panel(ScrollController sc) {
    return MediaQuery.removePadding(
      removeTop: true,
      context: context, child: ListView(
      controller: sc,
      padding: EdgeInsets.symmetric(horizontal: 24),
      children: <Widget>[
        SizedBox(
          height: 12.0,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Container(
              width: 30,
              height: 5,
              decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.all(Radius.circular(12.0))),
            ),
          ],
        ),
        SizedBox(
          height: 10.0,
        ),
        Center(child: "Home Details".apply(fontWeight: FontWeight.w500, color: Colors.black, fontSize: getDeviceType()=="ipad"?20:15),),
        SizedBox(height: 10,),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(Icons.location_on),
            SizedBox(width: 10,),
            Expanded(
              child:"$address".apply( fontWeight: FontWeight.w600,
                fontSize: getDeviceType()=="ipad"?20:14.0,
                color: Colors.black,),
            ),
          ],
        ),
        correctAddress==true?SizedBox(
          height: 10.0,
        ):SizedBox(),
        correctAddress==true?Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            "Address".apply( fontSize:getDeviceType()=="ipad"?20: 16,
              fontWeight: FontWeight.w500,
              color: Colors.black,),
            SizedBox(
              height: 10,
            ),
            TextFormField(
              keyboardType: TextInputType.name,
              controller: apartmentController,
                style: GoogleFonts.inter(textStyle:TextStyle(fontWeight: FontWeight.w400,fontSize: getDeviceType()=="ipad"?20:13,color: Colors.black)),
              decoration: InputDecoration(
                isDense: true,
                hintText: "Enter your address",
                hintStyle: GoogleFonts.inter(textStyle:TextStyle(fontWeight: FontWeight.w400,fontSize: getDeviceType()=="ipad"?20:14,color: Colors.black)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5),
                    borderSide: BorderSide(color: Colors.black,width: 1.5)
                ),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5),
                    borderSide: BorderSide(color: Color(0xFFD1D1D1),width: 1.5)
                ),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5),
                    borderSide: BorderSide(color: Color(0xFFD1D1D1),width: 1.5)
                ),
              ),
              onTap: (){
                setState(() {
                  willApear=true;
                });
              },

            ),
            SizedBox(height: 8,),
            "House Name".apply(fontSize: getDeviceType()=="ipad"?20:13,
              fontWeight: FontWeight.w500,
              color: Colors.black,),

            SizedBox(
              height: 8,
            ),
            TextFormField(
              keyboardType: TextInputType.name,
              controller: noteController,
              style: GoogleFonts.inter(textStyle:TextStyle(fontWeight: FontWeight.w400,fontSize: getDeviceType()=="ipad"?20:13,color: Colors.black)),
              decoration: InputDecoration(
                isDense: true,
                hintText: "Enter your house name",
                hintStyle: GoogleFonts.inter(textStyle:TextStyle(fontWeight: FontWeight.w400,fontSize: getDeviceType()=="ipad"?20:13,color: Colors.black)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5),
                    borderSide: BorderSide(color: Colors.black,width: 1.5)
                ),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5),
                    borderSide: BorderSide(color: Color(0xFFD1D1D1),width: 1.5)
                ),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5),
                    borderSide: BorderSide(color: Color(0xFFD1D1D1),width: 1.5)
                ),
              ),
              onTap: (){
                setState(() {
                  willApear=true;
                });
              },
            ),


          ],
        ):SizedBox(),
        const SizedBox(
          height: 8,
        ),
        CommonButton(onPressed:enabled? () async {
          if(apartmentController.text.isEmpty||noteController.text.isEmpty){
            Utils.snackBar("Message", "Address and house name fields are required.");
            return;
          }
          if(cameraPosition.target.latitude==17.107241||cameraPosition.target.longitude==-61.819479){
            Utils.snackBar("Message", "Please adjust the map to set your home location.");
            return;
          }
          setState(() {
            loading=true;
            enabled=false;

          });
          var d=await FirebaseFirestore.instance.collection("user").doc(FirebaseAuth.instance.currentUser!.uid).get();
          if(widget.name!=null){
            CollectionReference users = FirebaseFirestore.instance.collection('homes');
            users.doc(widget.kk).update({
              "lat":cameraPosition.target.latitude??0.0,
              "lng":cameraPosition.target.longitude??0.0,
              "address":address,
              "name":noteController.text,
              "client":d['name'],
              "uid":FirebaseAuth.instance.currentUser!.uid,
            }).then((value) {
              setState(() {
                loading=false;
                enabled=true;

              });
              Utils.snackBar("Message", "Home updated");
              Navigator.of(context).pop();
            }).catchError((onError){
              setState(() {
                loading=false;
                enabled=true;

              });
              log("message $onError");
              Utils.snackBar("Error", "$onError");
            });
          }else{
            var keykey = FirebaseFirestore.instance.collection('homes').doc();
            CollectionReference users = FirebaseFirestore.instance.collection('homes');
            users.doc(keykey.id).set({
              "lat":cameraPosition.target.latitude??0.0,
              "lng":cameraPosition.target.longitude??0.0,
              "address":address,
              "name":noteController.text,
              "uid":FirebaseAuth.instance.currentUser!.uid,
              "has_emergency":0,
              "client":d['name'],
              "accepted":[],
              "arrived":false,
              "near":false,
              "status":"Pending",
              "doc_id":keykey.id,
              "token":d['token'],
              "type":"",
              "start_time":Timestamp.now().millisecondsSinceEpoch,
            }).then((value) {
              setState(() {
                loading=false;
                enabled=true;

              });
              Utils.snackBar("Message", "Home successfully added.");
              Navigator.of(context).pop();
            }).catchError((onError){
              setState(() {
                loading=false;
                enabled=true;

              });
              log("message $onError");
              Utils.snackBar("Error", "$onError");
            });
          }

        }:null, loading: loading, btnName: "Save", btnColor: AppColor.primaryColor, elevation: 10, txtColor: Colors.white),
      ],
    ),);
  }

}
