import 'dart:io';

class GitService {
  Future<String> runGitCommand(List<String> args, String workingDirectory) async {
    try {
      final result = await Process.run('git', args, workingDirectory: workingDirectory, runInShell: true);
      if (result.exitCode != 0) {
        throw Exception('Git command failed: ${result.stderr}');
      }
      return result.stdout.toString().trim();
    } catch (e) {
      throw Exception('Failed to run git command: $e');
    }
  }

  Future<List<String>> checkStatus(String workingDirectory) async {
    try {
      final output = await runGitCommand(['status', '--porcelain'], workingDirectory);
      if (output.isEmpty) return [];
      return output.split('\n');
    } catch (e) {
      return ['Error checking status: $e'];
    }
  }

  Future<void> commitAndPush(String workingDirectory, String message) async {
    await runGitCommand(['add', '.'], workingDirectory);
    await runGitCommand(['commit', '-m', message], workingDirectory);
    await runGitCommand(['push'], workingDirectory);
  }

  Future<List<Map<String, String>>> getFoldersWithLastCommit(String workingDirectory) async {
    try {
      final dir = Directory(workingDirectory);
      if (!await dir.exists()) return [];

      final List<Map<String, String>> folders = [];
      final List<FileSystemEntity> entities = await dir.list().toList();

      for (final entity in entities) {
        if (entity is Directory) {
          final name = entity.uri.pathSegments.where((e) => e.isNotEmpty).last;
          if (name.startsWith('.') || name == '.git') continue;

          try {
            // Get relative commit date for this folder
            final result = await runGitCommand(
              ['log', '-1', '--format=%cr', '--', name],
              workingDirectory,
            );
            final date = result.isEmpty ? 'No commits' : result;
            folders.add({'name': name, 'lastCommit': date});
          } catch (e) {
            folders.add({'name': name, 'lastCommit': 'Unknown'});
          }
        }
      }
      return folders;
    } catch (e) {
      print('Error getting folders: $e');
      return [];
    }
  }
}
