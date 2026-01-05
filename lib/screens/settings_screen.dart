import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_selector/file_selector.dart';
import 'package:obsigiac/providers/settings_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _vaultPathController = TextEditingController();
  final TextEditingController _tokenController = TextEditingController();
  bool _obscureToken = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final settings = Provider.of<SettingsProvider>(context, listen: false);
      _vaultPathController.text = settings.vaultPath ?? '';
      _tokenController.text = settings.githubToken ?? '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Settings', style: Theme.of(context).textTheme.displayLarge),
            const SizedBox(height: 32),
            _buildSectionHeader('Obsidian Integration'),
            const SizedBox(height: 16),
            _buildVaultPathInput(context),
            const SizedBox(height: 32),
            _buildSectionHeader('GitHub Integration'),
            const SizedBox(height: 16),
            _buildTokenInput(context),
            const SizedBox(height: 32),
            _buildSaveButton(context),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
        color: Theme.of(context).colorScheme.secondary,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildVaultPathInput(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _vaultPathController,
            decoration: const InputDecoration(
              labelText: 'Vault Path',
              hintText: 'C:/Users/Name/Documents/MyVault',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.folder),
            ),
            readOnly: false, // Explicitly editable
          ),
        ),
        const SizedBox(width: 16),
        ElevatedButton.icon(
          onPressed: () async {
            final String? directoryPath = await getDirectoryPath();
            if (directoryPath != null) {
              _vaultPathController.text = directoryPath;
            }
          },
          icon: const Icon(Icons.folder_open),
          label: const Text('Browse'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          ),
        ),
      ],
    );
  }

  Widget _buildTokenInput(BuildContext context) {
    return TextField(
      controller: _tokenController,
      decoration: InputDecoration(
        labelText: 'GitHub Personal Access Token',
        hintText: 'ghp_...',
        border: const OutlineInputBorder(),
        prefixIcon: const Icon(Icons.key),
        suffixIcon: IconButton(
          icon: Icon(_obscureToken ? Icons.visibility : Icons.visibility_off),
          onPressed: () {
            setState(() {
              _obscureToken = !_obscureToken;
            });
          },
        ),
      ),
      obscureText: _obscureToken,
    );
  }

  Widget _buildSaveButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          final settings = Provider.of<SettingsProvider>(
            context,
            listen: false,
          );
          settings.setVaultPath(_vaultPathController.text);
          settings.setGithubToken(_tokenController.text);
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Settings Saved!')));
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 20),
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        child: const Text('Save Configuration'),
      ),
    );
  }
}
