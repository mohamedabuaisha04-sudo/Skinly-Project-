class UserDM{
  String? id;
  String? name;
  String? email;
  static UserDM? currentUser ;
  UserDM({this.id,this.name,this.email});
UserDM.fromFirestore(Map<String,dynamic>?data){
  id=data?["id"];
  name=data?["name"];
  email=data?["email"];
  }
 Map<String,dynamic> toFirestore(){
    return{
      "id":id,
      "name":name,
      "email":email
    };
  }
}