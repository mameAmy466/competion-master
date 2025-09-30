class ClassementCandidatModel {
  bool? status;
  List<Data>? data;

  ClassementCandidatModel({this.status, this.data});

  ClassementCandidatModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['data'] != null) {
      data = <Data>[];
      json['data'].forEach((v) {
        data!.add(new Data.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Data {
  int? candidatId;
  String? moyenne;
  String? desc;
  String? fullname;
  String? firstname;
  String? lastname;
  String? image;
  String? pays;
  int? position;
  String? color;

  Data(
      {this.candidatId,
        this.moyenne,
        this.desc,
        this.fullname,
        this.firstname,
        this.lastname,
        this.image,
        this.pays,
        this.position,
        this.color});

  Data.fromJson(Map<String, dynamic> json) {
    candidatId = json['candidat_id'];
    moyenne = json['moyenne'];
    desc = json['desc'];
    fullname = json['fullname'];
    firstname = json['firstname'];
    lastname = json['lastname'];
    image = json['image'];
    pays = json['pays'];
    position = json['position'];
    color = json['color'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['candidat_id'] = this.candidatId;
    data['moyenne'] = this.moyenne;
    data['desc'] = this.desc;
    data['fullname'] = this.fullname;
    data['firstname'] = this.firstname;
    data['lastname'] = this.lastname;
    data['image'] = this.image;
    data['pays'] = this.pays;
    data['position'] = this.position;
    data['color'] = this.color;
    return data;
  }
}
