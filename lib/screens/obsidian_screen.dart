import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:obsigiac/providers/obsidian_provider.dart';
import 'package:graphview/GraphView.dart';

class ObsidianScreen extends StatefulWidget {
  const ObsidianScreen({super.key});

  @override
  State<ObsidianScreen> createState() => _ObsidianScreenState();
}

class _ObsidianScreenState extends State<ObsidianScreen> {
  // Mobile toggle state
  bool _showGraphViewMobile = false;

  // Graph configuration
  final Algorithm _algorithm = FruchtermanReingoldAlgorithm(
    FruchtermanReingoldConfiguration(iterations: 1000),
  ); // Force directed
  final Paint _paint = Paint()
    ..color = Colors.grey.withOpacity(0.5)
    ..strokeWidth = 1
    ..style = PaintingStyle.stroke;

  @override
  void initState() {
    super.initState();
    // Load graph data when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ObsidianProvider>(context, listen: false).loadGraphData();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Determine screen width for responsive layout
    final isDesktop = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, isDesktop),
            const SizedBox(height: 16),
            if (!isDesktop) ...[
              Center(
                child: SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment<bool>(
                      value: false,
                      label: Text('Folders'),
                      icon: Icon(Icons.folder),
                    ),
                    ButtonSegment<bool>(
                      value: true,
                      label: Text('Graph'),
                      icon: Icon(Icons.hub),
                    ),
                  ],
                  selected: {_showGraphViewMobile},
                  onSelectionChanged: (Set<bool> newSelection) {
                    setState(() {
                      _showGraphViewMobile = newSelection.first;
                    });
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],

            Expanded(
              child: isDesktop
                  ? Row(
                      // Split View for Desktop
                      children: [
                        SizedBox(width: 300, child: _buildFolderView()),
                        const VerticalDivider(),
                        Expanded(child: _buildGraphView()),
                      ],
                    )
                  : ( // Toggle View for Mobile
                    _showGraphViewMobile
                        ? _buildGraphView()
                        : _buildFolderView()),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          final provider = Provider.of<ObsidianProvider>(
            context,
            listen: false,
          );
          provider.checkVaultStatus();
          provider.loadFolders();
          provider.loadGraphData();
        },
        child: const Icon(Icons.refresh),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDesktop) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('Obsidian Vault', style: Theme.of(context).textTheme.displayLarge),
        Consumer<ObsidianProvider>(
          builder: (context, provider, child) {
            return Row(
              children: [
                // Hide sync button if showing graph on mobile to save space?
                // Or just keep it. Keeping it for now.
                TextButton.icon(
                  onPressed: provider.isLoading
                      ? null
                      : () => provider.syncVault(),
                  icon: provider.isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.sync),
                  label: const Text('Sync to GitHub'),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildGraphView() {
    return Consumer<ObsidianProvider>(
      builder: (context, provider, child) {
        if (provider.isLoadingGraph) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Building Graph...'),
              ],
            ),
          );
        }

        if (provider.graph.nodes.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.hub,
                  size: 64,
                  color: Theme.of(
                    context,
                  ).colorScheme.secondary.withOpacity(0.5),
                ),
                const SizedBox(height: 16),
                const Text('No graph data found. Ensure .md files exist.'),
              ],
            ),
          );
        }

        return Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.withOpacity(0.2)),
            borderRadius: BorderRadius.circular(12),
            color: Theme.of(
              context,
            ).colorScheme.surfaceVariant.withOpacity(0.3),
          ),
          child: InteractiveViewer(
            constrained: false, // Important for GraphView
            boundaryMargin: const EdgeInsets.all(1000),
            minScale: 0.01,
            maxScale: 5.6,
            child: GraphView(
              graph: provider.graph,
              algorithm: _algorithm,
              paint: _paint,
              builder: (Node node) {
                // The builder returns the widget for each node.
                var nodeId = node.key?.value as String;
                return _buildNodeWidget(nodeId);
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildNodeWidget(String label) {
    return Tooltip(
      message: label,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              spreadRadius: 1,
              blurRadius: 2,
            ),
          ],
        ),
        child: Text(
          label.length > 2
              ? label.substring(0, 2).toUpperCase()
              : label, // Short label
          style: TextStyle(
            color: Theme.of(context).colorScheme.onPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 10,
          ),
        ),
      ),
    );
  }

  Widget _buildFolderView() {
    return Consumer<ObsidianProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading && provider.folders.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.folders.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.folder_open,
                  size: 64,
                  color: Theme.of(context).colorScheme.secondary,
                ),
                const SizedBox(height: 16),
                const Text('No folders found'),
              ],
            ),
          );
        }

        return ListView.separated(
          itemCount: provider.folders.length,
          separatorBuilder: (context, index) => const Divider(),
          itemBuilder: (context, index) {
            final folder = provider.folders[index];
            return ListTile(
              leading: const Icon(Icons.folder, color: Colors.amber),
              title: Text(
                folder.name,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      folder.lastCommitDate,
                      style: TextStyle(
                        fontSize: 10,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
