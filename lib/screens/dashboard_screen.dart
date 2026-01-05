import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:obsigiac/providers/obsidian_provider.dart';
import 'package:obsigiac/providers/github_provider.dart';
import 'package:obsigiac/services/api_service.dart';

import 'package:glassmorphism/glassmorphism.dart';

// Note: Staggered grid view might not be in pubspec, let's stick to standard Wrap or GridView to be safe without adding packages.
// Actually, let's use a nice custom LayoutBuilder grid.

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          Colors.transparent, // Global gradient from MainLayout shows through
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Dashboard',
              style: GoogleFonts.outfit(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Overview of your productive space.',
              style: GoogleFonts.outfit(fontSize: 16, color: Colors.white70),
            ),
            const SizedBox(height: 32),

            Consumer2<ObsidianProvider, GithubProvider>(
              builder: (context, obsidian, github, child) {
                return FutureBuilder<Map<String, dynamic>>(
                  future: ApiService().getDashboardStats(),
                  builder: (context, snapshot) {
                    final stats = snapshot.data ?? {};
                    final totalTasks = stats['totalTasks'] ?? 0;
                    final completedTasks = stats['completedTasks'] ?? 0;
                    final completionRate = stats['completionRate'] ?? 0;

                    return LayoutBuilder(
                      builder: (context, constraints) {
                        // Responsive Grid Calculation
                        final width = constraints.maxWidth;
                        final crossAxisCount = width > 600 ? 3 : 2;
                        final cardWidth =
                            (width - ((crossAxisCount - 1) * 16)) /
                            crossAxisCount;
                        const cardAspectRatio = 1.1;

                        return Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          children: [
                            _buildGlassStatCard(
                              context,
                              'Total Tasks',
                              '$totalTasks',
                              Icons.task_alt,
                              Colors.blueAccent,
                              cardWidth,
                            ),
                            _buildGlassStatCard(
                              context,
                              'Completed',
                              '$completedTasks',
                              Icons.check_circle_outline,
                              Colors.greenAccent,
                              cardWidth,
                            ),
                            _buildGlassStatCard(
                              context,
                              'Efficiency',
                              '${completionRate.toStringAsFixed(0)}%',
                              Icons.pie_chart_outline,
                              Colors.purpleAccent,
                              cardWidth,
                            ),
                            _buildGlassStatCard(
                              context,
                              'Obsidian Files',
                              '${obsidian.modifiedFiles.length}',
                              Icons.description_outlined,
                              Colors.amberAccent,
                              cardWidth,
                            ),
                            _buildGlassStatCard(
                              context,
                              'GitHub Repos',
                              '${github.repositories.length}',
                              Icons.code,
                              Colors.white,
                              cardWidth,
                            ),
                          ],
                        );
                      },
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGlassStatCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color accentColor,
    double width,
  ) {
    return GlassmorphicContainer(
      width: width,
      height: 140, // Fixed height for consistency
      borderRadius: 20,
      blur: 20,
      alignment: Alignment.bottomLeft,
      border: 2,
      linearGradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.white.withOpacity(0.1), Colors.white.withOpacity(0.05)],
      ),
      borderGradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.white.withOpacity(0.5), Colors.white.withOpacity(0.1)],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: accentColor, size: 20),
                ),
                // Little glow dot
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: GoogleFonts.outfit(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  title,
                  style: GoogleFonts.outfit(
                    fontSize: 14,
                    color: Colors.white60,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
