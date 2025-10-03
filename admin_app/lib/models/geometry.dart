


import 'package:nightwatchadmin/models/place.dart';

class GeometryHmm{
  Place? place;

  GeometryHmm(this.place);

  GeometryHmm.fromJson(Map<String, dynamic> json) {
    place = Place.fromJson(json['location']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['location'] = this.place;
    return data;
  }
}