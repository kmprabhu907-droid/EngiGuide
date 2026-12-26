import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/career_action_model.dart';
import '../../services/career_progress_intelligence_service.dart';
import '../../providers/user_provider.dart';
import '../../providers/career_os_provider.dart';
import '../../providers/project_provider.dart';
import 'requirement_detail_screen.dart';
import '../graph/career_evidence_graph_screen.dart';
import '../action/career_action_center_screen.dart';

class CareerProgressIntelligenceScreen extends StatelessWidget {
  const CareerProgressIntelligenceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = context.watch<UserProvider>().userProfile;
    final careerOsProvider = context.watch<CareerOSProvider>();
    final projectProvider = context.watch<ProjectProvider>();

    final primaryCareer = careerOsProvider.primaryCareer;
    final completedSkills = careerOsProvider.completedSkills.toSet();

    final snapshot = CareerProgressIntelligenceService.getSnapshot(
      targetCareerId: primaryCareer?.id ?? 'data_scientist',
      completedSkillIds: completedSkills,
      portfolio: projectProvider.portfolio,
      userId: user.uid,
    );

    final matrix = CareerProgressIntelligenceService.getCareerMatrix(
      targetCareerId: primaryCareer?.id ?? 'data_scientist',
      completedSkillIds: completedSkills,
      portfolio: projectProvider.portfolio,
    );

    final oppCoverage = CareerProgressIntelligenceService.getOpportunityCoverage(
      completedSkillIds: completedSkills,
    );

    final brokenChains = CareerProgressIntelligenceService.getBrokenChains(
      targetCareerId: primaryCareer?.id ?? 'data_scientist',
      completedSkillIds: completedSkills,
      portfolio: projectProvider.portfolio,
    );

