import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_user.dart';
import 'api_config.dart';

class AuthResult {
  final String token;
  final AppUser user;

  const AuthResult({required this.token, required this.user});
}

class AuthService {
  static const _tokenKey = 'jwt_token';
  static const _roleKey = 'role';
  static const _usernameKey = 'username';
  static const _fullNameKey = 'full_name';

  Future<AuthResult> login({
    required String username,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username.trim(),
        'password': password,
      }),
    );

    final data = _decode(response.body);

    if (response.statusCode != 200) {
      throw Exception(data['message'] ?? 'Đăng nhập thất bại.');
    }

    final token = data['token'] as String;
    final user = AppUser.fromJson(data['user'] as Map<String, dynamic>);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_roleKey, user.role);
    await prefs.setString(_usernameKey, user.username);
    await prefs.setString(_fullNameKey, user.fullName);

    return AuthResult(token: token, user: user);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<String?> getSavedRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_roleKey);
  }

  Future<AppUser> getProfile() async {
    final token = await getToken();
    if (token == null) {
      throw Exception('Chưa đăng nhập.');
    }

    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/auth/me'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    final data = _decode(response.body);
    if (response.statusCode != 200) {
      throw Exception(data['message'] ?? 'Không đọc được thông tin tài khoản.');
    }

    return AppUser.fromJson(data);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_roleKey);
    await prefs.remove(_usernameKey);
    await prefs.remove(_fullNameKey);
  }

  Map<String, dynamic> _decode(String body) {
    if (body.isEmpty) return <String, dynamic>{};
    return jsonDecode(body) as Map<String, dynamic>;
  }
}
