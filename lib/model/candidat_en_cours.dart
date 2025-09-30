class ListCandidatEnCoursModel {
  bool? status;
  String? flag;
  ResultListCandidatEnCoursModel? result;

  ListCandidatEnCoursModel({this.status, this.result,this.flag});

  ListCandidatEnCoursModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    flag = json['flag'];
    result =
    json['result'] != null ? ResultListCandidatEnCoursModel.fromJson(json['result']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['flag'] = this.flag;
    if (this.result != null) {
      data['result'] = this.result!.toJson();
    }
    return data;
  }
}

class ResultListCandidatEnCoursModel {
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
  String? mushaf;
  bool? lastcandidat;
  bool? lotquestionsfinished;
  bool? lotStatus;

  List<ListQuestionsListCandidatEnCoursModel>? listQuestion;

  ResultListCandidatEnCoursModel(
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
        this.mushaf,
        this.desc,
        this.lastcandidat,
        this.lotquestionsfinished,
        this.lotStatus,
        this.listQuestion});

  ResultListCandidatEnCoursModel.fromJson(Map<String, dynamic> json) {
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
    numeroParticipation = json['numero_participation'].toString();
    statusParticipation = json['status_participation'];
    lotId = json['lot_id'];
    mushaf = json['mushaf'];

    desc = json['desc'];
    lastcandidat = json['last_candidat'];
    lotquestionsfinished = json['lot_questions_finished'];
    lotStatus = json['lot_status'];

    if (json['list_questions'] != null) {
      listQuestion = <ListQuestionsListCandidatEnCoursModel>[];
      json['list_questions'].forEach((v) {
        listQuestion!.add(new ListQuestionsListCandidatEnCoursModel.fromJson(v));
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
    data['mushaf'] = this.mushaf;
    data['desc'] = this.desc;
    data['last_candidat'] = this.lastcandidat;
    data['lot_questions_finished'] = this.lotquestionsfinished;
    data['lot_status'] = this.lotStatus;
    if (this.listQuestion != null) {
      data['list_questions'] =
          this.listQuestion!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ListQuestionsListCandidatEnCoursModel {
  int? id;
  int? numeroPage;

  ListQuestionsListCandidatEnCoursModel({this.id, this.numeroPage});

  ListQuestionsListCandidatEnCoursModel.fromJson(Map<String, dynamic> json) {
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




