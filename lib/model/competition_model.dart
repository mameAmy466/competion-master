
class CompetitionModels {
  bool? status;
  List<ResultCompetitionModel>? result;

  CompetitionModels({this.status, this.result});

  CompetitionModels.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['result'] != null) {
      result = <ResultCompetitionModel>[];
      json['result'].forEach((v) {
        result!.add(new ResultCompetitionModel.fromJson(v));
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

class ResultCompetitionModel {
  int? id;
  String? name;
  String? lieu;
  String? date;
  String? desc;

  ResultCompetitionModel({this.id, this.name, this.lieu, this.date, this.desc});

  ResultCompetitionModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    lieu = json['lieu'];
    date = json['date'];
    desc = json['desc'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['lieu'] = this.lieu;
    data['date'] = this.date;
    data['desc'] = this.desc;
    return data;
  }
}
