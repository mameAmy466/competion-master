class ConcoursModel {
  bool? status;
  List<ResultConcourModel>? result;

  ConcoursModel({this.status, this.result});

  ConcoursModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['result'] != null) {
      result = <ResultConcourModel>[];
      json['result'].forEach((v) {
        result!.add(ResultConcourModel.fromJson(v));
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

class ResultConcourModel {
  int? id;
  String? name;
  String? type;
  String? startAt;
  String? endAt;
  String? algo;
  String? etat;
  List<CriteresConcourModel>? criteres;
  String? coran;
  String? coran2;
  String? coran3;
  String? coran4;

  ResultConcourModel(
      {this.id,
        this.name,
        this.type,
        this.startAt,
        this.endAt,
        this.algo,
        this.etat,
        this.criteres,
        this.coran,
        this.coran2,
        this.coran3,
        this.coran4,
      });

  ResultConcourModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    type = json['type'];
    startAt = json['start_at'];
    endAt = json['end_at'];
    algo = json['algo'];
    etat = json['etat'];
    if (json['criteres'] != null) {
      criteres = <CriteresConcourModel>[];
      json['criteres'].forEach((v) {
        criteres!.add(new CriteresConcourModel.fromJson(v));
      });
    }
    coran = json['coran'];
    coran2 = json['coran2'];
    coran3 = json['coran3'];
    coran4 = json['coran4'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['type'] = this.type;
    data['start_at'] = this.startAt;
    data['end_at'] = this.endAt;
    data['algo'] = this.algo;
    data['etat'] = this.etat;
    if (this.criteres != null) {
      data['criteres'] = this.criteres!.map((v) => v.toJson()).toList();
    }
    data['coran'] = this.coran;
    data['coran2'] = this.coran2;
    data['coran3'] = this.coran3;
    data['coran4'] = this.coran4;
    return data;
  }
}

class CriteresConcourModel {
  int? id;
  int? concoursId;
  String? name;
  String? indicateur;
  int? bareme;

  CriteresConcourModel({this.id, this.concoursId, this.name, this.indicateur, this.bareme});

  CriteresConcourModel.fromJson(Map<String, dynamic> json) {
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
