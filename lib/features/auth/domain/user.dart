class User {
  final String id;
  final String email;
  final String token;

  User({required this.id, required this.email, required this.token});

  factory User.fromJson(Map<String, dynamic> json, String email) {
    return User(
      id: json['id']?.toString() ?? '1',
      email: email,
      token: json['token'] ?? '',
    );
  }
}
