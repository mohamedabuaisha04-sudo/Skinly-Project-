class UserDM {
  String? id;
  String? name;
  String? email;
  String? role;
  static UserDM? currentUser;
  UserDM({this.id, this.name, this.email, this.role});
  UserDM.fromFirestore(Map<String, dynamic>? data) {
    id = data?["id"];
    name = data?["name"];
    email = data?["email"];
    role = data?["role"];
  }
  UserDM.fromJson(Map<String, dynamic>? data) {
    id = data?["id"];
    name = data?["name"];
    email = data?["email"];
    role = data?["role"];
  }
  Map<String, dynamic> toFirestore() {
    return {"id": id, "name": name, "email": email, "role": role};
  }

  Map<String, dynamic> toJson() {
    return {"id": id, "name": name, "email": email, "role": role};
  }
}
