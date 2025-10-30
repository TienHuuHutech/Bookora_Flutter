import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/auth_model.dart';
import '../utils/para_util.dart'; 
import '../models/profile_model.dart';

class AuthRepository {
  final String baseUrl = ParaUtil.baseUrl;

  Future<AuthResponse> register(Register request) async {
    final url = Uri.parse('$baseUrl/Account/register');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(request.toJson()),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return AuthResponse.fromJson(data, success: true);
    } else {
      final data = jsonDecode(response.body);
      return AuthResponse.fromJson(data, success: false);
    }
  }

  Future<AuthResponse> login(Login request) async {
    final url = Uri.parse('$baseUrl/Account/login');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(request.toJson()),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return AuthResponse.fromJson(data, success: true);
    } else {
      final data = jsonDecode(response.body);
      return AuthResponse.fromJson(data, success: false);
    }
  }
    // Lấy thông tin user hiện tại
  Future<UserProfile?> getProfile(String token) async {
    final url = Uri.parse('$baseUrl/Account/me'); // GET
    final response = await http.get(
      url,
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return UserProfile.fromJson(data);
    }
    return null;
  }

  // Cập nhật thông tin user
  Future<bool> updateProfile(String token, UserProfile profile) async {
    final url = Uri.parse('$baseUrl/Account/update'); // PUT
    final response = await http.put(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(profile.toJson()),
    );

    return response.statusCode == 200;
  }
}
