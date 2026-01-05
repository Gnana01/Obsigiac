import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  static const String _vaultPathKey = 'vault_path';
  static const String _githubTokenKey = 'github_token';
  static const String _themeModeKey = 'theme_mode';

  String? _vaultPath;
  String? _githubToken;
  ThemeMode _themeMode = ThemeMode.system;

  String? get vaultPath => _vaultPath;
  String? get githubToken => _githubToken;
  ThemeMode get themeMode => _themeMode;

  SettingsProvider() {
    loadSettings();
  }

  static const String _apiBaseUrlKey = 'api_base_url';
  String? _apiBaseUrl;
  String? get apiBaseUrl => _apiBaseUrl;

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _vaultPath = prefs.getString(_vaultPathKey);
    _githubToken = prefs.getString(_githubTokenKey);
    final themeIndex = prefs.getInt(_themeModeKey);
    if (themeIndex != null) {
      _themeMode = ThemeMode.values[themeIndex];
    }
    _apiBaseUrl = prefs.getString(_apiBaseUrlKey);
    notifyListeners();
  }

  Future<void> setVaultPath(String path) async {
    _vaultPath = path;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_vaultPathKey, path);
    notifyListeners();
  }

  Future<void> setGithubToken(String token) async {
    _githubToken = token.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_githubTokenKey, _githubToken!);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_themeModeKey, mode.index);
    notifyListeners();
  }
}
