import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../providers/user_provider.dart';
import '../../providers/career_os_provider.dart';

// Category 1: Core Orchestration
import '../command_center/career_intelligence_command_center_screen.dart';
import '../action/career_action_center_screen.dart';
import '../execution/career_execution_board_screen.dart';
import '../strategy/career_strategy_screen.dart';

// Category 2: Evidence & Verification
import '../passport/career_passport_screen.dart';
import '../resume/resume_studio_screen.dart';
import 'portfolio_dashboard_screen.dart';
import '../graph/career_evidence_graph_screen.dart';
import '../gap/evidence_gap_closure_screen.dart';
import '../impact/change_impact_center_screen.dart';

// Category 3: Intelligence & Simulations
import '../scenario/future_scenario_lab_screen.dart';
import '../opportunity/opportunity_matching_screen.dart';
import '../decision/career_decision_intelligence_screen.dart';
import '../intelligence/career_progress_intelligence_screen.dart';

// Category 4: System Health & Trust
import '../security/privacy_trust_center_screen.dart';
import '../observability/system_health_center_screen.dart';
import '../resilience/sync_center_screen.dart';
import '../recovery/intelligence_recovery_center_screen.dart';
import '../audit/intelligence_audit_center_screen.dart';

class MyCareerOsScreen extends StatelessWidget {
  const MyCareerOsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = context.watch<UserProvider>().userProfile;
    final careerOsProvider = context.watch<CareerOSProvider>();

