import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/career_model.dart';
import '../../models/command_center_model.dart';
import '../../providers/career_os_provider.dart';
import '../../providers/career_provider.dart';
import '../../providers/project_provider.dart';
import '../../providers/resume_provider.dart';
import '../../services/career_command_center_service.dart';
import '../../services/career_service.dart';
import '../../widgets/editorial_panel.dart';
import '../../widgets/hub_destination_tile.dart';
import '../action/career_action_center_screen.dart';
import '../career/career_comparison_screen.dart';
import '../career/career_discovery_screen.dart';
import '../career/career_explorer_screen.dart';
import '../career/career_roadmaps_screen.dart';
import '../career/domains_explorer_screen.dart';
import '../career/my_career_os_screen.dart';
import '../career/personalized_roadmap_screen.dart';
import '../career/placement_prep_screen.dart';
import '../career/portfolio_dashboard_screen.dart';
import '../career/project_hub_screen.dart';
import '../command_center/career_intelligence_command_center_screen.dart';
import '../decision/career_decision_intelligence_screen.dart';
import '../execution/career_execution_board_screen.dart';
import '../gap/evidence_gap_closure_screen.dart';
import '../graph/career_evidence_graph_screen.dart';
import '../intelligence/career_progress_intelligence_screen.dart';
import '../opportunity/opportunity_matching_screen.dart';
import '../passport/career_passport_screen.dart';
import '../resume/resume_builder_screen.dart';
import '../resume/resume_studio_screen.dart';
import '../scenario/future_scenario_lab_screen.dart';
import '../strategy/career_strategy_screen.dart';

class _CareerToolLink {
  final String label;
  final String category;
  final IconData icon;
  final Widget Function() builder;

  const _CareerToolLink({
    required this.label,
    required this.category,
    required this.icon,
    required this.builder,
  });
}

/// Editorial Career Command Dashboard consolidating Target Role Switcher,
/// Career Readiness Ring, Skill Gaps, Roadmaps, Resume Studio, Career OS,
/// Portfolio Proof-of-Work, and Categorized Career Intelligence Tools.
class CareerHubScreen extends StatefulWidget {
  const CareerHubScreen({super.key});

  @override
  State<CareerHubScreen> createState() => _CareerHubScreenState();
}

class _CareerHubScreenState extends State<CareerHubScreen> {
  String _selectedIntelCategory = 'All';

  static final List<_CareerToolLink> _intelligenceLinks = [
    _CareerToolLink(
      label: 'Personalized Roadmap',
      category: 'Roadmaps & Roles',
      icon: Icons.alt_route_rounded,
      builder: () => const PersonalizedRoadmapScreen(),
    ),
    _CareerToolLink(
      label: 'Career Explorer',
      category: 'Roadmaps & Roles',
      icon: Icons.explore_rounded,
      builder: () => const CareerExplorerScreen(),
    ),
    _CareerToolLink(
      label: 'Tech Domains',
      category: 'Roadmaps & Roles',
      icon: Icons.layers_rounded,
      builder: () => const DomainsExplorerScreen(),
    ),
    _CareerToolLink(
      label: 'Career Discovery',
      category: 'Roadmaps & Roles',
      icon: Icons.auto_awesome_outlined,
      builder: () => const CareerDiscoveryScreen(),
    ),
    _CareerToolLink(
      label: 'Compare Careers',
      category: 'Roadmaps & Roles',
      icon: Icons.compare_arrows_rounded,
      builder: () => const CareerComparisonScreen(),
    ),
    _CareerToolLink(
      label: 'Portfolio Dashboard',
      category: 'Execution & Portfolio',
      icon: Icons.work_outline_rounded,
      builder: () => const PortfolioDashboardScreen(),
    ),
    _CareerToolLink(
      label: 'Execution Board',
      category: 'Execution & Portfolio',
      icon: Icons.view_kanban_outlined,
      builder: () => const CareerExecutionBoardScreen(),
    ),
    _CareerToolLink(
      label: 'Opportunity Matching',
      category: 'Execution & Portfolio',
      icon: Icons.handshake_outlined,
      builder: () => const OpportunityMatchingScreen(),
    ),
    _CareerToolLink(
      label: 'Progress Intelligence',
      category: 'AI Intelligence & Audit',
      icon: Icons.insights_rounded,
      builder: () => const CareerProgressIntelligenceScreen(),
    ),
    _CareerToolLink(
      label: 'Decision Intelligence',
      category: 'AI Intelligence & Audit',
      icon: Icons.psychology_outlined,
      builder: () => const CareerDecisionIntelligenceScreen(),
    ),
    _CareerToolLink(
      label: 'Career Strategy',
      category: 'AI Intelligence & Audit',
      icon: Icons.trending_up_rounded,
      builder: () => const CareerStrategyScreen(),
    ),
    _CareerToolLink(
      label: 'Evidence Graph',
      category: 'AI Intelligence & Audit',
      icon: Icons.hub_outlined,
      builder: () => const CareerEvidenceGraphScreen(),
    ),
    _CareerToolLink(
      label: 'Scenario Lab',
      category: 'AI Intelligence & Audit',
      icon: Icons.science_outlined,
      builder: () => const FutureScenarioLabScreen(),
    ),
  ];

