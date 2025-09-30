/*class ListCandidatModel {
  bool? status;
  List<ResultListCandidatModel>? result;

  ListCandidatModel({this.status, this.result});

  ListCandidatModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['result'] != null) {
      result = <ResultListCandidatModel>[];
      json['result'].forEach((v) {
        result!.add(new ResultListCandidatModel.fromJson(v));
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
}*/
class ListCandidatModel {
  bool? status;
  List<ResultListCandidatModel>? result;

  ListCandidatModel({this.status, this.result});

  ListCandidatModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['result'] != null) {
      result = <ResultListCandidatModel>[];
      json['result'].forEach((v) {
        result!.add(new ResultListCandidatModel.fromJson(v));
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

class ResultListCandidatModel {
  int? id;
  String? image;
  String? numero;
  String? firstname;
  String? lastname;
  String? sexe;
  String? dateNaiss;
  String? pays;
  String? lieuNaiss;
  String? langues;
  String? riwaya;
  String? numeroParticipation;
  String? statusParticipation;
  int? lotId;
  String? desc;
  List<ListQuestionsListCandidatModel>? listQuestions;

  ResultListCandidatModel(
      {this.id,
        this.image,
        this.numero,
        this.firstname,
        this.lastname,
        this.sexe,
        this.dateNaiss,
        this.pays,
        this.lieuNaiss,
        this.langues,
        this.riwaya,
        this.numeroParticipation,
        this.statusParticipation,
        this.lotId,
        this.desc,
        this.listQuestions});

  ResultListCandidatModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    image = json['image'];
    numero = json['numero'];
    firstname = json['firstname'];
    lastname = json['lastname'];
    sexe = json['sexe'];
    dateNaiss = json['date_naiss'];
    pays = json['pays'];
    lieuNaiss = json['lieu_naiss'];
    langues = json['langues'];
    riwaya = json['riwaya'];
    numeroParticipation = json['numero_participation'];
    statusParticipation = json['status_participation'];
    lotId = json['lot_id'];
    desc = json['desc'];
    if (json['list_questions'] != null) {
      listQuestions = <ListQuestionsListCandidatModel>[];
      json['list_questions'].forEach((v) {
        listQuestions!.add(new ListQuestionsListCandidatModel.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['image'] = this.image;
    data['numero'] = this.numero;
    data['firstname'] = this.firstname;
    data['lastname'] = this.lastname;
    data['sexe'] = this.sexe;
    data['date_naiss'] = this.dateNaiss;
    data['pays'] = this.pays;
    data['lieu_naiss'] = this.lieuNaiss;
    data['langues'] = this.langues;
    data['riwaya'] = this.riwaya;
    data['numero_participation'] = this.numeroParticipation;
    data['status_participation'] = this.statusParticipation;
    data['lot_id'] = this.lotId;
    data['desc'] = this.desc;
    if (this.listQuestions != null) {
      data['list_questions'] =
          this.listQuestions!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ListQuestionsListCandidatModel {
  int? id;
  int? numeroPage;

  ListQuestionsListCandidatModel({this.id, this.numeroPage});

  ListQuestionsListCandidatModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    numeroPage = json['numero_page'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['numero_page'] = this.numeroPage;
    return data;
  }
}


/*class ResultListCandidatModel {
  int? id;
  String? image;
  String? numero;
  String? firstname;
  String? lastname;
  String? sexe;
  String? pays;
  String? lieuNaiss;
  String? langues;
  String? riwaya;
  String? dateNaiss;
  String? statusParticipation;
  String? desc;

  ResultListCandidatModel(
      {
        this.id,
        this.image,
        this.numero,
        this.firstname,
        this.lastname,
        this.sexe,
        this.pays,
        this.lieuNaiss,
        this.langues,
        this.riwaya,
        this.dateNaiss,
        this.statusParticipation,
        this.desc
      });

  ResultListCandidatModel.fromJson(Map<String, dynamic> json) {
    image = json['image'];
    numero = json['numero'];
    firstname = json['firstname'];
    lastname = json['lastname'];
    sexe = json['sexe'];
    pays = json['pays'];
    lieuNaiss = json['lieu_naiss'];
    langues = json['langues'];
    riwaya = json['riwaya'];
    dateNaiss = json['date_naiss'];
    statusParticipation = json['status_participation'];
    desc = json['desc'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['image'] = this.image;
    data['numero'] = this.numero;
    data['firstname'] = this.firstname;
    data['lastname'] = this.lastname;
    data['sexe'] = this.sexe;
    data['pays'] = this.pays;
    data['lieu_naiss'] = this.lieuNaiss;
    data['langues'] = this.langues;
    data['riwaya'] = this.riwaya;
    data['date_naiss'] = this.dateNaiss;
    data['status_participation'] = this.statusParticipation;
    data['desc'] = this.desc;
    return data;
  }
}*/
