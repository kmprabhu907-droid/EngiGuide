import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/branch_model.dart';
import '../../models/career_model.dart';
import '../../providers/career_provider.dart';
import '../../services/skill_service.dart';
import '../../widgets/animated_press_card.dart';
import '../../widgets/section_header.dart';
import '../skills/skill_detail_screen.dart';
import 'career_detail_screen.dart';
import 'career_explorer_screen.dart';
import 'domains_explorer_screen.dart';
import 'career_discovery_screen.dart';
import 'career_comparison_screen.dart';
import 'project_hub_screen.dart';
import 'placement_prep_screen.dart';
import 'personalized_roadmap_screen.dart';
import 'roadmap_wizard_screen.dart';
import 'my_career_os_screen.dart';
import '../command_center/career_intelligence_command_center_screen.dart';
import '../strategy/career_strategy_screen.dart';
import '../scenario/future_scenario_lab_screen.dart';
import '../gap/evidence_gap_closure_screen.dart';
import '../graph/career_evidence_graph_screen.dart';
import '../execution/career_execution_board_screen.dart';
import '../decision/career_decision_intelligence_screen.dart';
import '../opportunity/opportunity_matching_screen.dart';
import '../impact/change_impact_center_screen.dart';
import '../intelligence/career_progress_intelligence_screen.dart';

class CareerRoadmapsScreen extends StatelessWidget {
  final BranchModel? targetBranch;
  final CareerModel? targetCareer;

  const CareerRoadmapsScreen({
    super.key,
    this.targetBranch,
    this.targetCareer,
  });

