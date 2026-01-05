import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  Future<String> get baseUrl async {
    final prefs = await SharedPreferences.getInstance();
    final storedUrl = prefs.getString('api_base_url');
    if (storedUrl != null && storedUrl.isNotEmpty) {
      return '$storedUrl/api/auth';
    }

    if (kIsWeb) return 'http://localhost:3000/api/auth';
    if (Platform.isAndroid) return 'http://192.168.29.36:3000/api/auth';
    return 'http://localhost:3000/api/auth';
  }

  Future<bool> login(String email, String password) async {
    final url = await baseUrl;
    final response = await http.post(
      Uri.parse('$url/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final token = data['token'];
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token);
      await prefs.setString('user_email', email);
      return true;
    }
    return false;
  }

  Future<bool> register(String username, String email, String password) async {
    final url = await baseUrl;
    final response = await http.post(
      Uri.parse('$url/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      return true;
    }
    return false;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_email');
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey('auth_token');
  }

  Future<bool> loginWithSocial(
    String provider,
    String email,
    String name,
    String id,
  ) async {
    final base = await baseUrl;
    final url = Uri.parse('$base/$provider');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'name': name,
          if (provider == 'google') 'googleId': id else 'facebookId': id,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final token = data['token'];
        if (token != null) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('auth_token', token);
          await prefs.setString('user_email', email);
          return true;
        }
      }
      return false;
    } catch (e) {
      debugPrint('Social Login Error: $e');
      return false;
    }
  }
}
