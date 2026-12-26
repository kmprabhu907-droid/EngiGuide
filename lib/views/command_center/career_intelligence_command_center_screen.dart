import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/command_center_model.dart';
import '../../models/evidence_gap_closure_model.dart';
import '../../services/career_command_center_service.dart';
import '../../services/career_intelligence_explanation_service.dart';
import '../../providers/career_os_provider.dart';
import '../../providers/project_provider.dart';
import '../gap/gap_closure_detail_screen.dart';
import '../impact/change_impact_detail_screen.dart';
import '../career/career_explorer_screen.dart';
import '../explainability/career_explanation_bottom_sheet.dart';

class CareerIntelligenceCommandCenterScreen extends StatefulWidget {
  const CareerIntelligenceCommandCenterScreen({super.key});

  @override
  State<CareerIntelligenceCommandCenterScreen> createState() => _CareerIntelligenceCommandCenterScreenState();
}

class _CareerIntelligenceCommandCenterScreenState extends State<CareerIntelligenceCommandCenterScreen> {
  String _viewMode = 'FOCUS'; // 'FOCUS' or 'FULL'

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final careerOsProvider = context.watch<CareerOSProvider>();
    final projectProvider = context.watch<ProjectProvider>();

    final primaryCareer = careerOsProvider.primaryCareer;

