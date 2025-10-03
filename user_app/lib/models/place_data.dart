class PlaceSearch{
   String? description;
   String? placeId;

   PlaceSearch(this.description, this.placeId);

   PlaceSearch.fromJson(Map<String, dynamic> json) {
     description = json['description'];
     placeId = json['place_id'];
   }

   Map<String, dynamic> toJson() {
     final Map<String, dynamic> data = new Map<String, dynamic>();
     data['description'] = this.description;
     data['place_id'] = this.placeId;
     return data;
   }
}