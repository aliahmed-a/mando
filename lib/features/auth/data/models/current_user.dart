import 'login_response.dart';

class CurrentUser {
  const CurrentUser({
    required this.userId,
    required this.fullName,
    required this.email,
    required this.roles,
  });

  final String userId;
  final String fullName;
  final String email;
  final List<String> roles;

  bool get isAdmin => roles.contains('Admin');
  bool get isManager => roles.contains('Manager');
  bool get isSalesRep => roles.contains('SalesRep');

  factory CurrentUser.fromLoginResponse(LoginResponse response) => CurrentUser(
        userId: response.userId,
        fullName: response.fullName,
        email: response.email,
        roles: response.roles,
      );

  factory CurrentUser.fromJson(Map<String, dynamic> json) => CurrentUser(
        userId: json['userId'] as String,
        fullName: json['fullName'] as String,
        email: json['email'] as String,
        roles: List<String>.from(json['roles'] as List),
      );
}
