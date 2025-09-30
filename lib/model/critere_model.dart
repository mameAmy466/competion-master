class CritereModel {
  bool? status;
  List<ResultCritereModel>? result;

  CritereModel({this.status, this.result});

  CritereModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['result'] != null) {
      result = <ResultCritereModel>[];
      json['result'].forEach((v) {
        result!.add(new ResultCritereModel.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    if (this.result != null) {
      data['result'] = this.result!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ResultCritereModel {
  int? id;
  int? concoursId;
  String? name;
  String? indicateur;
  int? bareme;

  ResultCritereModel({this.id, this.concoursId, this.name, this.indicateur, this.bareme});

  ResultCritereModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    concoursId = json['concours_id'];
    name = json['name'];
    indicateur = json['indicateur'];
    bareme = json['bareme'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['concours_id'] = this.concoursId;
    data['name'] = this.name;
    data['indicateur'] = this.indicateur;
    data['bareme'] = this.bareme;
    return data;
  }
}
