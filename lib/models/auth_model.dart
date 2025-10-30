class AuthResponse {
  final String? token;
  final String? message;
  final bool success;

  AuthResponse({this.token, this.message, this.success = false});

  factory AuthResponse.fromJson(
    Map<String, dynamic> json, {
    bool success = false,
  }) {
    return AuthResponse(
      token: json['token'],
      message: json['Message'] ?? '',
      success: success,
    );
  }
}

class Register {
  final String email;
  final String password;

  Register({required this.email, required this.password});

  Map<String, dynamic> toJson() => {'Email': email, 'Password': password};
}

class Login {
  final String email;
  final String password;

  Login({required this.email, required this.password});

  Map<String, dynamic> toJson() => {'Email': email, 'Password': password};
}
