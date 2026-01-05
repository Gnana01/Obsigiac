import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:obsigiac/providers/app_provider.dart';
import 'package:obsigiac/screens/dashboard_screen.dart';
import 'package:obsigiac/screens/settings_screen.dart';
import 'package:obsigiac/screens/obsidian_screen.dart';
import 'package:obsigiac/screens/github_screen.dart';
import 'package:obsigiac/screens/task_screen.dart';
// import 'package:obsigiac/screens/obsidian_screen.dart'; // To be created
// import 'package:obsigiac/screens/github_screen.dart';   // To be created
// import 'package:obsigiac/screens/misc_screen.dart';     // To be created

class MainLayout extends StatelessWidget {
  const MainLayout({super.key});

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    final isDesktop =
        MediaQuery.of(context).size.width > 800; // Simple responsive check

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1a1c29), Color(0xFF30354b)],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Row(
          children: [
            if (isDesktop)
              NavigationRail(
                backgroundColor: Colors.transparent,
                indicatorColor: Colors.white24,
                selectedLabelTextStyle: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
                unselectedLabelTextStyle: const TextStyle(
                  color: Colors.white70,
                ),
                selectedIndex: appProvider.currentIndex,
                onDestinationSelected: (int index) {
                  appProvider.setIndex(index);
                },
                labelType: NavigationRailLabelType.all,
                destinations: const [
                  NavigationRailDestination(
                    icon: Icon(Icons.dashboard_outlined, color: Colors.white70),
                    selectedIcon: Icon(Icons.dashboard, color: Colors.white),
                    label: Text('Dashboard'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.book_outlined, color: Colors.white70),
                    selectedIcon: Icon(Icons.book, color: Colors.white),
                    label: Text('Obsidian'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.code, color: Colors.white70),
                    selectedIcon: Icon(Icons.code_off, color: Colors.white),
                    label: Text('GitHub'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.task_alt, color: Colors.white70),
                    selectedIcon: Icon(Icons.task, color: Colors.white),
                    label: Text('Tasks'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.settings_outlined, color: Colors.white70),
                    selectedIcon: Icon(Icons.settings, color: Colors.white),
                    label: Text('Settings'),
                  ),
                ],
              ),
            Expanded(
              child: IndexedStack(
                index: appProvider.currentIndex,
                children: [
                  DashboardScreen(),
                  ObsidianScreen(),
                  GithubScreen(),
                  TaskScreen(),
                  SettingsScreen(),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: isDesktop
            ? null
            : BottomNavigationBar(
                currentIndex: appProvider.currentIndex,
                backgroundColor: const Color(
                  0xFF1a1c29,
                ), // Match gradient start
                selectedItemColor: Colors.white,
                unselectedItemColor: Colors.white60,
                onTap: (int index) {
                  appProvider.setIndex(index);
                },
                items: const [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.dashboard),
                    label: 'Dash',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.book),
                    label: 'Obsidian',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.code),
                    label: 'GitHub',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.task),
                    label: 'Tasks',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.settings),
                    label: 'Settings',
                  ),
                ],
              ),
      ),
    );
  }
}
