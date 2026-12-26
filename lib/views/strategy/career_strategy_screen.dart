import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/career_action_model.dart';
import '../../models/career_strategy_model.dart';
import '../../services/career_strategy_service.dart';
import '../../providers/user_provider.dart';
import '../../providers/career_os_provider.dart';
import '../../providers/project_provider.dart';
import 'opportunity_readiness_detail_screen.dart';
import '../execution/career_execution_board_screen.dart';
import '../intelligence/career_progress_intelligence_screen.dart';
import '../decision/career_decision_intelligence_screen.dart';

class CareerStrategyScreen extends StatelessWidget {
  const CareerStrategyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = context.watch<UserProvider>().userProfile;
    final careerOsProvider = context.watch<CareerOSProvider>();
    final projectProvider = context.watch<ProjectProvider>();

    final primaryCareer = careerOsProvider.primaryCareer;
    final completedSkills = careerOsProvider.completedSkills.toSet();

    final strategy = CareerStrategyService.getStrategy(
      userId: user.uid,
      primaryCareerId: primaryCareer?.id ?? 'data_scientist',
      completedSkillIds: completedSkills,
      portfolio: projectProvider.portfolio,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Career Strategy Workspace'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. HERO GOAL CARD
              _buildHeaderCard(strategy, isDark),
              const SizedBox(height: AppSpacing.lg),

              // 2. TOP STRATEGIC PRIORITIES
              const Text('TOP STRATEGIC PRIORITIES', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
              const SizedBox(height: 8),
              ...strategy.topPriorities.map((p) => _buildPriorityTile(context, p, isDark)),
              const SizedBox(height: AppSpacing.lg),

              // 3. CURRENT BLOCKERS PANEL
              if (strategy.currentBlockers.isNotEmpty) ...[
                const Text('CURRENT PREPARATION BLOCKERS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
                const SizedBox(height: 8),
                ...strategy.currentBlockers.map((b) => _buildBlockerTile(context, b, isDark)),
                const SizedBox(height: AppSpacing.lg),
              ],

              // 4. OPPORTUNITY READINESS BANNER
              _buildOpportunityReadinessBanner(context, strategy, isDark),
              const SizedBox(height: AppSpacing.lg),

              // 5. STRATEGY ENGINE NAVIGATION BUTTONS
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryBlue, foregroundColor: Colors.white, visualDensity: VisualDensity.compact),
                    icon: const Icon(Icons.playlist_add_check_rounded, size: 16),
                    label: const Text('Execution Board', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CareerExecutionBoardScreen())),
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white, visualDensity: VisualDensity.compact),
                    icon: const Icon(Icons.analytics_rounded, size: 16),
                    label: const Text('Progress Intelligence', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CareerProgressIntelligenceScreen())),
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white, visualDensity: VisualDensity.compact),
                    icon: const Icon(Icons.explore_rounded, size: 16),
                    label: const Text('Decision Intelligence', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CareerDecisionIntelligenceScreen())),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderCard(CareerStrategy strategy, bool isDark) {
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
                child: const Text('PREPARATION STRATEGY', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
              const Spacer(),
              Chip(
                visualDensity: VisualDensity.compact,
                backgroundColor: Colors.green.withValues(alpha: 0.15),
                label: Text('DATA QUALITY: ${strategy.dataQualityLabel}', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.green)),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Text('Goal: ${strategy.primaryCareerName}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),

          const Text(
            'Turn your current preparation into a focused strategy. Organizes learning requirements, project gaps, evidence links, and verified opportunity readiness.',
            style: TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildPriorityTile(BuildContext context, CareerActionModel action, bool isDark) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(action.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: Colors.red.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(4)),
                  child: Text(action.priority, style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.red)),
                ),
              ],
            ),
            const SizedBox(height: 6),

            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primaryBlue.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded, size: 14, color: AppColors.primaryBlue),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text('WHY THIS MATTERS: ${action.reason}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBlockerTile(BuildContext context, StrategyBlocker blocker, bool isDark) {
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
          const Icon(Icons.block_rounded, size: 18, color: Colors.orange),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(blocker.title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                Text(blocker.reason, style: const TextStyle(fontSize: 10, color: Colors.grey)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOpportunityReadinessBanner(BuildContext context, CareerStrategy strategy, bool isDark) {
    return Container(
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
              const Icon(Icons.verified_user_rounded, size: 18, color: AppColors.primaryBlue),
              const SizedBox(width: 6),
              const Text('VERIFIED OPPORTUNITY READINESS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              const Spacer(),
              Text('${strategy.verifiedOpportunitiesAnalyzed} Verified Opportunities', style: const TextStyle(fontSize: 9, color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 8),

          const Text(
            'Check how your recorded ENGIGUIDE preparation signals align with requirements from verified opportunities.',
            style: TextStyle(fontSize: 11, color: Colors.grey),
          ),
          const SizedBox(height: 10),

          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(38),
            ),
            icon: const Icon(Icons.checklist_rounded, size: 16),
            label: const Text('OPEN OPPORTUNITY CHECKLIST', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const OpportunityReadinessDetailScreen(opportunityId: 'opp_1')),
              );
            },
          ),
        ],
      ),
    );
  }
}
