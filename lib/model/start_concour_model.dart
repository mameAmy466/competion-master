class StartConcourModel {
  bool? status;
  String? msg;
  List<ResultStartConcourModel>? result;

  StartConcourModel({this.status, this.msg, this.result});

  StartConcourModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    msg = json['msg'];
    if (json['result'] != null) {
      result = <ResultStartConcourModel>[];
      json['result'].forEach((v) {
        result!.add(new ResultStartConcourModel.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['msg'] = this.msg;
    if (this.result != null) {
      data['result'] = this.result!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ResultStartConcourModel {
  int? id;
  String? numero;
  String? firstname;
  String? lastname;
  String? sexe;
  String? pays;
  String? lieuNaiss;
  String? langues;
  String? riwaya;
  int? ordre;
  String? status;
  List<QuestionsStartConcourModel>? questions;

  ResultStartConcourModel(
      {this.id,
        this.numero,
        this.firstname,
        this.lastname,
        this.sexe,
        this.pays,
        this.lieuNaiss,
        this.langues,
        this.riwaya,
        this.ordre,
        this.status,
        this.questions});

  ResultStartConcourModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    numero = json['numero'];
    firstname = json['firstname'];
    lastname = json['lastname'];
    sexe = json['sexe'];
    pays = json['pays'];
    lieuNaiss = json['lieu_naiss'];
    langues = json['langues'];
    riwaya = json['riwaya'];
    ordre = json['ordre'];
    status = json['status'];
    if (json['questions'] != null) {
      questions = <QuestionsStartConcourModel>[];
      json['questions'].forEach((v) {
        questions!.add(new QuestionsStartConcourModel.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['numero'] = this.numero;
    data['firstname'] = this.firstname;
    data['lastname'] = this.lastname;
    data['sexe'] = this.sexe;
    data['pays'] = this.pays;
    data['lieu_naiss'] = this.lieuNaiss;
    data['langues'] = this.langues;
    data['riwaya'] = this.riwaya;
    data['ordre'] = this.ordre;
    data['status'] = this.status;
    if (this.questions != null) {
      data['questions'] = this.questions!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class QuestionsStartConcourModel {
  int? id;
  String? name;

  QuestionsStartConcourModel({this.id, this.name});

  QuestionsStartConcourModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    return data;
  }
}
