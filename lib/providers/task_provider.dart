import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:obsigiac/models/app_task.dart';
import 'package:obsigiac/services/api_service.dart';
import 'package:obsigiac/providers/settings_provider.dart';

class TaskProvider extends ChangeNotifier {
  final SettingsProvider _settings;
  List<AppTask> _tasks = [];
  bool _isLoading = false;

  List<AppTask> get tasks => _tasks;
  bool get isLoading => _isLoading;

  TaskProvider(this._settings) {
    loadTasks();
  }

  final ApiService _apiService = ApiService();

  Future<void> loadTasks() async {
    _isLoading = true;
    notifyListeners();

    try {
      _tasks = await _apiService.getTasks();
    } catch (e) {
      debugPrint('Failed to load tasks: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addTask(String title) async {
    try {
      final newTask = await _apiService.addTask(title);
      _tasks.add(newTask);
      await _syncToVault();
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to add task: $e');
    }
  }

  Future<void> toggleTask(String id) async {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index != -1) {
      final task = _tasks[index];
      try {
        await _apiService.updateTask(id, task.title, !task.isCompleted);
        _tasks[index].isCompleted = !task.isCompleted;
        await _syncToVault();
        notifyListeners();
      } catch (e) {
        debugPrint('Failed to toggle task: $e');
      }
    }
  }

  Future<void> deleteTask(String id) async {
    try {
      await _apiService.deleteTask(id);
      _tasks.removeWhere((t) => t.id == id);
      await _syncToVault();
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to delete task: $e');
    }
  }

  // Removed _saveTasks as it is no longer needed


  Future<void> _syncToVault() async {
    final path = _settings.vaultPath;
    if (path == null) return;

    final File tasksFile = File('$path/Obsigiac Tasks.md');
    final StringBuffer content = StringBuffer();
    content.writeln('# Obsigiac Tasks');
    content.writeln('Synced from Obsigiac App\n');

    for (final task in _tasks) {
      final checkbox = task.isCompleted ? '[x]' : '[ ]';
      content.writeln('- $checkbox ${task.title} <!-- id: ${task.id} -->');
    }

    try {
      await tasksFile.writeAsString(content.toString());
    } catch (e) {
      debugPrint('Failed to sync tasks to Vault: $e');
    }
  }
}
