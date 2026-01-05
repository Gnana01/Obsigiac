import 'package:flutter/material.dart';
import 'package:obsigiac/services/github_service.dart';
import 'package:obsigiac/providers/settings_provider.dart';

class GithubProvider extends ChangeNotifier {
  final GithubService _githubService = GithubService();
  final SettingsProvider _settings;

  List<Map<String, dynamic>> _repositories = [];
  bool _isLoading = false;
  String? _error;

  List<Map<String, dynamic>> get repositories => _repositories;
  bool get isLoading => _isLoading;
  String? get error => _error;

  GithubProvider(this._settings) {
    if (_settings.githubToken != null && _settings.githubToken!.isNotEmpty) {
      fetchRepositories();
    }
  }

  Future<void> fetchRepositories() async {
    final token = _settings.githubToken;
    if (token == null || token.isEmpty) {
      _error = 'GitHub Token not set';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _repositories = await _githubService.fetchRepositories(token);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
