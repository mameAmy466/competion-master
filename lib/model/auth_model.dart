import 'package:competition_prix/model/export_models.dart';

class AuthModel {
  bool? status;
  UserModel? user;
  String? token;

  AuthModel({this.status, this.user, this.token});

  AuthModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    user = json['user'] != null ? UserModel.fromJson(json['user']) : null;
    token = json['token'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['status'] = this.status;
    if (this.user != null) {
      data['user'] = this.user!.toJson();
    }
    data['token'] = this.token;
    return data;
  }
}


