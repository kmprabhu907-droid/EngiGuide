import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/personalized_roadmap_model.dart';
import '../../providers/career_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/career_service.dart';
import '../../services/resource_service.dart';
import '../../services/roadmap_service.dart';
import '../../services/skill_service.dart';
import '../../services/url_launcher_service.dart';
import '../../widgets/section_header.dart';
import '../skills/skill_detail_screen.dart';
import 'roadmap_wizard_screen.dart';

class PersonalizedRoadmapScreen extends StatefulWidget {
  const PersonalizedRoadmapScreen({super.key});

  @override
  State<PersonalizedRoadmapScreen> createState() => _PersonalizedRoadmapScreenState();
}

class _PersonalizedRoadmapScreenState extends State<PersonalizedRoadmapScreen> {
  final Set<String> _expandedPhaseIds = {'phase_foundation', 'phase_core', 'phase_specialization'};

  void _togglePhaseExpanded(String phaseId) {
    setState(() {
      if (_expandedPhaseIds.contains(phaseId)) {
        _expandedPhaseIds.remove(phaseId);
      } else {
        _expandedPhaseIds.add(phaseId);
      }
    });
  }

  void _showRegenerateDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(EGRadius.card)),
        title: const Row(
          children: [
            Icon(Icons.autorenew_rounded, color: AppColors.primaryBlue),
            SizedBox(width: 8),
            Text('Update Roadmap?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
        content: const Text(
          'Regenerating will recalculate your learning pathway with updated goals or skills. Your previous checklist progress will be refreshed. Are you sure you want to proceed?',
          style: TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => const RoadmapWizardScreen(),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(EGRadius.button)),
            ),
            child: const Text('Continue to Wizard'),
          ),
        ],
      ),
    );
  }

  void _showResourcesSheet(BuildContext context, String skillName, String skillId) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final resources = ResourceService.getResourcesForSkill(skillId);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.55,
        minChildSize: 0.35,
        maxChildSize: 0.85,
        expand: false,
        builder: (_, scrollController) => Padding(
          padding: const EdgeInsets.all(EGSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey[400],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Row(
                children: [
                  const Icon(Icons.verified_rounded, color: AppColors.successGreen, size: 22),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Verified Resources • $skillName',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Hand-curated documentation, tutorials, and interactive sandboxes.',
                style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
              ),
              const Divider(height: 24),
              Expanded(
                child: resources.isEmpty
                    ? Center(
                        child: Text(
                          'No verified resource configured yet.',
                          style: TextStyle(color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                        ),
                      )
                    : ListView.separated(
                        controller: scrollController,
                        itemCount: resources.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, idx) {
                          final res = resources[idx];
                          return ListTile(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(
                                color: isDark ? AppColors.darkSurfaceBorder : AppColors.lightSurfaceBorder,
                              ),
                            ),
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.primaryBlue.withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.open_in_new_rounded, size: 18, color: AppColors.primaryBlue),
                            ),
                            title: Text(res.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            subtitle: Text('${res.provider} • ${res.difficulty}', style: const TextStyle(fontSize: 11)),
                            trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                            onTap: () {
                              UrlLauncherService.launchURL(res.url);
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openSkillDetail(BuildContext context, String skillId) {
    final skill = SkillService.getSkillById(skillId) ??
        SkillService.getAllSkills().firstWhere(
          (s) => s.id.toLowerCase().contains(skillId.toLowerCase()) ||
              skillId.toLowerCase().contains(s.id.toLowerCase()),
          orElse: () => SkillService.getAllSkills().first,
        );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SkillDetailScreen(skill: skill),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final careerProv = Provider.of<CareerProvider>(context);
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final roadmap = careerProv.activePersonalizedRoadmap;

    if (roadmap == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('My Personalized Roadmap'),
          elevation: 0,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(EGSpacing.xl),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.alt_route_rounded, size: 48, color: AppColors.primaryBlue),
                ),
                const SizedBox(height: EGSpacing.lg),
                const Text(
                  'No Active Personalized Roadmap',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Generate a custom 6-level learning curriculum tailored to your engineering branch, target career, and available study hours.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                ),
                const SizedBox(height: EGSpacing.xl),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const RoadmapWizardScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.auto_awesome_rounded),
                  label: const Text('Build My Roadmap Wizard'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(EGRadius.button)),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final career = CareerService.getCareerById(roadmap.careerId);
    final nextAction = RoadmapService.getNextBestAction(roadmap);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Personalized Roadmap',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Update Roadmap',
            icon: const Icon(Icons.autorenew_rounded),
            onPressed: () => _showRegenerateDialog(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. HERO DASHBOARD BANNER
            _buildHeroDashboard(roadmap, career?.name ?? roadmap.careerId.replaceAll('_', ' ').toUpperCase(), isDark),

            Padding(
              padding: const EdgeInsets.all(EGSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 2. NEXT BEST ACTION
                  if (nextAction != null) ...[
                    _buildNextBestActionCard(nextAction, isDark),
                    const SizedBox(height: EGSpacing.xl),
                  ],

                  // 3. 6-LEVEL TIMELINE PHASES
                  const SectionHeader(
                    title: 'Personalized Learning Pathway',
                    subtitle: 'Foundation → Core → Specialization → Projects → Portfolio → Interview',
                  ),
                  const SizedBox(height: EGSpacing.md),

                  ...roadmap.phases.map((phase) => _buildPhaseAccordion(phase, isDark, careerProv, auth.currentUser?.uid)),

                  const SizedBox(height: EGSpacing.xl),

                  // 4. ACTION CONTROLS
                  Center(
                    child: OutlinedButton.icon(
                      onPressed: () => _showRegenerateDialog(context),
                      icon: const Icon(Icons.tune_rounded, size: 18),
                      label: const Text('Update Preferences or Goals'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(EGRadius.button)),
                      ),
                    ),
                  ),
                  const SizedBox(height: EGSpacing.xxl),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroDashboard(PersonalizedRoadmapModel roadmap, String careerTitle, bool isDark) {
    final progressPercent = (roadmap.overallProgress * 100).toInt();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(EGSpacing.xl),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
              : [const Color(0xFF2563EB), const Color(0xFF1D4ED8)],
        ),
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
                  borderRadius: BorderRadius.circular(EGRadius.pill),
                ),
                child: Text(
                  '${roadmap.branchId} • ${roadmap.currentLevel}',
                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(EGRadius.pill),
                ),
                child: Text(
                  roadmap.goalType,
                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: EGSpacing.md),
          Text(
            careerTitle,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Domain: ${roadmap.domainId.replaceAll('_', ' ').toUpperCase()} • Study: ${roadmap.studyTime}',
            style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.85)),
          ),
          const SizedBox(height: EGSpacing.lg),

          // Progress Bar & Stats
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$progressPercent% Complete',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
              ),
              Text(
                '${roadmap.completedTasksCount} / ${roadmap.totalTasksCount} tasks',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(EGRadius.pill),
            child: LinearProgressIndicator(
              value: roadmap.overallProgress,
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha: 0.25),
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accentCyan),
            ),
          ),
          const SizedBox(height: EGSpacing.md),

          // Estimated Learning Time
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(EGRadius.sm),
            ),
            child: Row(
              children: [
                const Icon(Icons.schedule_rounded, size: 16, color: Colors.white70),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Estimated learning time: ~${roadmap.estimatedTotalHours} hrs (${roadmap.estimatedTotalDays} study days at ${roadmap.studyTime})',
                    style: const TextStyle(fontSize: 11, color: Colors.white70),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNextBestActionCard(Map<String, dynamic> nextAction, bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(EGSpacing.lg),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(EGRadius.card),
        border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.4), width: 1.5),
        boxShadow: EGShadows.subtle(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.play_arrow_rounded, color: AppColors.primaryBlue, size: 18),
              ),
              const SizedBox(width: 8),
              const Text(
                'YOUR NEXT STEP',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryBlue,
                  letterSpacing: 1.1,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.accentAmber.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(EGRadius.pill),
                ),
                child: const Text(
                  'Recommended Now',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.accentAmber),
                ),
              ),
            ],
          ),
          const SizedBox(height: EGSpacing.md),
          Text(
            nextAction['topicTitle'] ?? '',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            nextAction['reason'] ?? '',
            style: TextStyle(
              fontSize: 12,
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
          ),
          const SizedBox(height: EGSpacing.md),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                final skillId = nextAction['skillId'] as String?;
                if (skillId != null) {
                  _openSkillDetail(context, skillId);
                }
              },
              icon: const Icon(Icons.arrow_forward_rounded, size: 16),
              label: const Text('Continue Learning'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(EGRadius.button)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhaseAccordion(
    RoadmapPhaseModel phase,
    bool isDark,
    CareerProvider careerProv,
    String? uid,
  ) {
    final isExpanded = _expandedPhaseIds.contains(phase.id);
    final progressPercent = (phase.progressPercentage * 100).toInt();
    final isDone = phase.isCompleted;

    return Container(
      margin: const EdgeInsets.only(bottom: EGSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(EGRadius.card),
        border: Border.all(
          color: isDone
              ? AppColors.successGreen.withValues(alpha: 0.5)
              : (isDark ? AppColors.darkSurfaceBorder : AppColors.lightSurfaceBorder),
        ),
        boxShadow: EGShadows.subtle(context),
      ),
      child: Column(
        children: [
          // Phase Header Tile
          InkWell(
            onTap: () => _togglePhaseExpanded(phase.id),
            borderRadius: BorderRadius.circular(EGRadius.card),
            child: Padding(
              padding: const EdgeInsets.all(EGSpacing.lg),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: isDone
                          ? AppColors.successGreen.withValues(alpha: 0.15)
                          : AppColors.primaryBlue.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: isDone
                          ? const Icon(Icons.check_circle_rounded, color: AppColors.successGreen, size: 20)
                          : Text(
                              '${phase.levelNumber}',
                              style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
                            ),
                    ),
                  ),
                  const SizedBox(width: EGSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          phase.title,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${phase.estimatedDuration} • $progressPercent% done',
                          style: TextStyle(
                            fontSize: 11,
                            color: isDone ? AppColors.successGreen : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                            fontWeight: isDone ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                    color: Colors.grey,
                  ),
                ],
              ),
            ),
          ),

          // Expandable Content
          if (isExpanded) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(EGSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    phase.description,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    ),
                  ),
                  const SizedBox(height: EGSpacing.md),

                  // Phase Skills
                  if (phase.skills.isNotEmpty) ...[
                    ...phase.skills.map((skill) => _buildSkillCard(phase.id, skill, isDark, careerProv, uid)),
                  ],

                  // Phase Milestones / Projects
                  if (phase.milestones.isNotEmpty) ...[
                    const SizedBox(height: EGSpacing.sm),
                    Text(
                      'Phase Milestones & Deliverables',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...phase.milestones.map((m) => _buildMilestoneTile(phase.id, m, isDark, careerProv, uid)),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSkillCard(
    String phaseId,
    RoadmapSkillItemModel skill,
    bool isDark,
    CareerProvider careerProv,
    String? uid,
  ) {
    Color priorityColor = AppColors.primaryBlue;
    if (skill.priority == RoadmapPriority.high) priorityColor = Colors.redAccent;
    if (skill.priority == RoadmapPriority.optional) priorityColor = Colors.grey;

    return Container(
      margin: const EdgeInsets.only(bottom: EGSpacing.md),
      padding: const EdgeInsets.all(EGSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceVariant : Colors.grey[50],
        borderRadius: BorderRadius.circular(EGRadius.sm),
        border: Border.all(
          color: skill.isCompleted
              ? AppColors.successGreen.withValues(alpha: 0.4)
              : (isDark ? AppColors.darkSurfaceBorder : AppColors.lightSurfaceBorder),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  skill.skillName,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    decoration: skill.isCompleted ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: priorityColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  skill.priority.name.toUpperCase(),
                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: priorityColor),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '~${skill.estimatedHours}h',
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ],
          ),

          if (skill.prerequisites.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'Prerequisite: ${skill.prerequisites.take(2).join(', ')}',
              style: const TextStyle(fontSize: 10, color: AppColors.accentAmber, fontStyle: FontStyle.italic),
            ),
          ],

          const SizedBox(height: 8),

          // Subtopics Checklist
          ...skill.topics.map((topic) {
            return InkWell(
              onTap: () {
                careerProv.toggleRoadmapTopic(phaseId, skill.skillId, topic.id, uid: uid);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Icon(
                      topic.isCompleted ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded,
                      size: 18,
                      color: topic.isCompleted ? AppColors.successGreen : Colors.grey,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        topic.title,
                        style: TextStyle(
                          fontSize: 12,
                          color: topic.isCompleted
                              ? (isDark ? Colors.grey[500] : Colors.grey[600])
                              : (isDark ? Colors.white : Colors.black87),
                          decoration: topic.isCompleted ? TextDecoration.lineThrough : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),

          const SizedBox(height: 8),

          // Action Buttons: Open Skill & Verified Resources
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: () => _showResourcesSheet(context, skill.skillName, skill.skillId),
                icon: const Icon(Icons.menu_book_rounded, size: 14),
                label: const Text('Resources', style: TextStyle(fontSize: 11)),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () => _openSkillDetail(context, skill.skillId),
                icon: const Icon(Icons.open_in_new_rounded, size: 14),
                label: const Text('Open Skill', style: TextStyle(fontSize: 11)),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMilestoneTile(
    String phaseId,
    RoadmapMilestoneItemModel milestone,
    bool isDark,
    CareerProvider careerProv,
    String? uid,
  ) {
    return InkWell(
      onTap: () {
        careerProv.toggleRoadmapMilestone(phaseId, milestone.id, uid: uid);
      },
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              milestone.isCompleted ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
              size: 20,
              color: milestone.isCompleted ? AppColors.successGreen : Colors.grey,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    milestone.title,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      decoration: milestone.isCompleted ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  Text(
                    milestone.description,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
