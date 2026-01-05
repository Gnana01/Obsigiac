import 'dart:io';
import 'package:flutter/material.dart';
import 'package:obsigiac/services/git_service.dart';
import 'package:obsigiac/providers/settings_provider.dart';
import 'package:obsigiac/models/folder_item.dart';
import 'package:graphview/GraphView.dart';

class ObsidianProvider extends ChangeNotifier {
  final GitService _gitService = GitService();
  final SettingsProvider _settings;

  List<String> _modifiedFiles = [];
  List<FolderItem> _folders = [];
  bool _isLoading = false;
  String? _error;

  List<String> get modifiedFiles => _modifiedFiles;
  List<FolderItem> get folders => _folders;
  bool get isLoading => _isLoading;
  String? get error => _error;

  ObsidianProvider(this._settings) {
    if (_settings.vaultPath != null) {
      checkVaultStatus();
      loadFolders();
    }
  }

  Future<void> checkVaultStatus() async {
    final path = _settings.vaultPath;
    if (path == null || path.isEmpty) {
      _error = 'Vault path not set';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _modifiedFiles = await _gitService.checkStatus(path);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadFolders() async {
    final path = _settings.vaultPath;
    if (path == null || path.isEmpty) return;

    try {
      final foldersData = await _gitService.getFoldersWithLastCommit(path);
      _folders = foldersData
          .map((data) => FolderItem(
              name: data['name'] ?? 'Unknown',
              lastCommitDate: data['lastCommit'] ?? 'Unknown'))
          .toList();
      notifyListeners();
    } catch (e) {
      print('Error loading folders: $e');
    }
  }

  Future<void> syncVault() async {
    final path = _settings.vaultPath;
    if (path == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      await _gitService.commitAndPush(path, 'Obsigiac Auto-Sync: ${DateTime.now()}');
      await checkVaultStatus(); // Refresh status
      await loadFolders(); // Refresh folders
      await loadGraphData(); // Refresh graph
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Graph Logic
  final Graph _graph = Graph()..isTree = false;
  bool _isLoadingGraph = false;
  
  Graph get graph => _graph;
  bool get isLoadingGraph => _isLoadingGraph;

  Future<void> loadGraphData() async {
    final path = _settings.vaultPath;
    if (path == null || path.isEmpty) return;
    
    _isLoadingGraph = true;
    notifyListeners(); // Notify loading state for graph

    try {
       final dir = Directory(path);
       if (!await dir.exists()) return;

       _graph.nodes.clear();
       _graph.edges.clear();

       final Map<String, Node> nodeMap = {};
       final List<FileSystemEntity> files = dir.listSync(recursive: true)
           .where((e) => e.path.endsWith('.md'))
           .toList();

       // 1. Create Nodes
       for (var file in files) {
         final filename = file.uri.pathSegments.last.replaceAll('.md', '');
         final node = Node.Id(filename); 
         // Store node with filename as ID to retrieve it easily later
         nodeMap[filename] = node;
         _graph.addNode(node);
         
         // Note: graphview Node.Id uses the value as key. 
         // Ideally we want to store the full path or a unique ID if filenames collide, 
         // but for Obsidian flatten structure/simple view, filename is ok for now.
       }

       // 2. Create Edges
       final linkRegex = RegExp(r'\[\[(.*?)\]\]');
       
       for (var file in files) {
         if (file is File) {
            final content = await file.readAsString();
            final sourceName = file.uri.pathSegments.last.replaceAll('.md', '');
            final sourceNode = nodeMap[sourceName];

            if (sourceNode != null) {
              final matches = linkRegex.allMatches(content);
              for (final match in matches) {
                var targetName = match.group(1) ?? '';
                // Handle aliases [[Target|Alias]] -> Target
                if (targetName.contains('|')) {
                  targetName = targetName.split('|').first;
                }
                // Handle sub-headers [[Target#Header]] -> Target
                 if (targetName.contains('#')) {
                  targetName = targetName.split('#').first;
                }
                
                final targetNode = nodeMap[targetName];
                if (targetNode != null && sourceNode != targetNode) {
                  // Avoid self-loops for now if desired, or keep them.
                  // Avoid duplicate edges? graphview allows multiple edges usually.
                  _graph.addEdge(sourceNode, targetNode);
                }
              }
            }
         }
       }

    } catch (e) {
      print('Error loading graph: $e');
    } finally {
      _isLoadingGraph = false;
      notifyListeners();
    }
    
  }
}
