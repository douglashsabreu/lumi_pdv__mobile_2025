class User {
  final String id;
  final String email;
  final String name;
  final String passwordHash;

  User({
    required this.id,
    required this.email,
    required this.name,
    required this.passwordHash,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'passwordHash': passwordHash,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] as String,
      email: map['email'] as String,
      name: map['name'] as String,
      passwordHash: map['passwordHash'] as String,
    );
  }
}

