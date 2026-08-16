class AuthResponse {
  final String token;
  final int userId;
  final String name;
  final String phone;

  AuthResponse({
    required this.token,
    required this.userId,
    required this.name,
    required this.phone,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      token: json['token'] as String,
      userId: json['userId'] as int,
      name: json['name'] as String,
      phone: json['phone'] as String,
    );
  }
}
