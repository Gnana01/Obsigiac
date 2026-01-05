import 'dart:convert';
import 'package:http/http.dart' as http;

class GithubService {
  final String _baseUrl = 'https://api.github.com';

  Future<List<Map<String, dynamic>>> fetchRepositories(String token) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/user/repos?sort=updated&per_page=100'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/vnd.github.v3+json',
      },
    );

    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(json.decode(response.body));
    } else {
      throw Exception(
        'Failed to load repositories: ${response.statusCode} - ${response.body}',
      );
    }
  }

  Future<List<Map<String, dynamic>>> fetchIssues(
    String token,
    String owner,
    String repo,
  ) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/repos/$owner/$repo/issues?state=open'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/vnd.github.v3+json',
      },
    );

    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(json.decode(response.body));
    } else {
      throw Exception('Failed to load issues: ${response.statusCode}');
    }
  }
}
