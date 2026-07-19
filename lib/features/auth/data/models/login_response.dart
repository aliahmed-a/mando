class LoginResponse {
  const LoginResponse({
    required this.token,
    required this.expiresAtUtc,
    required this.userId,
    required this.fullName,
    required this.email,
    required this.roles,
  });

  final String token;
  final DateTime expiresAtUtc;
  final String userId;
  final String fullName;
  final String email;
  final List<String> roles;

  factory LoginResponse.fromJson(Map<String, dynamic> json) => LoginResponse(
        token: json['token'] as String,
        expiresAtUtc: DateTime.parse(json['expiresAtUtc'] as String),
        userId: json['userId'] as String,
        fullName: json['fullName'] as String,
        email: json['email'] as String,
        roles: List<String>.from(json['roles'] as List),
      );
}
