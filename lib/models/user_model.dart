class UserModel {
  String uid;
  String name;
  String email;
  String profileUrl;
  bool isOnline;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.profileUrl = '',
    this.isOnline = false,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      profileUrl: map['profileUrl'] ?? '',
      isOnline: map['isOnline'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'profileUrl': profileUrl,
      'isOnline': isOnline,
    };
  }
}
