class QuestionActuelModel {
  bool? status;
  String? msg;
  ResultQuestionActuelModel? result;

  QuestionActuelModel({this.status, this.result,this.msg});

  QuestionActuelModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    msg = json['msg'];
    result = json['result'] != null ? new ResultQuestionActuelModel.fromJson(json['result']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['msg'] = this.msg;
    if (this.result != null) {
      data['result'] = this.result!.toJson();
    }
    return data;
  }
}

class ResultQuestionActuelModel {
  int? questionId;
  int? numeroPage;
  bool? last;

  ResultQuestionActuelModel({this.questionId, this.numeroPage, this.last});

  ResultQuestionActuelModel.fromJson(Map<String, dynamic> json) {
    questionId = json['question_id'];
    numeroPage = json['numero_page'];
    last = json['last'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['question_id'] = this.questionId;
    data['numero_page'] = this.numeroPage;
    data['last'] = this.last;
    return data;
  }
}
