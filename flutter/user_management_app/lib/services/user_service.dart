import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/app_user.dart';
import 'api_config.dart';
import 'auth_service.dart';

class UserService {
  final AuthService _authService = AuthService();

  Future<List<AppUser>> getUsers() async {
    final token = await _requiredToken();
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/users'),
      headers: _headers(token),
    );

    if (response.statusCode != 200) {
      final message = _messageFromBody(response.body);
      throw Exception(message ?? 'Không tải được danh sách người dùng.');
    }

    final list = jsonDecode(response.body) as List<dynamic>;
    return list
        .map((e) => AppUser.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<AppUser> createUser({
    required String fullName,
    required String username,
    required String password,
    required String role,
  }) async {
    final token = await _requiredToken();
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/users'),
      headers: _headers(token),
      body: jsonEncode({
        'fullName': fullName.trim(),
        'username': username.trim(),
        'password': password,
        'role': role,
      }),
    );

    if (response.statusCode != 201) {
      final message = _messageFromBody(response.body);
      throw Exception(message ?? 'Tạo người dùng thất bại.');
    }

    return AppUser.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<AppUser> updateUser({
    required int id,
    required String fullName,
    required String role,
    required bool isActive,
  }) async {
    final token = await _requiredToken();
    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/users/$id'),
      headers: _headers(token),
      body: jsonEncode({
        'fullName': fullName.trim(),
        'role': role,
        'isActive': isActive,
      }),
    );

    if (response.statusCode != 200) {
      final message = _messageFromBody(response.body);
      throw Exception(message ?? 'Cập nhật người dùng thất bại.');
    }

    return AppUser.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<void> deleteUser(int id) async {
    final token = await _requiredToken();
    final response = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}/users/$id'),
      headers: _headers(token),
    );

    if (response.statusCode != 204) {
      final message = _messageFromBody(response.body);
      throw Exception(message ?? 'Xóa người dùng thất bại.');
    }
  }

  Future<String> _requiredToken() async {
    final token = await _authService.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Phiên đăng nhập không tồn tại.');
    }
    return token;
  }

  Map<String, String> _headers(String token) => {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };

  String? _messageFromBody(String body) {
    if (body.isEmpty) return null;
    final json = jsonDecode(body);
    if (json is Map<String, dynamic>) {
      return json['message'] as String?;
    }
    return null;
  }
}
