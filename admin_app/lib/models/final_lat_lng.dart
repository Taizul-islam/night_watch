


import 'geometry.dart';

class FinalLatLng{
  GeometryHmm? geometryHmm;
  FinalLatLng(this.geometryHmm);

  FinalLatLng.fromJson(Map<String, dynamic> json) {
    geometryHmm = GeometryHmm.fromJson(json['geometry']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['geometry'] = geometryHmm;
    return data;
  }
}