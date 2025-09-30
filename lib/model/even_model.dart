class EvenModel {
  String? title;
  String? description;
  String? storage;
  String? url;

  EvenModel({this.title, this.description, this.storage, this.url});

  EvenModel.fromJson(Map<String, dynamic> json) {
    title = json['title'];
    description = json['description'];
    storage = json['storage'];
    url = json['url'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['title'] = this.title;
    data['description'] = this.description;
    data['storage'] = this.storage;
    data['url'] = this.url;
    return data;
  }
}