    final nextFocus = CareerProgressIntelligenceService.getNextFocus(
      userId: user.uid,
      targetCareerId: primaryCareer?.id ?? 'data_scientist',
      completedSkillIds: completedSkills,
      portfolio: projectProvider.portfolio,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Career Progress Intelligence'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. HERO GOAL BANNER
              _buildHeaderCard(primaryCareer?.name ?? 'Target Career Goal', isDark),
              const SizedBox(height: AppSpacing.lg),

              // 2. PROGRESS SNAPSHOT CARDS
              const Text('PROGRESS SNAPSHOT', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
              const SizedBox(height: 8),
              _buildSnapshotGrid(snapshot, isDark),
              const SizedBox(height: AppSpacing.lg),

              // 3. CAREER REQUIREMENT MATRIX
              const Text('CAREER REQUIREMENT MATRIX', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
              const SizedBox(height: 8),
              ...matrix.map((m) => _buildMatrixTile(context, m, isDark)),
              const SizedBox(height: AppSpacing.lg),

              // 4. OPPORTUNITY COVERAGE PANEL
              const Text('OPPORTUNITY REQUIREMENT COVERAGE', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
              const SizedBox(height: 8),
              ...oppCoverage.map((o) => _buildOppCoverageTile(o, isDark)),
              const SizedBox(height: AppSpacing.lg),

              // 5. EVIDENCE GAPS & BLOCKERS
              if (brokenChains.isNotEmpty) ...[
                const Text('EVIDENCE GAPS & CHAIN BREAKS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
                const SizedBox(height: 8),
                ...brokenChains.map((gap) => _buildGapTile(gap, isDark)),
                const SizedBox(height: AppSpacing.lg),
              ],

              // 6. NEXT FOCUS SPOTLIGHT
              if (nextFocus != null) ...[
                const Text('NEXT FOCUS RECOMMENDATION', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
                const SizedBox(height: 8),
                _buildNextFocusCard(context, nextFocus, isDark),
                const SizedBox(height: AppSpacing.lg),
              ],

              // 7. ACTION NAVIGATION BUTTONS
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12)),
                      icon: const Icon(Icons.bubble_chart_rounded, size: 16),
                      label: const Text('EVIDENCE GRAPH', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const CareerEvidenceGraphScreen()));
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
                      icon: const Icon(Icons.rocket_launch_rounded, size: 16),
                      label: const Text('ACTION CENTER', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const CareerActionCenterScreen()));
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

  Widget _buildHeaderCard(String careerGoal, bool isDark) {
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
                child: const Text('CAREER INTELLIGENCE', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
              const Spacer(),
              const Text('100% Deterministic Insights', style: TextStyle(fontSize: 10, color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 12),

          Text('Goal: $careerGoal', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),

          const Text(
            'Factual preparation tracking derived strictly from your recorded Learning Hub topics, portfolio projects, and evidence items.',
            style: TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildSnapshotGrid(ProgressSnapshotData snapshot, bool isDark) {
    return Row(
      children: [
        Expanded(
          child: _buildSnapshotMetric('Skills Learned', '${snapshot.completedSkillsCount}/${snapshot.totalRequiredSkillsCount}', AppColors.primaryBlue, isDark),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _buildSnapshotMetric('Projects Validated', '${snapshot.validatedProjectsCount}/${snapshot.portfolioProjectsCount}', Colors.green, isDark),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _buildSnapshotMetric('Total Evidence', '${snapshot.totalEvidenceItemsCount}', AppColors.accentTeal, isDark),
        ),
      ],
    );
  }

  Widget _buildSnapshotMetric(String label, String value, Color color, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.grey), textAlign: TextAlign.center),
          const SizedBox(height: 2),
          Text(value, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  Widget _buildMatrixTile(BuildContext context, SkillRequirementStatus item, bool isDark) {
    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
      child: ListTile(
        dense: true,
        title: Text(item.skillName, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        subtitle: Row(
          children: [
            _buildBadge('Learn', item.hasLearning),
            const SizedBox(width: 4),
            _buildBadge('Project', item.hasProject),
            const SizedBox(width: 4),
            _buildBadge('Validation', item.hasValidation),
          ],
        ),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: Colors.grey),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => RequirementDetailScreen(status: item)),
          );
        },
      ),
    );
  }

  Widget _buildBadge(String label, bool isDone) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
      decoration: BoxDecoration(
        color: (isDone ? Colors.green : Colors.grey).withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Text(
        '$label ${isDone ? "✓" : "✗"}',
        style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: isDone ? Colors.green : Colors.grey),
      ),
    );
  }

  Widget _buildOppCoverageTile(OpportunityCoverageItem opp, bool isDark) {
    final double ratio = opp.totalRequirementsCount > 0 ? (opp.matchedRequirementsCount / opp.totalRequirementsCount) : 0.0;

    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(opp.opportunityTitle, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                const Spacer(),
                Text('${(ratio * 100).round()}% Coverage', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
              ],
            ),
            const SizedBox(height: 2),
            Text(opp.organization, style: const TextStyle(fontSize: 10, color: Colors.grey)),
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: ratio,
              backgroundColor: Colors.grey.withValues(alpha: 0.2),
              color: AppColors.primaryBlue,
              minHeight: 4,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGapTile(String gapText, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, size: 16, color: Colors.orange),
          const SizedBox(width: 8),
          Expanded(
            child: Text(gapText, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }

  Widget _buildNextFocusCard(BuildContext context, CareerActionModel action, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.stars_rounded, size: 16, color: AppColors.primaryBlue),
              const SizedBox(width: 6),
              const Text('NEXT BEST FOCUS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
              const Spacer(),
              Chip(
                visualDensity: VisualDensity.compact,
                backgroundColor: Colors.red.withValues(alpha: 0.15),
                label: Text(action.priority, style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.red)),
              ),
            ],
          ),
          const SizedBox(height: 6),

          Text(action.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),

          Text(action.reason, style: const TextStyle(fontSize: 10, color: Colors.grey)),
        ],
      ),
    );
  }
}
