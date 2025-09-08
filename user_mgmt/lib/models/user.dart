
// Pydantic-like model for a User, matching your backend's UserPublic model.
// This is used for deserializing the JSON data from the API.
class User {
  final String username;
  final String role;
  bool status; // Status can be toggled, so it's not final.

  User({required this.username, required this.role, required this.status});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      username: json['username'],
      role: json['role'],
      status: json['status'],
    );
  }
}

// Model for the JWT token response from the /token endpoint.
class AuthToken {
  final String accessToken;
  final String tokenType;
  final String role;
  final String username;

  AuthToken({
    required this.accessToken,
    required this.tokenType,
    required this.role,
    required this.username,
  });

  factory AuthToken.fromJson(Map<String, dynamic> json) {
    return AuthToken(
      accessToken: json['access_token'],
      tokenType: json['token_type'],
      role: json['role'],
      username: json['username'],
    );
  }
}

