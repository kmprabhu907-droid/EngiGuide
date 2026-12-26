import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/career_graph_model.dart';
import '../../services/career_evidence_graph_builder.dart';
import '../../providers/career_os_provider.dart';
import '../../providers/project_provider.dart';
import 'graph_node_detail_screen.dart';
import '../passport/career_passport_screen.dart';
import '../resume/resume_studio_screen.dart';

class CareerEvidenceGraphScreen extends StatefulWidget {
  const CareerEvidenceGraphScreen({super.key});

  @override
  State<CareerEvidenceGraphScreen> createState() => _CareerEvidenceGraphScreenState();
}

class _CareerEvidenceGraphScreenState extends State<CareerEvidenceGraphScreen> {
  String _selectedFilter = 'ALL';
  String? _pathFromId;
  String? _pathToId;
  List<String> _foundPath = [];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final careerOsProvider = context.watch<CareerOSProvider>();
    final projectProvider = context.watch<ProjectProvider>();

    final primaryCareer = careerOsProvider.primaryCareer;
    final completedSkills = careerOsProvider.completedSkills.toSet();

    final graphData = CareerEvidenceGraphBuilder.buildGraph(
      targetCareerId: primaryCareer?.id ?? 'data_scientist',
      completedSkillIds: completedSkills,
      portfolio: projectProvider.portfolio,
    );

    final brokenChains = CareerEvidenceGraphBuilder.detectBrokenChains(graphData.nodes, graphData.edges);

    final filteredNodes = _selectedFilter == 'ALL'
        ? graphData.nodes
        : graphData.nodes.where((n) => n.type == _selectedFilter).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Career Evidence Graph'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. HERO HEADER CARD
              _buildHeaderCard(graphData.nodes.length, graphData.edges.length, brokenChains.length, isDark),
              const SizedBox(height: AppSpacing.lg),

              // 2. PATH FINDER CARD
              _buildPathFinderCard(graphData, isDark),
              const SizedBox(height: AppSpacing.lg),

              // 3. FILTER TABS
              const Text('GRAPH NODES & RELATIONSHIPS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
              const SizedBox(height: 8),
              _buildFilterChips(),
              const SizedBox(height: AppSpacing.md),

              // 4. NODES LIST
              ...filteredNodes.map((n) => _buildNodeTile(n, graphData.edges, isDark)),
              const SizedBox(height: AppSpacing.lg),

              // 5. ACTION BUTTONS
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12)),
                      icon: const Icon(Icons.badge_rounded, size: 16),
                      label: const Text('CAREER PASSPORT', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const CareerPassportScreen()));
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      icon: const Icon(Icons.description_rounded, size: 16),
                      label: const Text('RESUME STUDIO', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const ResumeStudioScreen()));
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderCard(int nodeCount, int edgeCount, int gapCount, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF0F172A), const Color(0xFF1E293B)]
              : [const Color(0xFFEFF6FF), const Color(0xFFDBEAFE)],
        ),
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: AppColors.primaryBlue, borderRadius: BorderRadius.circular(4)),
                child: const Text('EVIDENCE RELATIONSHIP GRAPH', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
              const Spacer(),
              Chip(
                visualDensity: VisualDensity.compact,
                backgroundColor: (gapCount == 0 ? Colors.green : Colors.orange).withValues(alpha: 0.15),
                label: Text(
                  gapCount == 0 ? 'GRAPH HEALTHY' : '$gapCount EVIDENCE GAPS',
                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: gapCount == 0 ? Colors.green : Colors.orange),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('CONNECTED NODES', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
                    const SizedBox(height: 2),
                    Text('$nodeCount Nodes', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('VERIFIED EDGES', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
                    const SizedBox(height: 2),
                    Text('$edgeCount Edges', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.accentTeal)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPathFinderCard(CareerGraphData data, bool isDark) {
    final nodes = data.nodes;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.alt_route_rounded, size: 18, color: AppColors.primaryBlue),
                SizedBox(width: 8),
                Text('EVIDENCE PATH FINDER', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _pathFromId ?? (nodes.isNotEmpty ? nodes.first.id : null),
                    decoration: const InputDecoration(labelText: 'From Node'),
                    items: nodes.map((n) {
                      return DropdownMenuItem(value: n.id, child: Text(n.title, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11)));
                    }).toList(),
                    onChanged: (val) => setState(() => _pathFromId = val),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _pathToId ?? (nodes.length > 1 ? nodes.last.id : null),
                    decoration: const InputDecoration(labelText: 'To Node'),
                    items: nodes.map((n) {
                      return DropdownMenuItem(value: n.id, child: Text(n.title, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11)));
                    }).toList(),
                    onChanged: (val) => setState(() => _pathToId = val),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryBlue, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(40)),
              icon: const Icon(Icons.search_rounded, size: 16),
              label: const Text('FIND EVIDENCE CHAIN PATH', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
              onPressed: () {
                final from = _pathFromId ?? nodes.first.id;
                final to = _pathToId ?? nodes.last.id;
                final path = CareerEvidenceGraphBuilder.findPath(from, to, data.edges);
                setState(() {
                  _foundPath = path;
                });
              },
            ),

            if (_foundPath.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.green.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)),
                child: Text('Path Chain: ${_foundPath.join(" → ")}', style: const TextStyle(fontSize: 10, fontFamily: 'monospace', color: Colors.green)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    final filters = ['ALL', 'LEARNING', 'SKILL', 'PROJECT', 'CAREER', 'OPPORTUNITY'];

    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: filters.map((f) {
        final isSelected = _selectedFilter == f;
        return FilterChip(
          selected: isSelected,
          label: Text(f, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: isSelected ? Colors.white : AppColors.primaryBlue)),
          selectedColor: AppColors.primaryBlue,
          onSelected: (val) {
            setState(() {
              _selectedFilter = f;
            });
          },
        );
      }).toList(),
    );
  }

  Widget _buildNodeTile(CareerGraphNode node, List<CareerGraphEdge> edges, bool isDark) {
    final outgoingEdges = edges.where((e) => e.sourceNodeId == node.id).toList();

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
      child: ListTile(
        dense: true,
        leading: Icon(_getNodeIcon(node.type), color: AppColors.primaryBlue),
        title: Text(node.title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        subtitle: Text('Type: ${node.type} • Subtitle: ${node.subtitle}', style: const TextStyle(fontSize: 10, color: Colors.grey)),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(color: Colors.green.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(4)),
          child: Text('${outgoingEdges.length} Edges', style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.green)),
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => GraphNodeDetailScreen(node: node, edges: outgoingEdges)),
          );
        },
      ),
    );
  }

  IconData _getNodeIcon(String type) {
    switch (type) {
      case 'LEARNING':
        return Icons.menu_book_rounded;
      case 'SKILL':
        return Icons.stars_rounded;
      case 'PROJECT':
        return Icons.folder_rounded;
      case 'CAREER':
        return Icons.flag_rounded;
      case 'OPPORTUNITY':
        return Icons.business_center_rounded;
      default:
        return Icons.blur_on_rounded;
    }
  }
}
