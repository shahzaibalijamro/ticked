class User {
  const User({required this.uid, required this.name, required this.email});

  factory User.fromJson(Map<String, dynamic> json) => User(
    uid: json['uid'] as String? ?? '',
    name: json['name'] as String? ?? '',
    email: json['email'] as String? ?? '',
  );

  final String uid;
  final String name;
  final String email;

  User copyWith({String? name, String? email}) => User(
    uid: uid,
    name: name ?? this.name,
    email: email ?? this.email,
  );

  Map<String, dynamic> toJson() => {
    'uid': uid,
    'name': name,
    'email': email,
  };
}
