

class FAQ {
  String? title;
  String? description;
  bool expanded=false;

  FAQ({this.title, this.description,this.expanded=false});

  FAQ.fromJson(Map<String, dynamic> json) {
    title = json['title'];
    description = json['description'];
    expanded=false;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['title'] = this.title;
    data['description'] = this.description;
    return data;
  }
}