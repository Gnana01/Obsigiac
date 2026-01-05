import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_task.dart';

class ApiService {
  Future<String> get baseUrl async {
    final prefs = await SharedPreferences.getInstance();
    final storedUrl = prefs.getString('api_base_url');
    if (storedUrl != null && storedUrl.isNotEmpty) {
      return '$storedUrl/api';
    }

    if (kIsWeb) return 'http://localhost:3000/api';
    if (Platform.isAndroid) return 'http://192.168.29.36:3000/api';
    return 'http://localhost:3000/api';
  }

  Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<List<AppTask>> getTasks() async {
    final headers = await _getHeaders();
    final url = await baseUrl;
    final response = await http.get(Uri.parse('$url/tasks'), headers: headers);

    if (response.statusCode == 200) {
      final dynamic body = jsonDecode(response.body);
      if (body is List) {
        return body.map((dynamic item) => AppTask.fromJson(item)).toList();
      } else {
        // Backend returned 200 but body is not a list (likely an error object like {message: ...})
        throw Exception('Unexpected response format: $body');
      }
    } else {
      throw Exception('Failed to load tasks');
    }
  }

  Future<AppTask> addTask(String title) async {
    final headers = await _getHeaders();
    final url = await baseUrl;
    final response = await http.post(
      Uri.parse('$url/tasks'),
      headers: headers,
      body: jsonEncode({'title': title, 'isCompleted': false}),
    );

    if (response.statusCode == 200) {
      return AppTask.fromJson(jsonDecode(response.body));
    } else {
      throw Exception(
        'Failed to add task: ${response.statusCode} - ${response.body}',
      );
    }
  }

  Future<void> updateTask(String id, String title, bool isCompleted) async {
    final headers = await _getHeaders();
    final url = await baseUrl;
    final response = await http.put(
      Uri.parse('$url/tasks/$id'),
      headers: headers,
      body: jsonEncode({'title': title, 'isCompleted': isCompleted}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update task');
    }
  }

  Future<void> deleteTask(String id) async {
    final headers = await _getHeaders();
    final url = await baseUrl;
    final response = await http.delete(
      Uri.parse('$url/tasks/$id'),
      headers: headers,
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to delete task: ${response.statusCode} - ${response.body}',
      );
    }
  }

  Future<Map<String, dynamic>> getDashboardStats() async {
    final headers = await _getHeaders();
    final url = await baseUrl;
    final response = await http.get(
      Uri.parse('$url/stats/dashboard'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(
        'Failed to load stats: ${response.statusCode} - ${response.body}',
      );
    }
  }
}