    final primaryCareer = careerOsProvider.primaryCareer;
    final readinessScore = careerOsProvider.careerReadinessScore;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Career OS Master Matrix',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'System Health',
            icon: const Icon(Icons.monitor_heart_rounded),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SystemHealthCenterScreen()),
            ),
          ),
          IconButton(
            tooltip: 'Sync Center',
            icon: const Icon(Icons.sync_rounded),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SyncCenterScreen()),
            ),
          ),
          IconButton(
            tooltip: 'Refresh Intelligence',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              careerOsProvider.recalculateAll();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Career Intelligence refreshed successfully'),
                  duration: Duration(seconds: 1),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. HERO ORCHESTRATION CARD
              _buildHeroCard(context, isDark, user, primaryCareer, readinessScore),
              const SizedBox(height: AppSpacing.lg),

              // 2. PILLAR 1: CORE ORCHESTRATION
              _buildSectionHeader(
                context,
                title: 'Core Orchestration',
                subtitle: 'Command, tactical execution, and strategic milestones',
                icon: Icons.rocket_launch_rounded,
                iconColor: AppColors.primaryBlue,
                countBadge: '4 Modules',
              ),
              const SizedBox(height: AppSpacing.sm),
              _buildOrchestrationPillar(context, isDark),
              const SizedBox(height: AppSpacing.lg),

              // 3. PILLAR 2: EVIDENCE & VERIFICATION
              _buildSectionHeader(
                context,
                title: 'Evidence & Verification Engine',
                subtitle: 'Cryptographic proof, portfolio artifacts, and gap analytics',
                icon: Icons.verified_user_rounded,
                iconColor: Colors.teal,
                countBadge: '6 Modules',
              ),
              const SizedBox(height: AppSpacing.sm),
              _buildEvidencePillar(context, isDark),
              const SizedBox(height: AppSpacing.lg),

              // 4. PILLAR 3: INTELLIGENCE & SIMULATIONS
              _buildSectionHeader(
                context,
                title: 'Intelligence & Simulations',
                subtitle: 'What-if simulations, decision trade-offs, and market matching',
                icon: Icons.psychology_rounded,
                iconColor: Colors.purple,
                countBadge: '4 Modules',
              ),
              const SizedBox(height: AppSpacing.sm),
              _buildIntelligencePillar(context, isDark),
              const SizedBox(height: AppSpacing.lg),

              // 5. PILLAR 4: SYSTEM HEALTH & TRUST
              _buildSectionHeader(
                context,
                title: 'Trust, Observability & Resilience',
                subtitle: 'Zero-leak telemetry, self-healing, integrity, and offline sync',
                icon: Icons.shield_rounded,
                iconColor: Colors.amber[800] ?? Colors.amber,
                countBadge: '5 Modules',
              ),
              const SizedBox(height: AppSpacing.sm),
              _buildTrustPillar(context, isDark),
              const SizedBox(height: AppSpacing.xl),

              // FOOTER BRANDING
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                  child: Text(
                    'ENGIGUIDE CAREER OS • ARCHITECTURE DESIGNED BY KM PRABHU',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                      color: isDark ? Colors.grey[600] : Colors.grey[500],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- HERO CARD ---
  Widget _buildHeroCard(
    BuildContext context,
    bool isDark,
    dynamic user,
    dynamic primaryCareer,
    double readinessScore,
  ) {
    final readinessPercent = (readinessScore * 100).toInt();

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF0F172A), const Color(0xFF1E293B)]
              : [const Color(0xFF1E3A8A), const Color(0xFF2563EB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppRadius.card),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.hub_rounded, size: 13, color: Colors.white),
                    SizedBox(width: 5),
                    Text(
                      'CAREER OS ACTIVE',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 0.6),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.accentTeal.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(color: AppColors.accentTeal.withValues(alpha: 0.5)),
                ),
                child: Text(
                  user.branch.isNotEmpty ? user.branch : 'ENGINEERING',
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          Text(
            primaryCareer != null ? primaryCareer.name : 'Computer Science & Software Track',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 4),

          Text(
            'Central intelligence layer aggregating verifiable evidence, execution pipelines, probabilistic scenarios, and safe self-healing recovery.',
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withValues(alpha: 0.85),
              height: 1.35,
            ),
          ),
          const SizedBox(height: 16),

          // Readiness bar + stats
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Target Readiness Index',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white),
                          ),
                          Text(
                            '$readinessPercent%',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.accentTeal),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: readinessScore.clamp(0.0, 1.0),
                          minHeight: 6,
                          backgroundColor: Colors.white.withValues(alpha: 0.2),
                          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accentTeal),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF1E3A8A),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CareerIntelligenceCommandCenterScreen()),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.dashboard_customize_rounded, size: 14),
                      SizedBox(width: 4),
                      Text('Radar'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- SECTION HEADER ---
  Widget _buildSectionHeader(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required String countBadge,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Icon(icon, size: 18, color: iconColor),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: iconColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      countBadge,
                      style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: iconColor),
                    ),
                  ),
                ],
              ),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 11,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // --- PILLAR 1: CORE ORCHESTRATION ---
  Widget _buildOrchestrationPillar(BuildContext context, bool isDark) {
    return Column(
      children: [
        _buildPillarTile(
          context,
          isDark: isDark,
          title: 'Career Intelligence Command Center',
          subtitle: 'Multi-system telemetry radar, readiness scores & unified metrics',
          icon: Icons.dashboard_rounded,
          accentColor: AppColors.primaryBlue,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CareerIntelligenceCommandCenterScreen()),
          ),
        ),
        const SizedBox(height: 8),
        _buildPillarTile(
          context,
          isDark: isDark,
          title: 'Career Action Center',
          subtitle: 'Ranked next-best actions, urgency prioritization & execution queue',
          icon: Icons.checklist_rounded,
          accentColor: Colors.blue,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CareerActionCenterScreen()),
          ),
        ),
        const SizedBox(height: 8),
        _buildPillarTile(
          context,
          isDark: isDark,
          title: 'Career Execution Board',
          subtitle: 'Kanban milestone manager, active tasks & sprint planning',
          icon: Icons.view_kanban_rounded,
          accentColor: Colors.indigo,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CareerExecutionBoardScreen()),
          ),
        ),
        const SizedBox(height: 8),
        _buildPillarTile(
          context,
          isDark: isDark,
          title: 'Career Strategy Engine',
          subtitle: 'Long-term pathway mapping, semester milestones & pivot plans',
          icon: Icons.psychology_rounded,
          accentColor: Colors.deepPurple,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CareerStrategyScreen()),
          ),
        ),
      ],
    );
  }

  // --- PILLAR 2: EVIDENCE & VERIFICATION ---
  Widget _buildEvidencePillar(BuildContext context, bool isDark) {
    return Column(
      children: [
        _buildPillarTile(
          context,
          isDark: isDark,
          title: 'Career Passport & Evidence Vault',
          subtitle: 'Cryptographic ledger of verified skills, certifications & coursework',
          icon: Icons.badge_rounded,
          accentColor: Colors.teal,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CareerPassportScreen()),
          ),
        ),
        const SizedBox(height: 8),
        _buildPillarTile(
          context,
          isDark: isDark,
          title: 'Resume Studio & Truth Engine',
          subtitle: 'Zero-hallucination resume builder backed by verifiable evidence',
          icon: Icons.description_rounded,
          accentColor: Colors.blueGrey,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ResumeStudioScreen()),
          ),
        ),
        const SizedBox(height: 8),
        _buildPillarTile(
          context,
          isDark: isDark,
          title: 'Verified Portfolio Engine',
          subtitle: 'Showcase engineered projects with repository & live proof badges',
          icon: Icons.work_rounded,
          accentColor: Colors.cyan,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PortfolioDashboardScreen()),
          ),
        ),
        const SizedBox(height: 8),
        _buildPillarTile(
          context,
          isDark: isDark,
          title: 'Career Evidence Graph',
          subtitle: 'Directed graph topology linking skills, projects & industry criteria',
          icon: Icons.account_tree_rounded,
          accentColor: Colors.green,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CareerEvidenceGraphScreen()),
          ),
        ),
        const SizedBox(height: 8),
        _buildPillarTile(
          context,
          isDark: isDark,
          title: 'Evidence Gap Closure',
          subtitle: 'Diagnostic engine identifying missing proof & targeted actions',
          icon: Icons.build_circle_rounded,
          accentColor: Colors.deepOrange,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const EvidenceGapClosureScreen()),
          ),
        ),
        const SizedBox(height: 8),
        _buildPillarTile(
          context,
          isDark: isDark,
          title: 'Change Impact Center',
          subtitle: 'Simulate how new achievements shift your market readiness graph',
          icon: Icons.alt_route_rounded,
          accentColor: Colors.amber[800] ?? Colors.amber,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ChangeImpactCenterScreen()),
          ),
        ),
      ],
    );
  }

  // --- PILLAR 3: INTELLIGENCE & SIMULATIONS ---
  Widget _buildIntelligencePillar(BuildContext context, bool isDark) {
    return Column(
      children: [
        _buildPillarTile(
          context,
          isDark: isDark,
          title: 'Future Scenario Lab (What-If)',
          subtitle: 'Probabilistic scenario simulation for role pivots & GPA shifts',
          icon: Icons.science_rounded,
          accentColor: Colors.purple,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const FutureScenarioLabScreen()),
          ),
        ),
        const SizedBox(height: 8),
        _buildPillarTile(
          context,
          isDark: isDark,
          title: 'Opportunity Matching Engine',
          subtitle: 'AI-driven alignment to actual placement & internship qualifications',
          icon: Icons.saved_search_rounded,
          accentColor: Colors.indigo,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const OpportunityMatchingScreen()),
          ),
        ),
        const SizedBox(height: 8),
        _buildPillarTile(
          context,
          isDark: isDark,
          title: 'Career Decision Intelligence',
          subtitle: 'Multi-criteria tradeoff evaluation & algorithmic decision advice',
          icon: Icons.mediation_rounded,
          accentColor: Colors.blueAccent,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CareerDecisionIntelligenceScreen()),
          ),
        ),
        const SizedBox(height: 8),
        _buildPillarTile(
          context,
          isDark: isDark,
          title: 'Progress Intelligence & Analytics',
          subtitle: 'Growth velocity metrics, momentum indicators & learning burnup',
          icon: Icons.trending_up_rounded,
          accentColor: Colors.teal,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CareerProgressIntelligenceScreen()),
          ),
        ),
      ],
    );
  }

  // --- PILLAR 4: SYSTEM HEALTH & TRUST ---
  Widget _buildTrustPillar(BuildContext context, bool isDark) {
    return Column(
      children: [
        _buildPillarTile(
          context,
          isDark: isDark,
          title: 'Privacy, Security & Trust Center',
          subtitle: 'Student data isolation, safe auth boundaries & zero-leak telemetry',
          icon: Icons.security_rounded,
          accentColor: AppColors.primaryBlue,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PrivacyTrustCenterScreen()),
          ),
        ),
        const SizedBox(height: 8),
        _buildPillarTile(
          context,
          isDark: isDark,
          title: 'System Health & Observability',
          subtitle: 'Real-time telemetry, latency tracking & subsystem monitors',
          icon: Icons.monitor_heart_rounded,
          accentColor: Colors.purple,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SystemHealthCenterScreen()),
          ),
        ),
        const SizedBox(height: 8),
        _buildPillarTile(
          context,
          isDark: isDark,
          title: 'Offline Resilience & Sync Center',
          subtitle: 'Offline operation queue, background sync & conflict resolver',
          icon: Icons.sync_rounded,
          accentColor: Colors.teal,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SyncCenterScreen()),
          ),
        ),
        const SizedBox(height: 8),
        _buildPillarTile(
          context,
          isDark: isDark,
          title: 'Self-Healing Recovery Center',
          subtitle: 'Safe automated derived-state repairs without altering raw records',
          icon: Icons.build_circle_rounded,
          accentColor: Colors.indigo,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const IntelligenceRecoveryCenterScreen()),
          ),
        ),
        const SizedBox(height: 8),
        _buildPillarTile(
          context,
          isDark: isDark,
          title: 'Data Integrity Audit Center',
          subtitle: 'Deep cryptographic ledger audits & graph consistency checks',
          icon: Icons.shield_outlined,
          accentColor: Colors.deepOrange,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const IntelligenceAuditCenterScreen()),
          ),
        ),
      ],
    );
  }

  // --- REUSABLE PILLAR TILE ---
  Widget _buildPillarTile(
    BuildContext context, {
    required bool isDark,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color accentColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 12),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(
              color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(icon, color: accentColor, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: isDark ? Colors.grey[600] : Colors.grey[400],
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
