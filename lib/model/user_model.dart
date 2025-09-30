class UserModel {
  int? id;
  String? image;
  String? userName;
  String? firstname;
  String? lastname;
  String? phone;
  Null? details;
  Null? age;
  int? isPresidentJury;

  UserModel(
      {this.id,
        this.image,
        this.userName,
        this.firstname,
        this.lastname,
        this.phone,
        this.details,
        this.age,
        this.isPresidentJury});

  UserModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    image = json['image'];
    userName = json['user_name'];
    firstname = json['firstname'];
    lastname = json['lastname'];
    phone = json['phone'];
    details = json['details'];
    age = json['age'];
    isPresidentJury = json['is_president_jury'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['image'] = this.image;
    data['user_name'] = this.userName;
    data['firstname'] = this.firstname;
    data['lastname'] = this.lastname;
    data['phone'] = this.phone;
    data['details'] = this.details;
    data['age'] = this.age;
    data['is_president_jury'] = this.isPresidentJury;
    return data;
  }
}