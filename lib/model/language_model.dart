class LanguageModel {
  List<CodeLanguageModel>? result;

  LanguageModel({this.result});

  LanguageModel.fromJson(Map<String, dynamic> json) {
    if (json['result'] != null) {
      result = <CodeLanguageModel>[];
      json['result'].forEach((v) {
        result!.add(new CodeLanguageModel.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.result != null) {
      data['result'] = this.result!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class CodeLanguageModel {
  String? code;
  String? name;

  CodeLanguageModel({this.code, this.name});

  CodeLanguageModel.fromJson(Map<String, dynamic> json) {
    code = json['code'];
    name = json['name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['code'] = this.code;
    data['name'] = this.name;
    return data;
  }
}
