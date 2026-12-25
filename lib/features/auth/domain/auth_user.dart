class AuthUser {
  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    this.createdAt,
  });

  final int id;
  final String name;
  final String email;
  final DateTime? createdAt;

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      email: json['email'] as String,
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
    );
  }
}
