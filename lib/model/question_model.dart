class QuestionModel {
  bool? status;
  List<ResultQuestionModel>? result;

  QuestionModel({this.status, this.result});

  QuestionModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['result'] != null) {
      result = <ResultQuestionModel>[];
      json['result'].forEach((v) {
        result!.add(new ResultQuestionModel.fromJson(v));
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

class ResultQuestionModel {
  int? id;
  int? concoursId;
  String? name;

  ResultQuestionModel({this.id, this.concoursId, this.name});

  ResultQuestionModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    concoursId = json['concours_id'];
    name = json['name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['concours_id'] = this.concoursId;
    data['name'] = this.name;
    return data;
  }
}