    final data = CareerCommandCenterService.assembleCommandCenter(
      primaryCareer: primaryCareer,
      completedSkillIds: careerOsProvider.completedSkills.toSet(),
      portfolio: projectProvider.portfolio,
      viewMode: _viewMode,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Career Intelligence Command Center'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh Command Center',
            onPressed: () {
              setState(() {});
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Command Center outputs refreshed.')),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. HERO HEADER
              Container(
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
                          child: const Text('CAREER INTELLIGENCE', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                        const Spacer(),
                        const Text('Unified Orchestration Layer', style: TextStyle(fontSize: 10, color: Colors.grey)),
                      ],
                    ),
                    const SizedBox(height: 12),

                    const Text('One Screen. One Source of Truth. One Next Action.', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),

                    const Text(
                      'Aggregates outputs from Career OS, Gap Closure, Opportunity Matching, Strategy, Action Engine, and Continuous Verification with full explainability.',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                    const SizedBox(height: 12),

                    // VIEW MODE SWITCHER TABS
                    Row(
                      children: [
                        ChoiceChip(
                          label: const Text('FOCUS MODE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                          selected: _viewMode == 'FOCUS',
                          onSelected: (sel) {
                            if (sel) setState(() => _viewMode = 'FOCUS');
                          },
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: const Text('FULL INTELLIGENCE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                          selected: _viewMode == 'FULL',
                          onSelected: (sel) {
                            if (sel) setState(() => _viewMode = 'FULL');
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // 2. CURRENT CAREER CARD
              _buildCurrentCareerCard(context, data, isDark),

              const SizedBox(height: AppSpacing.md),

              // 3. TODAY'S MOST IMPORTANT ACTION
              _buildPriorityActionCard(context, data, isDark),

              const SizedBox(height: AppSpacing.md),

              // 4. CAREER STATE SNAPSHOT GRID
              _buildStateSnapshotGrid(context, data, isDark),

              if (_viewMode == 'FULL') ...[
                const SizedBox(height: AppSpacing.md),

                // 5. TOP EVIDENCE GAP ALERT
                if (data.highestPriorityGap != null) _buildGapAlertCard(context, data.highestPriorityGap!, isDark),

                const SizedBox(height: AppSpacing.md),

                // 6. RECENT CHANGE IMPACT ALERT
                if (data.recentChange != null) _buildRecentChangeCard(context, data.recentChange!, isDark),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentCareerCard(BuildContext context, CareerCommandCenterData data, bool isDark) {
    if (data.primaryCareer == null) {
      return Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              const Text('No Primary Career Goal Selected', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 4),
              const Text('Choose a career direction to activate Career Intelligence.', style: TextStyle(fontSize: 11, color: Colors.grey)),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CareerExplorerScreen())),
                child: const Text('EXPLORE CAREERS'),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(data.primaryCareer!.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
                IconButton(
                  icon: const Icon(Icons.info_outline, size: 18, color: AppColors.primaryBlue),
                  tooltip: 'Why this career?',
                  onPressed: () {
                    final exp = CareerIntelligenceExplanationService.explainCareer(data.primaryCareer!);
                    CareerExplanationBottomSheet.show(context, exp);
                  },
                ),
                Chip(
                  visualDensity: VisualDensity.compact,
                  backgroundColor: AppColors.primaryBlue.withValues(alpha: 0.15),
                  label: Text(data.careerDomain, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text('Primary Goal: Active Target Career', style: TextStyle(fontSize: 11, color: Colors.grey)),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CareerExplorerScreen())),
                    child: const Text('CHANGE GOAL', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriorityActionCard(BuildContext context, CareerCommandCenterData data, bool isDark) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.star_rounded, size: 16, color: Colors.amber),
                const SizedBox(width: 6),
                const Text('TODAY\'S HIGHEST-PRIORITY ACTION', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey)),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    final exp = CareerIntelligenceExplanationService.explainAction(
                      actionTitle: data.nextBestAction,
                      reason: data.actionReason,
                      relatedGap: data.highestPriorityGap,
                    );
                    CareerExplanationBottomSheet.show(context, exp);
                  },
                  child: const Text('WHY?', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
                ),
              ],
            ),
            const SizedBox(height: 4),

            Text(data.nextBestAction, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('Why: ${data.actionReason}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
            const SizedBox(height: 12),

            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(38),
              ),
              icon: const Icon(Icons.play_arrow_rounded, size: 16),
              label: const Text('START ACTION NOW', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Starting action: ${data.nextBestAction}')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStateSnapshotGrid(BuildContext context, CareerCommandCenterData data, bool isDark) {
    return Row(
      children: [
        _buildMetricTile('Learning', '${data.learningCompletedCount} done', Colors.blue),
        const SizedBox(width: 8),
        _buildMetricTile('Projects', '${data.projectsCompletedCount} built', Colors.teal),
        const SizedBox(width: 8),
        _buildMetricTile('Evidence', '${data.evidenceLinkedCount} linked', Colors.purple),
        const SizedBox(width: 8),
        _buildMetricTile('Gaps', '${data.openGapsCount} open', Colors.orange),
      ],
    );
  }

  Widget _buildMetricTile(String title, String subtitle, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Text(title, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 2),
            Text(subtitle, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Widget _buildGapAlertCard(BuildContext context, EvidenceGapClosure gap, bool isDark) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.warning_amber_rounded, size: 16, color: Colors.orange),
                const SizedBox(width: 6),
                const Text('EVIDENCE GAP ALERT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.orange)),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    final exp = CareerIntelligenceExplanationService.explainGap(gap);
                    CareerExplanationBottomSheet.show(context, exp);
                  },
                  child: const Text('WHY OPEN?', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.orange)),
                ),
              ],
            ),
            const SizedBox(height: 4),

            Text(gap.requirementName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            const SizedBox(height: 2),
            Text(gap.reasonOpen, style: const TextStyle(fontSize: 10, color: Colors.grey)),
            const SizedBox(height: 10),

            OutlinedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => GapClosureDetailScreen(gap: gap)),
                );
              },
              child: const Text('CLOSE GAP WORKFLOW', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentChangeCard(BuildContext context, res, bool isDark) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.sync_rounded, size: 16, color: AppColors.primaryBlue),
                const SizedBox(width: 6),
                const Text('RECENT CAREER INTELLIGENCE CHANGE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    final exp = CareerIntelligenceExplanationService.explainChange(res);
                    CareerExplanationBottomSheet.show(context, exp);
                  },
                  child: const Text('WHY?', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
                ),
              ],
            ),
            const SizedBox(height: 4),

            Text(res.summary, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
            const SizedBox(height: 10),

            OutlinedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ChangeImpactDetailScreen(result: res)),
                );
              },
              child: const Text('VIEW CHANGE IMPACT', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
