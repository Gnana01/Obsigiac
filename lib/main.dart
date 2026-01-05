import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:obsigiac/utils/theme.dart';
import 'package:obsigiac/providers/app_provider.dart';
import 'package:obsigiac/providers/settings_provider.dart';
import 'package:obsigiac/providers/obsidian_provider.dart';
import 'package:obsigiac/providers/github_provider.dart';
import 'package:obsigiac/providers/task_provider.dart';
import 'package:obsigiac/screens/main_layout.dart';
import 'package:obsigiac/screens/auth_screen.dart';
import 'package:obsigiac/services/auth_service.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProxyProvider<SettingsProvider, ObsidianProvider>(
          create: (context) => ObsidianProvider(Provider.of<SettingsProvider>(context, listen: false)),
          update: (context, settings, previous) => ObsidianProvider(settings),
        ),
        ChangeNotifierProxyProvider<SettingsProvider, GithubProvider>(
          create: (context) => GithubProvider(Provider.of<SettingsProvider>(context, listen: false)),
          update: (context, settings, previous) => GithubProvider(settings),
        ),
        ChangeNotifierProxyProvider<SettingsProvider, TaskProvider>(
          create: (context) => TaskProvider(Provider.of<SettingsProvider>(context, listen: false)),
          update: (context, settings, previous) => TaskProvider(settings),
        ),
      ],
      child: MaterialApp(
        title: 'Obsigiac',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  _AuthWrapperState createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  final AuthService _authService = AuthService();
  bool? _isLoggedIn;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  void _checkLoginStatus() async {
    final isLoggedIn = await _authService.isLoggedIn();
    setState(() {
      _isLoggedIn = isLoggedIn;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoggedIn == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_isLoggedIn!) {
      return const MainLayout();
    } else {
      return const AuthScreen();
    }
  }
}
