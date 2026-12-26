import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/career_model.dart';
import '../../models/roadmap_model.dart';
import '../../providers/career_provider.dart';
import '../../services/career_service.dart';
import '../../services/skill_service.dart';
import '../../services/branch_service.dart';
import '../skills/skill_detail_screen.dart';
import '../branch/branch_detail_screen.dart';
import 'roadmap_wizard_screen.dart';

class CareerDetailScreen extends StatelessWidget {
  final CareerModel? career;
  final CareerRoadmapModel? roadmap;

  const CareerDetailScreen({
    super.key,
    this.career,
    this.roadmap,
  }) : assert(career != null || roadmap != null, 'Either career or roadmap must be provided');

  CareerModel _resolveCareer() {
    if (career != null) return career!;

    // Resolve from roadmap title
    final title = roadmap!.title.toLowerCase();
    for (final c in CareerService.getAllCareers()) {
      if (title.contains(c.name.toLowerCase()) || c.name.toLowerCase().contains(title)) {
        return c;
      }
    }

    // Fallback career
    return CareerModel(
      id: roadmap!.id,
      name: roadmap!.title,
      category: 'Software & Development',
      description: roadmap!.description,
      requiredSkills: roadmap!.requiredSkills,
      salaryRange: roadmap!.salaryRange,
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeCareer = _resolveCareer();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final careerProvider = context.watch<CareerProvider>();
    final isCurrentGoal = careerProvider.activeCareerGoal?.id == activeCareer.id;

    return Scaffold(
      appBar: AppBar(
        title: Text(activeCareer.name),
        actions: [
          IconButton(
            icon: Icon(
              isCurrentGoal ? Icons.star_rounded : Icons.star_border_rounded,
              color: isCurrentGoal ? AppColors.accentAmber : null,
            ),
            tooltip: isCurrentGoal ? 'Active Career Goal' : 'Set as Career Goal',
            onPressed: () {
              careerProvider.setActiveCareerGoal(activeCareer);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Target career set to ${activeCareer.name}'),
                  backgroundColor: AppColors.primaryBlue,
                ),
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.button)),
            ),
            onPressed: () {
              careerProvider.setActiveCareerGoal(activeCareer);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => RoadmapWizardScreen(initialCareerId: activeCareer.id),
                ),
              );
            },
            icon: const Icon(Icons.alt_route_rounded),
            label: const Text(
              'BUILD MY ROADMAP',
              style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. OVERVIEW HERO
              _buildOverviewCard(activeCareer, isDark, isCurrentGoal),
              const SizedBox(height: AppSpacing.xl),

              // 2. WHAT THEY DO
              _buildSectionHeader('2. What does a ${activeCareer.name} do?', Icons.work_outline_rounded, isDark),
              _buildWhatTheyDo(activeCareer, isDark),
              const SizedBox(height: AppSpacing.xl),

              // 3. SKILL MATRIX & REQUIRED SKILLS
              _buildSectionHeader('3. Career Skill Priority Matrix', Icons.bar_chart_rounded, isDark),
              _buildSkillMatrix(activeCareer, isDark),
              const SizedBox(height: AppSpacing.xl),

              // 4. PROGRAMMING LANGUAGES
              _buildSectionHeader('4. Programming Languages', Icons.code_rounded, isDark),
              _buildChipList(activeCareer.programmingLanguages, AppColors.primaryBlue, isDark),
              const SizedBox(height: AppSpacing.xl),

              // 5. TOOLS & FRAMEWORKS
              _buildSectionHeader('5. Tools & Platforms', Icons.handyman_outlined, isDark),
              _buildChipList(activeCareer.tools, AppColors.accentViolet, isDark),
              const SizedBox(height: AppSpacing.xl),

              // 6. MATHEMATICS & STATISTICS REQUIREMENTS
              _buildSectionHeader('6. Mathematics & Problem Solving', Icons.functions_rounded, isDark),
              _buildInfoBox(activeCareer.mathStatisticsRequirements, Icons.calculate_outlined, isDark),
              const SizedBox(height: AppSpacing.xl),

              // 7. RECOMMENDED COURSES (LINKED TO PHASE 3 SKILLS)
              _buildSectionHeader('7. Recommended Courses & Skills', Icons.school_rounded, isDark),
              _buildRecommendedCourses(context, activeCareer, isDark),
              const SizedBox(height: AppSpacing.xl),

              // 8. RECOMMENDED PROJECTS
              _buildSectionHeader('8. Recommended Portfolio Projects', Icons.folder_special_outlined, isDark),
              _buildBulletList(activeCareer.recommendedProjects, Icons.checklist_rounded, isDark),
              const SizedBox(height: AppSpacing.xl),

              // 9. 3-TIER PATHWAY
              _buildSectionHeader('9. Beginner → Advanced Pathway', Icons.trending_up_rounded, isDark),
              _buildPathwayTiers(activeCareer, isDark),
              const SizedBox(height: AppSpacing.xl),

              // 10. INTERVIEW TOPICS
              _buildSectionHeader('10. Technical Interview Preparation', Icons.quiz_outlined, isDark),
              _buildBulletList(activeCareer.interviewTopics, Icons.verified_user_outlined, isDark),
              const SizedBox(height: AppSpacing.xl),

              // 11. PORTFOLIO REQUIREMENTS
              _buildSectionHeader('11. Portfolio Guidance', Icons.badge_outlined, isDark),
              _buildBulletList(activeCareer.portfolioRequirements, Icons.check_circle_outline_rounded, isDark),
              const SizedBox(height: AppSpacing.xl),

              // 12. RELATED CAREERS
              _buildSectionHeader('12. Related Careers', Icons.compare_arrows_rounded, isDark),
              _buildRelatedCareers(context, activeCareer, isDark),
              const SizedBox(height: AppSpacing.xl),

              // 13. RELEVANT ENGINEERING BRANCHES
              _buildSectionHeader('13. Relevant Engineering Branches', Icons.account_tree_outlined, isDark),
              _buildRelatedBranches(context, activeCareer, isDark),
              const SizedBox(height: AppSpacing.xl),

              // 14. RECOMMENDED ROADMAP PREVIEW
              _buildSectionHeader('14. Recommended Roadmap', Icons.map_outlined, isDark),
              _buildRoadmapPreview(activeCareer, isDark),
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }

  // --- COMPONENT BUILDERS ---

  Widget _buildSectionHeader(String title, IconData icon, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.primaryBlue),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewCard(CareerModel c, bool isDark, bool isCurrentGoal) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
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
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  c.category,
                  style: const TextStyle(
                    color: AppColors.primaryBlue,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              if (isCurrentGoal)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.accentAmber.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star_rounded, size: 14, color: AppColors.accentAmber),
                      SizedBox(width: 4),
                      Text(
                        'Active Goal',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.accentAmber),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            c.name,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            c.description,
            style: TextStyle(
              fontSize: 14,
              height: 1.5,
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
          ),
          if (c.relatedDomains.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: c.relatedDomains.map((d) {
                return Chip(
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                  label: Text(d.replaceAll('_', ' ').toUpperCase(), style: const TextStyle(fontSize: 10)),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildWhatTheyDo(CareerModel c, bool isDark) {
    if (c.whatTheyDo.isEmpty) {
      return Text('Executes core technical responsibilities in ${c.category}.', style: const TextStyle(fontSize: 13));
    }

    return Column(
      children: c.whatTheyDo.map((task) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 4),
                child: Icon(Icons.arrow_right_rounded, size: 20, color: AppColors.primaryBlue),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  task,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSkillMatrix(CareerModel c, bool isDark) {
    final matrix = c.skillPriorityMatrix;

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
              const Icon(Icons.info_outline_rounded, size: 14, color: AppColors.primaryBlue),
              const SizedBox(width: 6),
              Text(
                'ENGIGUIDE recommended learning priority',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.grey[400] : Colors.grey[700],
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (matrix.isEmpty)
            ...c.requiredSkills.map((s) => _buildPriorityRow(s, 4, isDark))
          else
            ...matrix.entries.map((e) => _buildPriorityRow(e.key, e.value, isDark)),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 6),
          const Text(
            'Core Required Skills:',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: c.requiredSkills.map((s) {
              return Chip(
                padding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
                backgroundColor: AppColors.primaryBlue.withValues(alpha: 0.1),
                label: Text(s, style: const TextStyle(fontSize: 11, color: AppColors.primaryBlue, fontWeight: FontWeight.bold)),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildPriorityRow(String skillName, int priority, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              skillName,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            flex: 2,
            child: Row(
              children: List.generate(5, (index) {
                final filled = index < priority;
                return Expanded(
                  child: Container(
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 1.5),
                    decoration: BoxDecoration(
                      color: filled ? AppColors.primaryBlue : (isDark ? Colors.grey[800] : Colors.grey[300]),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$priority/5',
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
          ),
        ],
      ),
    );
  }

  Widget _buildChipList(List<String> items, Color color, bool isDark) {
    if (items.isEmpty) {
      return Text('None specified', style: TextStyle(fontSize: 12, color: Colors.grey[500]));
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: items.map((item) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(color: color.withValues(alpha: 0.3)),
          ),
          child: Text(
            item,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildInfoBox(String text, IconData icon, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: isDark ? AppColors.darkDivider : AppColors.lightDivider),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.accentTeal),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendedCourses(BuildContext context, CareerModel c, bool isDark) {
    final courses = c.recommendedCourses;
    final allSkills = SkillService.getAllSkills();

    return Column(
      children: courses.map((courseName) {
        // Try to match with real skill in Phase 3
        final matchedSkill = allSkills.firstWhere(
          (s) => s.title.toLowerCase().contains(courseName.toLowerCase()) ||
              courseName.toLowerCase().contains(s.title.toLowerCase()),
          orElse: () => allSkills.first,
        );

        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
          child: ListTile(
            leading: const Icon(Icons.school_rounded, color: AppColors.primaryBlue),
            title: Text(courseName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            subtitle: Text('Mapped to ${matchedSkill.title} • ${matchedSkill.category}'),
            trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => SkillDetailScreen(skill: matchedSkill)),
              );
            },
          ),
        );
      }).toList(),
    );
  }

  Widget _buildBulletList(List<String> items, IconData icon, bool isDark) {
    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      children: items.map((item) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 16, color: AppColors.accentTeal),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  item,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPathwayTiers(CareerModel c, bool isDark) {
    return Column(
      children: [
        _buildPathwayStage('STAGE 1: FOUNDATIONS (BEGINNER)', c.beginnerSkills, Colors.teal, isDark),
        const SizedBox(height: 8),
        _buildPathwayStage('STAGE 2: CORE COMPETENCY (INTERMEDIATE)', c.intermediateSkills, Colors.blue, isDark),
        const SizedBox(height: 8),
        _buildPathwayStage('STAGE 3: ADVANCED SPECIALIZATION', c.advancedSkills, Colors.purple, isDark),
      ],
    );
  }

  Widget _buildPathwayStage(String title, List<String> skills, Color color, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color, letterSpacing: 0.5),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (skills.isEmpty)
            Text('Foundational modules and exercises.', style: TextStyle(fontSize: 12, color: Colors.grey[500]))
          else
            ...skills.map((s) => Padding(
                  padding: const EdgeInsets.only(bottom: 4.0),
                  child: Row(
                    children: [
                      const Icon(Icons.check_rounded, size: 14, color: Colors.grey),
                      const SizedBox(width: 6),
                      Expanded(child: Text(s, style: const TextStyle(fontSize: 12))),
                    ],
                  ),
                )),
        ],
      ),
    );
  }

  Widget _buildRelatedCareers(BuildContext context, CareerModel c, bool isDark) {
    if (c.relatedCareers.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: c.relatedCareers.map((name) {
        final matched = CareerService.searchCareers(name).firstOrNull;

        return ActionChip(
          label: Text(name, style: const TextStyle(fontSize: 12)),
          avatar: const Icon(Icons.arrow_outward_rounded, size: 14),
          onPressed: () {
            if (matched != null) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => CareerDetailScreen(career: matched)),
              );
            }
          },
        );
      }).toList(),
    );
  }

  Widget _buildRelatedBranches(BuildContext context, CareerModel c, bool isDark) {
    if (c.relatedBranches.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: c.relatedBranches.map((branchCode) {
        final branch = BranchService.getBranchById(branchCode);

        return ActionChip(
          backgroundColor: AppColors.primaryBlue.withValues(alpha: 0.1),
          label: Text(
            branch != null ? '${branch.shortName} (${branch.name})' : branchCode,
            style: const TextStyle(fontSize: 12, color: AppColors.primaryBlue, fontWeight: FontWeight.bold),
          ),
          onPressed: () {
            if (branch != null) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => BranchDetailScreen(branch: branch)),
              );
            }
          },
        );
      }).toList(),
    );
  }

  Widget _buildRoadmapPreview(CareerModel c, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
              : [const Color(0xFFEFF6FF), const Color(0xFFDBEAFE)],
        ),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.alt_route_rounded, color: AppColors.primaryBlue),
              const SizedBox(width: 8),
              Text(
                '${c.name} Learning Roadmap',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Master ${c.requiredSkills.take(3).join(', ')} through structured milestones, real-world portfolio projects, and interview preparation.',
            style: const TextStyle(fontSize: 13, height: 1.4),
          ),
        ],
      ),
    );
  }
}