  @override
  Widget build(BuildContext context) {
    final careerProvider = context.watch<CareerProvider>();
    final roadmaps = careerProvider.roadmaps;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final activeGoal = targetCareer ?? careerProvider.activeCareerGoal;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          targetBranch != null
              ? '${targetBranch!.shortName} Roadmap'
              : (targetCareer != null ? '${targetCareer!.name} Roadmap' : 'Career & Growth Hub'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.dashboard_rounded, color: AppColors.accentCyan),
            tooltip: 'Command Center',
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const CareerIntelligenceCommandCenterScreen()));
            },
          ),
          IconButton(
            icon: const Icon(Icons.hub_rounded, color: AppColors.primaryBlue),
            tooltip: 'Career OS Hub',
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const MyCareerOsScreen()));
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. MY CAREER GOAL HERO SECTION
              _buildCareerGoalHero(context, activeGoal, careerProvider, isDark),
              const SizedBox(height: AppSpacing.md),

              // 1.5 PERSONALIZED ROADMAP BANNER
              _buildPersonalizedRoadmapBanner(context, careerProvider, isDark),
              const SizedBox(height: AppSpacing.lg),

              // 2. QUICK ACTIONS (4 ACTIONS)
              _buildQuickActions(context, isDark),
              const SizedBox(height: AppSpacing.xl),

              // 2.5 CAREER INTELLIGENCE SUITE (PHASE 13)
              _buildCareerIntelligenceSuite(context, isDark),
              const SizedBox(height: AppSpacing.xl),

              // 3. TARGET BRANCH TAILORED ROADMAP (IF ACCESSED FROM BRANCH)
              if (targetBranch != null) ...[
                _buildBranchRoadmapCard(context, targetBranch!, isDark),
                const SizedBox(height: AppSpacing.xl),
              ],

              // 4. TAILORED CAREER MILESTONES (IF ACTIVE GOAL IS SET)
              if (activeGoal != null) ...[
                _buildActiveGoalRoadmap(context, activeGoal, isDark),
                const SizedBox(height: AppSpacing.xl),
              ],

              // 5. RECOMMENDED SKILLS & COURSES FOR ACTIVE GOAL
              if (activeGoal != null) ...[
                _buildGoalSkills(context, activeGoal, isDark),
                const SizedBox(height: AppSpacing.xl),
              ],

              // 6. SHORTCUTS: PLACEMENT PREP & PROJECT HUB
              _buildPrepAndProjectsShortcuts(context, isDark),
              const SizedBox(height: AppSpacing.xl),

              // 7. INDUSTRY CAREER ROADMAP TRACKERS
              const SectionHeader(
                title: 'Industry Career Paths',
                subtitle: 'Structured engineering specializations & market demand',
              ),
              const SizedBox(height: AppSpacing.sm),

              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: roadmaps.length,
                itemBuilder: (context, index) {
                  final roadmap = roadmaps[index];
                  final progress = roadmap.completionPercentage;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: AnimatedPressCard(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CareerDetailScreen(roadmap: roadmap),
                          ),
                        );
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(AppSpacing.sm),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryBlue.withValues(alpha: 0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(_getIconData(roadmap.iconName), color: AppColors.primaryBlue, size: 20),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      roadmap.title,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                    ),
                                    Text(
                                      'Target CTC: ${roadmap.salaryRange}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '${(progress * 100).toInt()}%',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryBlue,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            child: LinearProgressIndicator(
                              value: progress,
                              backgroundColor: isDark ? Colors.grey[800] : Colors.grey[200],
                              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryBlue),
                              minHeight: 6,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: roadmap.requiredSkills.take(3).map((skill) {
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(skill, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600)),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }

  // --- SUB-WIDGET BUILDERS ---

  Widget _buildPersonalizedRoadmapBanner(BuildContext context, CareerProvider provider, bool isDark) {
    final roadmap = provider.activePersonalizedRoadmap;

    if (roadmap != null) {
      final progressPercent = (roadmap.overallProgress * 100).toInt();
      return AnimatedPressCard(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PersonalizedRoadmapScreen()),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: AppColors.successGreen.withValues(alpha: 0.5), width: 1.5),
            boxShadow: AppShadows.subtle(context),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.successGreen.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.alt_route_rounded, color: AppColors.successGreen, size: 22),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.successGreen.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'ACTIVE ROADMAP',
                            style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppColors.successGreen),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '$progressPercent% Done',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.successGreen),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${roadmap.careerId.replaceAll('_', ' ').toUpperCase()} Curriculum',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    Text(
                      '${roadmap.branchId} • ${roadmap.currentLevel} • ${roadmap.completedTasksCount}/${roadmap.totalTasksCount} tasks',
                      style: TextStyle(fontSize: 11, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.successGreen),
            ],
          ),
        ),
      );
    }

    return AnimatedPressCard(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const RoadmapWizardScreen()),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
                : [const Color(0xFFEFF6FF), const Color(0xFFDBEAFE)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.3)),
          boxShadow: AppShadows.subtle(context),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primaryBlue.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.auto_awesome_rounded, color: AppColors.primaryBlue, size: 22),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Intelligent Roadmap Wizard',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.primaryBlue),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Build a 6-level personalized roadmap from branch, level & study time.',
                    style: TextStyle(fontSize: 11, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primaryBlue,
                borderRadius: BorderRadius.circular(AppRadius.button),
              ),
              child: const Text(
                'Start',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCareerGoalHero(BuildContext context, CareerModel? activeGoal, CareerProvider provider, bool isDark) {
    if (activeGoal != null) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.star_rounded, size: 14, color: AppColors.accentAmber),
                      SizedBox(width: 4),
                      Text('MY CAREER GOAL', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white)),
                    ],
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 18, color: Colors.white70),
                  tooltip: 'Change Goal',
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const CareerExplorerScreen()));
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              activeGoal.name,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 4),
            Text(
              activeGoal.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.9)),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primaryBlue,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => CareerDetailScreen(career: activeGoal)));
                  },
                  child: const Text('View Career Deep Dive', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                ),
              ],
            ),
          ],
        ),
      );
    }

    // If no career goal is chosen yet
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.flag_rounded, color: AppColors.primaryBlue, size: 20),
              SizedBox(width: 8),
              Text(
                'Personalize Your Engineering Journey',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.primaryBlue),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Choose a career goal to personalize ENGIGUIDE.',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            'Receive tailored skill paths, project recommendations, and curated milestone roadmaps.',
            style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  visualDensity: VisualDensity.compact,
                ),
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const CareerDiscoveryScreen()));
                },
                icon: const Icon(Icons.auto_awesome_rounded, size: 14),
                label: const Text('Find My Career', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact),
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const CareerExplorerScreen()));
                },
                child: const Text('Browse All', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, bool isDark) {
    final actions = [
      {'title': 'My Roadmap', 'subtitle': 'AI 6-Level Path', 'icon': Icons.alt_route_rounded, 'screen': const PersonalizedRoadmapScreen()},
      {'title': 'Roadmap Wizard', 'subtitle': 'Custom Builder', 'icon': Icons.auto_awesome_outlined, 'screen': const RoadmapWizardScreen()},
      {'title': 'Explore Careers', 'subtitle': 'All 9 Groups', 'icon': Icons.work_outline_rounded, 'screen': const CareerExplorerScreen()},
      {'title': 'Explore Domains', 'subtitle': '32 Tech Fields', 'icon': Icons.hub_outlined, 'screen': const DomainsExplorerScreen()},
      {'title': 'Find My Career', 'subtitle': 'Questionnaire', 'icon': Icons.psychology_outlined, 'screen': const CareerDiscoveryScreen()},
      {'title': 'Compare Careers', 'subtitle': 'Side-by-Side', 'icon': Icons.compare_arrows_rounded, 'screen': const CareerComparisonScreen()},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 2.3,
      ),
      itemCount: actions.length,
      itemBuilder: (context, index) {
        final a = actions[index];
        return AnimatedPressCard(
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => a['screen'] as Widget));
          },
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.xs + 2),
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.card),
                ),
                child: Icon(a['icon'] as IconData, color: AppColors.primaryBlue, size: 18),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(a['title'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    Text(a['subtitle'] as String, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCareerIntelligenceSuite(BuildContext context, bool isDark) {
    final suiteItems = [
      {
        'title': 'Command Center',
        'subtitle': 'One Source of Truth',
        'icon': Icons.dashboard_rounded,
        'color': AppColors.accentTeal,
        'screen': const CareerIntelligenceCommandCenterScreen(),
      },
      {
        'title': 'Career OS Hub',
        'subtitle': '16 Subsystems Overview',
        'icon': Icons.hub_rounded,
        'color': AppColors.primaryBlue,
        'screen': const MyCareerOsScreen(),
      },
      {
        'title': 'Career Strategy',
        'subtitle': 'Trajectory & Readiness',
        'icon': Icons.psychology_rounded,
        'color': Colors.deepPurple,
        'screen': const CareerStrategyScreen(),
      },
      {
        'title': 'What-If Lab',
        'subtitle': 'Career Path Simulator',
        'icon': Icons.science_rounded,
        'color': Colors.indigo,
        'screen': const FutureScenarioLabScreen(),
      },
      {
        'title': 'Gap Closure',
        'subtitle': 'Actionable Fixes',
        'icon': Icons.build_circle_outlined,
        'color': Colors.orange,
        'screen': const EvidenceGapClosureScreen(),
      },
      {
        'title': 'Evidence Graph',
        'subtitle': 'Interactive DAG Map',
        'icon': Icons.auto_graph_rounded,
        'color': Colors.teal,
        'screen': const CareerEvidenceGraphScreen(),
      },
      {
        'title': 'Execution Board',
        'subtitle': 'Action Kanban',
        'icon': Icons.view_kanban_rounded,
        'color': Colors.blueGrey,
        'screen': const CareerExecutionBoardScreen(),
      },
      {
        'title': 'Decision Engine',
        'subtitle': 'Dilemmas & Trade-offs',
        'icon': Icons.balance_rounded,
        'color': Colors.brown,
        'screen': const CareerDecisionIntelligenceScreen(),
      },
      {
        'title': 'Opportunity Match',
        'subtitle': 'Requirement Verification',
        'icon': Icons.saved_search_rounded,
        'color': Colors.blue,
        'screen': const OpportunityMatchingScreen(),
      },
      {
        'title': 'Change Impact',
        'subtitle': 'Continuous Verification',
        'icon': Icons.track_changes_rounded,
        'color': Colors.redAccent,
        'screen': const ChangeImpactCenterScreen(),
      },
      {
        'title': 'Progress Analytics',
        'subtitle': 'Velocity & Forecasting',
        'icon': Icons.analytics_rounded,
        'color': Colors.green,
        'screen': const CareerProgressIntelligenceScreen(),
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Career Intelligence Systems',
          subtitle: 'Continuous verification, simulations, and decision intelligence',
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.2,
          ),
          itemCount: suiteItems.length,
          itemBuilder: (context, index) {
            final item = suiteItems[index];
            final color = item['color'] as Color;
            return AnimatedPressCard(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => item['screen'] as Widget),
                );
              },
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.xs + 2),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppRadius.card),
                    ),
                    child: Icon(item['icon'] as IconData, color: color, size: 20),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['title'] as String,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          item['subtitle'] as String,
                          style: const TextStyle(fontSize: 9, color: Colors.grey),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildBranchRoadmapCard(BuildContext context, BranchModel branch, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primaryBlue, AppColors.accentViolet],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  branch.shortName,
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 12),
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'BRANCH TAILORED ROADMAP',
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white70, fontSize: 11, letterSpacing: 0.8),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text('Personalized Roadmap: ${branch.name}', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _buildStageRow('Stage 1: Beginner Foundations', branch.beginnerSkills),
          _buildStageRow('Stage 2: Intermediate Specialization', branch.intermediateSkills),
          _buildStageRow('Stage 3: Advanced Industry Mastery', branch.advancedSkills),
          _buildStageRow('Stage 4: Portfolio Capstone Projects', branch.recommendedProjects),
        ],
      ),
    );
  }

  Widget _buildActiveGoalRoadmap(BuildContext context, CareerModel career, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: isDark ? AppColors.darkDivider : AppColors.lightDivider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.alt_route_rounded, color: AppColors.primaryBlue, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${career.name} Milestone Roadmap',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildGoalStage('Stage 1: Foundations', career.beginnerSkills, Colors.teal),
          _buildGoalStage('Stage 2: Core Competencies', career.intermediateSkills, Colors.blue),
          _buildGoalStage('Stage 3: Advanced Specialization', career.advancedSkills, Colors.purple),
          _buildGoalStage('Stage 4: Portfolio Projects', career.recommendedProjects, Colors.deepOrange),
        ],
      ),
    );
  }

  Widget _buildGoalStage(String title, List<String> items, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
              const SizedBox(width: 6),
              Text(title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            items.isNotEmpty ? items.take(3).join(' • ') : 'Foundational skills and tools',
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalSkills(BuildContext context, CareerModel career, bool isDark) {
    final allSkills = SkillService.getAllSkills();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Recommended Skills for ${career.name}',
          subtitle: 'Connected directly from ENGIGUIDE Skills Hub',
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: career.requiredSkills.map((reqSkill) {
            final matched = allSkills.firstWhere(
              (s) => s.title.toLowerCase().contains(reqSkill.toLowerCase()) ||
                  reqSkill.toLowerCase().contains(s.title.toLowerCase()),
              orElse: () => allSkills.first,
            );

            return ActionChip(
              avatar: const Icon(Icons.school_outlined, size: 14),
              label: Text(reqSkill, style: const TextStyle(fontSize: 12)),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => SkillDetailScreen(skill: matched)),
                );
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildStageRow(String title, List<String> items) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle_outline_rounded, color: Colors.white70, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '$title: ${items.take(2).join(', ')}',
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrepAndProjectsShortcuts(BuildContext context, bool isDark) {
    return Row(
      children: [
        Expanded(
          child: AnimatedPressCard(
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const PlacementPrepScreen()));
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.work_history_outlined, color: AppColors.primaryBlue, size: 22),
                ),
                const SizedBox(height: AppSpacing.sm),
                const Text('Placement Prep', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 2),
                const Text('Interview Q&A, Aptitude', style: TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: AnimatedPressCard(
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const ProjectHubScreen()));
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: Colors.teal.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.folder_special_outlined, color: Colors.teal, size: 22),
                ),
                const SizedBox(height: AppSpacing.sm),
                const Text('Project Hub', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 2),
                const Text('Capstone & Mini Projects', style: TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  IconData _getIconData(String name) {
    switch (name) {
      case 'code':
        return Icons.code_rounded;
      case 'psychology':
        return Icons.psychology_rounded;
      case 'analytics':
        return Icons.analytics_rounded;
      case 'cloud':
        return Icons.cloud_outlined;
      case 'smartphone':
        return Icons.smartphone_rounded;
      case 'security':
        return Icons.security_rounded;
      default:
        return Icons.work_outline_rounded;
    }
  }
}
