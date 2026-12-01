import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // Alamat backend Laravel untuk Flutter Web
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  // Proses login
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'email': email, 'password': password}),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setString('token', data['token']);
      await prefs.setString('role', data['user']['role']);
      await prefs.setString('name', data['user']['name']);
      await prefs.setString('email', data['user']['email']);

      return {
        'success': true,
        'message': data['message'],
        'user': data['user'],
      };
    }

    return {
      'success': false,
      'message':
          data['message'] ??
          data['errors']?['email']?[0] ??
          'Login gagal. Periksa email dan password.',
    };
  }

  // Mengambil token yang tersimpan
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // Mengambil role pengguna
  static Future<String?> getRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('role');
  }

  // Proses logout
  static Future<void> logout() async {
    final token = await getToken();

    if (token != null) {
      await http.post(
        Uri.parse('$baseUrl/logout'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
