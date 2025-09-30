class LotsModel {
  bool? status;
  List<ResultLotsModel>? result;

  LotsModel({this.status, this.result});

  LotsModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['result'] != null) {
      result = <ResultLotsModel>[];
      json['result'].forEach((v) {
        result!.add(new ResultLotsModel.fromJson(v));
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

class ResultLotsModel {
  int? id;
  bool? status;

  ResultLotsModel({this.id, this.status});

  ResultLotsModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    status = json['status'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['status'] = this.status;
    return data;
  }
}