  void _openRoleSwitcherSheet(
    BuildContext context,
    CareerOSProvider careerOsProvider,
    CareerProvider careerProvider,
  ) {
    final palette = EngiPalette.of(context);
    final allCareers = CareerService.getAllCareers();
    final completedLower =
        careerOsProvider.completedSkills.map((s) => s.toLowerCase()).toSet();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.72,
          minChildSize: 0.45,
          maxChildSize: 0.92,
          expand: false,
          builder: (_, scrollController) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Switch Target Role',
                          style: EGTypography.serif(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: palette.ink,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: palette.border),
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: allCareers.length,
                    itemBuilder: (_, index) {
                      final CareerModel role = allCareers[index];
                      final isSelected =
                          careerOsProvider.primaryCareerId == role.id;
                      final req = role.requiredSkills;
                      final matched = req
                          .where((s) => completedLower.contains(s.toLowerCase()))
                          .length;
                      final matchPct = req.isEmpty
                          ? 60
                          : ((matched / req.length) * 100).round();

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Material(
                          color: isSelected
                              ? palette.forest
                              : palette.surfaceSubtle,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color: isSelected
                                  ? palette.lime
                                  : palette.border,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          title: Text(
                            role.name,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: isSelected
                                  ? palette.onForest
                                  : palette.ink,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              '${role.category} • ${role.salaryRange} • $matchPct% skill match',
                              style: TextStyle(
                                fontSize: 12,
                                color: isSelected
                                    ? palette.onForestMuted
                                    : palette.inkMuted,
                              ),
                            ),
                          ),
                          trailing: isSelected
                              ? Icon(
                                  Icons.check_circle_rounded,
                                  color: palette.lime,
                                )
                              : const Icon(Icons.chevron_right_rounded),
                            onTap: () {
                              careerOsProvider.setPrimaryCareer(role.id);
                              careerProvider.setActiveCareerGoal(role);
                              Navigator.pop(ctx);
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = EngiPalette.of(context);
    final careerProvider = context.watch<CareerProvider>();
    final careerOsProvider = context.watch<CareerOSProvider>();
    final projectProvider = context.watch<ProjectProvider>();
    final resumeProvider = context.watch<ResumeProvider>();

    final primaryCareer =
        careerOsProvider.primaryCareer ?? careerProvider.activeCareerGoal;
    final cmdData = CareerCommandCenterService.assembleCommandCenter(
      primaryCareer: primaryCareer,
      completedSkillIds: careerOsProvider.completedSkills.toSet(),
      portfolio: projectProvider.portfolio,
    );

    final readinessPct =
        (careerOsProvider.careerReadinessScore * 100).round();

    int roadmapDone = 0;
    int roadmapTotal = 0;
    for (final rm in careerProvider.roadmaps) {
      roadmapTotal += rm.milestones.length;
      roadmapDone += rm.milestones.where((m) => m.isCompleted).length;
    }
    final roadmapFraction =
        roadmapTotal == 0 ? 0.0 : (roadmapDone / roadmapTotal).clamp(0.0, 1.0);

    final filteredIntel = _selectedIntelCategory == 'All'
        ? _intelligenceLinks
        : _intelligenceLinks
            .where((l) => l.category == _selectedIntelCategory)
            .toList();

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWideDesktop = constraints.maxWidth >= 820;
            final isTwoColumnGrid = constraints.maxWidth >= 700;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    isWideDesktop ? 28 : 16,
                    isWideDesktop ? 20 : 12,
                    isWideDesktop ? 28 : 16,
                    28,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      EditorialTabHeader(
                        title: 'Career',
                        pillText: cmdData.careerDomain,
                        subtitle:
                            'Roadmaps, proof-of-work projects, Resume Studio, Career Passport, and intelligence tools',
                        isWideDesktop: isWideDesktop,
                        trailing: Semantics(
                          button: true,
                          label: 'Switch target role',
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(48, 42),
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                            ),
                            onPressed: () => _openRoleSwitcherSheet(
                              context,
                              careerOsProvider,
                              careerProvider,
                            ),
                            icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                            label: const Text('Switch Role'),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Executive Target Career Hero + Readiness Ring Cardlet
                      EditorialHeroShell(
                        padding: EdgeInsets.all(isWideDesktop ? 22 : 16),
                        child: isWideDesktop
                            ? Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    flex: 7,
                                    child: _buildHeroLeft(
                                      context: context,
                                      palette: palette,
                                      primaryCareer: primaryCareer,
                                      cmdData: cmdData,
                                      onSwitchRole: () => _openRoleSwitcherSheet(
                                        context,
                                        careerOsProvider,
                                        careerProvider,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 20),
                                  Expanded(
                                    flex: 5,
                                    child: _buildReadinessGlassCardlet(
                                      palette: palette,
                                      readinessPct: readinessPct,
                                      skillsCount:
                                          careerOsProvider.completedSkills.length,
                                      portfolioCount:
                                          projectProvider.portfolio.length,
                                      openGaps: cmdData.openGapsCount,
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _buildHeroLeft(
                                    context: context,
                                    palette: palette,
                                    primaryCareer: primaryCareer,
                                    cmdData: cmdData,
                                    onSwitchRole: () => _openRoleSwitcherSheet(
                                      context,
                                      careerOsProvider,
                                      careerProvider,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  _buildReadinessGlassCardlet(
                                    palette: palette,
                                    readinessPct: readinessPct,
                                    skillsCount:
                                        careerOsProvider.completedSkills.length,
                                    portfolioCount:
                                        projectProvider.portfolio.length,
                                    openGaps: cmdData.openGapsCount,
                                  ),
                                ],
                              ),
                      ),
                      const SizedBox(height: 18),

                      // Proof-of-Work Metrics Strip
                      _buildProofOfWorkStrip(
                        context: context,
                        palette: palette,
                        skillsCount: careerOsProvider.completedSkills.length,
                        portfolioCount: projectProvider.portfolio.length,
                        roadmapDone: roadmapDone,
                        roadmapTotal: roadmapTotal,
                        templateName: resumeProvider.selectedTemplate,
                      ),
                      const SizedBox(height: 18),

                      // Core Career Pillars
                      Text(
                        'Core Career Pillars',
                        style: EGTypography.serif(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: palette.ink,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _buildPillarsGrid(
                        context: context,
                        palette: palette,
                        isTwoColumnGrid: isTwoColumnGrid,
                        roadmapDone: roadmapDone,
                        roadmapTotal: roadmapTotal,
                        roadmapFraction: roadmapFraction,
                        portfolioCount: projectProvider.portfolio.length,
                        openGaps: cmdData.openGapsCount,
                        readinessPct: readinessPct,
                        templateName: resumeProvider.selectedTemplate,
                      ),
                      const SizedBox(height: 20),

                      // Categorized Intelligence & Discovery Matrix
                      _buildIntelligenceMatrix(
                        context: context,
                        palette: palette,
                        filteredIntel: filteredIntel,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeroLeft({
    required BuildContext context,
    required EngiPalette palette,
    required CareerModel? primaryCareer,
    required CareerCommandCenterData cmdData,
    required VoidCallback onSwitchRole,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            EditorialHeroBadge(
              dotColor: palette.lime,
              textColor: palette.lime,
              bgColor: const Color(0xFF08241E).withValues(alpha: 0.72),
              borderColor: palette.lime.withValues(alpha: 0.35),
              label: 'TARGET CAREER & GAPS',
            ),
            EditorialHeroBadge(
              dotColor: palette.amberOnForest,
              textColor: palette.onForest,
              bgColor: const Color(0xFF08241E).withValues(alpha: 0.52),
              borderColor: palette.forestBorder,
              showDot: false,
              label: '${cmdData.openGapsCount} Open Gaps',
            ),
            if (primaryCareer != null && primaryCareer.salaryRange.isNotEmpty)
              EditorialHeroBadge(
                dotColor: palette.lime,
                textColor: palette.lime,
                bgColor: const Color(0xFF08241E).withValues(alpha: 0.52),
                borderColor: palette.forestBorder,
                showDot: false,
                label: primaryCareer.salaryRange,
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          primaryCareer?.name ?? 'Select Your Career Goal',
          style: EGTypography.serif(
            fontSize: 25,
            fontWeight: FontWeight.w700,
            height: 1.15,
            color: palette.onForest,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          primaryCareer != null
              ? '${cmdData.careerDomain} • Next: ${cmdData.nextBestAction}'
              : 'Pick an engineering specialization to track skill gaps, projects, and roadmaps.',
          style: TextStyle(fontSize: 13, color: palette.onForestMuted),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: palette.lime,
                foregroundColor: palette.onLime,
                minimumSize: const Size(48, 46),
              ),
              icon: const Icon(Icons.dashboard_rounded, size: 18),
              label: const Text('Command Center'),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const CareerIntelligenceCommandCenterScreen(),
                ),
              ),
            ),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: palette.onForest,
                side: BorderSide(color: palette.forestBorder),
                backgroundColor: const Color(0xFF08241E).withValues(alpha: 0.4),
                minimumSize: const Size(48, 46),
              ),
              icon: const Icon(Icons.track_changes_rounded, size: 18),
              label: const Text('Review Skill Gaps'),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const EvidenceGapClosureScreen(),
                ),
              ),
            ),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: palette.lime,
                side: BorderSide(color: palette.lime.withValues(alpha: 0.35)),
                backgroundColor: const Color(0xFF08241E).withValues(alpha: 0.4),
                minimumSize: const Size(48, 46),
              ),
              icon: const Icon(Icons.rule_rounded, size: 18),
              label: const Text('ATS Resume Studio'),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ResumeStudioScreen()),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildReadinessGlassCardlet({
    required EngiPalette palette,
    required int readinessPct,
    required int skillsCount,
    required int portfolioCount,
    required int openGaps,
  }) {
    return EditorialGlassCardlet(
      eyebrow: 'CAREER READINESS & PROOF',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              EditorialRingGauge(
                size: 58,
                fraction: (readinessPct / 100.0).clamp(0.0, 1.0),
                activeColor: palette.lime,
                trackColor: palette.onForest.withValues(alpha: 0.16),
                strokeWidth: 5.5,
                center: Text(
                  '$readinessPct%',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: palette.onForest,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$skillsCount verified skills logged',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: palette.onForest,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$portfolioCount portfolio builds • $openGaps open evidence gaps',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: palette.onForestMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProofOfWorkStrip({
    required BuildContext context,
    required EngiPalette palette,
    required int skillsCount,
    required int portfolioCount,
    required int roadmapDone,
    required int roadmapTotal,
    required String templateName,
  }) {
    final stats = [
      ('Skills Verified', '$skillsCount logged', Icons.verified_outlined),
      ('Portfolio Builds', '$portfolioCount shipped', Icons.folder_special_outlined),
      ('Roadmap Steps', '$roadmapDone/$roadmapTotal done', Icons.flag_outlined),
      ('ATS Draft', templateName.toUpperCase(), Icons.description_outlined),
    ];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.border),
        boxShadow: EGShadows.subtle(context),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final pillWidth = constraints.maxWidth >= 680
              ? (constraints.maxWidth - 30) / 4
              : (constraints.maxWidth - 10) / 2;
          return Wrap(
            spacing: 10,
            runSpacing: 10,
            children: stats.map((st) {
              return Container(
                width: pillWidth,
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: palette.surfaceSubtle,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: palette.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(st.$3, size: 15, color: palette.emerald),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            st.$1,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: palette.inkMuted,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      st.$2,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: palette.ink,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }

  Widget _buildPillarsGrid({
    required BuildContext context,
    required EngiPalette palette,
    required bool isTwoColumnGrid,
    required int roadmapDone,
    required int roadmapTotal,
    required double roadmapFraction,
    required int portfolioCount,
    required int openGaps,
    required int readinessPct,
    required String templateName,
  }) {
    final cards = [
      HubDestinationTile(
        icon: Icons.map_rounded,
        title: 'Career Roadmaps',
        badgeLabel: '$roadmapDone/$roadmapTotal steps',
        progress: roadmapFraction,
        subtitle: '6 engineering tracks & personalized milestone paths',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CareerRoadmapsScreen()),
        ),
      ),
      HubDestinationTile(
        icon: Icons.folder_special_rounded,
        title: 'Project Hub & Portfolio',
        badgeLabel: '$portfolioCount builds',
        subtitle: 'Evidence-based engineering projects & GitHub demos',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ProjectHubScreen()),
        ),
      ),
      HubDestinationTile(
        icon: Icons.rule_rounded,
        title: 'Resume Studio',
        badgeLabel: 'Truth-checked',
        subtitle: 'ATS vector resume & project-evidence verification',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ResumeStudioScreen()),
        ),
      ),
      HubDestinationTile(
        icon: Icons.description_outlined,
        title: 'ATS Resume Builder',
        badgeLabel: templateName,
        subtitle: 'Edit & export multi-template PDF resumes cleanly',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ResumeBuilderScreen()),
        ),
      ),
      HubDestinationTile(
        icon: Icons.verified_user_rounded,
        title: 'Career Passport',
        badgeLabel: 'Verified vault',
        subtitle: 'Verifiable skill claims & proof-of-work records',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CareerPassportScreen()),
        ),
      ),
      HubDestinationTile(
        icon: Icons.hub_rounded,
        title: 'Career OS',
        badgeLabel: '$readinessPct% fit',
        progress: (readinessPct / 100.0).clamp(0.0, 1.0),
        subtitle: 'Goal selection, target role & alignment tracker',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const MyCareerOsScreen()),
        ),
      ),
      HubDestinationTile(
        icon: Icons.pending_actions_rounded,
        iconBg: openGaps > 0 ? palette.amberSoft : palette.emeraldSoft,
        iconColor: openGaps > 0 ? palette.amber : palette.onEmeraldSoft,
        title: 'Skill Gaps & Actions',
        badgeLabel: '$openGaps open',
        badgeBg: openGaps > 0 ? palette.amberSoft : palette.emeraldSoft,
        badgeTextColor: openGaps > 0 ? palette.amber : palette.onEmeraldSoft,
        subtitle: 'Close missing competencies with structured proof tasks',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CareerActionCenterScreen()),
        ),
      ),
      HubDestinationTile(
        icon: Icons.work_history_outlined,
        title: 'Placement Prep & Portfolio',
        subtitle: 'Interview prep & public portfolio readiness',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PlacementPrepScreen()),
        ),
      ),
    ];

    if (!isTwoColumnGrid) {
      return Column(
        children: cards
            .map((c) => Padding(padding: const EdgeInsets.only(bottom: 10), child: c))
            .toList(),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: cards.map((c) => SizedBox(width: w, child: c)).toList(),
        );
      },
    );
  }

  Widget _buildIntelligenceMatrix({
    required BuildContext context,
    required EngiPalette palette,
    required List<_CareerToolLink> filteredIntel,
  }) {
    const categories = [
      'All',
      'Roadmaps & Roles',
      'Execution & Portfolio',
      'AI Intelligence & Audit',
    ];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.border),
        boxShadow: EGShadows.subtle(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Career Intelligence & Discovery',
            style: EGTypography.serif(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: palette.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Explore personalized roadmaps, execution boards, evidence graphs, and scenario modeling.',
            style: TextStyle(fontSize: 12.5, color: palette.inkMuted),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: categories.map((cat) {
              final selected = _selectedIntelCategory == cat;
              return ChoiceChip(
                label: Text(cat),
                selected: selected,
                visualDensity: VisualDensity.compact,
                selectedColor: palette.forest,
                labelStyle: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? palette.onForest : palette.ink,
                ),
                onSelected: (_) => setState(() => _selectedIntelCategory = cat),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: filteredIntel.map((item) {
              return OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(48, 44),
                  backgroundColor: palette.surfaceSubtle,
                  side: BorderSide(color: palette.border),
                  foregroundColor: palette.ink,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 10,
                  ),
                ),
                icon: Icon(item.icon, size: 17, color: palette.emerald),
                label: Text(
                  item.label,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => item.builder()),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
