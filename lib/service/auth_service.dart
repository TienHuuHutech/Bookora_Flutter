import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/auth_model.dart';
import '../repository/auth_repository.dart';
import '../models/profile_model.dart';

class AuthService {
  final AuthRepository _repository = AuthRepository();

  Future<AuthResponse> register(String email, String password) async {
    final request = Register(email: email, password: password);
    return await _repository.register(request);
  }

  Future<bool> login(String email, String password) async {
    final request = Login(email: email, password: password);
    final response = await _repository.login(request);

    if (response.success && response.token != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('access_token', response.token!);
      await prefs.setString('user_email', email);
      return true;
    }
    return false;
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');
    return token != null && token.isNotEmpty;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    await prefs.remove('user_email');
  }

  Future<String?> getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('access_token');
  }

  Future<String?> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_email');
  }

  Future<bool> isTokenExpired() async {
    final token = await getAccessToken();
    if (token == null) return true;

    try {
      final parts = token.split('.');
      if (parts.length != 3) return true;

      final payload = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
      );

      final exp = payload['exp'];
      if (exp == null) return true;

      final expiry = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
      return DateTime.now().isAfter(expiry);
    } catch (_) {
      return true;
    }
  }
  Future<UserProfile?> getCurrentUser() async {
    final token = await getAccessToken();
    if (token == null) return null;
    return await _repository.getProfile(token);
  }

  Future<bool> updateUserProfile(UserProfile profile) async {
    final token = await getAccessToken();
    if (token == null) return false;
    return await _repository.updateProfile(token, profile);
  }
}
