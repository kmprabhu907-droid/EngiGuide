import 'package:flutter/material.dart';
import '../../app/app_theme.dart';
import '../../models/career_graph_model.dart';

class GraphNodeDetailScreen extends StatelessWidget {
  final CareerGraphNode node;
  final List<CareerGraphEdge> edges;

  const GraphNodeDetailScreen({
    super.key,
    required this.node,
    required this.edges,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Graph Node Detail'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. HERO NODE CARD
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(color: AppColors.primaryBlue, borderRadius: BorderRadius.circular(4)),
                          child: Text(node.type, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(color: Colors.green.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(4)),
                          child: Text(node.status, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.green)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    Text(node.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),

                    Text(node.subtitle, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                    Text('Source ID: ${node.sourceId}', style: const TextStyle(fontSize: 10, color: Colors.grey)),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // 2. CONNECTED EDGES
              const Text('OUTGOING GRAPH RELATIONSHIPS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
              const SizedBox(height: 8),

              if (edges.isEmpty)
                const Text('No outgoing relationships recorded for this node.', style: TextStyle(fontSize: 11, color: Colors.grey))
              else
                ...edges.map((e) => _buildEdgeTile(e, isDark)),

              const SizedBox(height: AppSpacing.lg),

              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48),
                ),
                icon: const Icon(Icons.open_in_new_rounded, size: 16),
                label: const Text('OPEN RESOURCE NODE', style: TextStyle(fontWeight: FontWeight.bold)),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Inspecting node ${node.title}')),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEdgeTile(CareerGraphEdge edge, bool isDark) {
    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
      child: ListTile(
        dense: true,
        leading: const Icon(Icons.arrow_forward_rounded, size: 16, color: AppColors.primaryBlue),
        title: Text(edge.relationshipType, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
        subtitle: Text('Target: ${edge.targetNodeId}', style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ),
    );
  }
}
