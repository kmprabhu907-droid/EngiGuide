import 'package:flutter/material.dart';
import '../../app/app_theme.dart';
import '../../models/branch_model.dart';
import '../../services/branch_service.dart';
import '../career/career_roadmaps_screen.dart';
import '../ai/ai_assistant_screen.dart';
import 'branch_comparison_screen.dart';

class BranchDetailScreen extends StatelessWidget {
  final BranchModel branch;

  const BranchDetailScreen({super.key, required this.branch});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(branch.shortName),
        actions: [
          IconButton(
            icon: const Icon(Icons.compare_arrows_rounded),
            tooltip: 'Compare Branch',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BranchComparisonScreen(initialBranchIds: [branch.id]),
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
          boxShadow: AppShadows.medium(context),
          border: Border(top: BorderSide(color: isDark ? AppColors.darkSurfaceBorder : AppColors.lightSurfaceBorder)),
        ),
        child: SafeArea(
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CareerRoadmapsScreen(targetBranch: branch),
                  ),
                );
              },
              icon: const Icon(Icons.alt_route_rounded, size: 20),
              label: Text('BUILD MY ${branch.shortName} ROADMAP', style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. OVERVIEW & BANNER
            Container(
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
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 13),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          branch.category,
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Chip(
                        label: Text(branch.difficultyLevel, style: const TextStyle(color: Colors.white, fontSize: 11)),
                        backgroundColor: Colors.black26,
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    branch.name,
                    style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    branch.description,
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 13, height: 1.45),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _buildHeaderTag('Math: ${branch.mathRequirement}'),
                      const SizedBox(width: 8),
                      _buildHeaderTag('Coding: ${branch.codingRequirement}'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // 2. WHAT YOU LEARN
            _buildSectionHeader('1. What You Study', Icons.menu_book_rounded, isDark),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  children: branch.whatYouStudy.map((item) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.check_circle_rounded, color: AppColors.statusSuccess, size: 18),
                            const SizedBox(width: 8),
                            Expanded(child: Text(item, style: const TextStyle(fontSize: 13, height: 1.4))),
                          ],
                        ),
                      )).toList(),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // 3. CORE SUBJECTS
            _buildSectionHeader('2. Core Curriculum Subjects', Icons.layers_rounded, isDark),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: branch.coreSubjects
                  .map((subj) => Chip(
                        avatar: const Icon(Icons.book_rounded, size: 16, color: AppColors.primaryBlue),
                        label: Text(subj, style: const TextStyle(fontSize: 12)),
                      ))
                  .toList(),
            ),
            const SizedBox(height: AppSpacing.lg),

            // 4. SKILLS (Beginner, Intermediate, Advanced)
            _buildSectionHeader('3. Technical Skills Progression', Icons.trending_up_rounded, isDark),
            _buildSkillTierCard('Beginner Foundations', branch.beginnerSkills, Colors.green, isDark),
            const SizedBox(height: 8),
            _buildSkillTierCard('Intermediate Specialization', branch.intermediateSkills, Colors.blue, isDark),
            const SizedBox(height: 8),
            _buildSkillTierCard('Advanced Industry Mastery', branch.advancedSkills, Colors.deepPurple, isDark),
            const SizedBox(height: AppSpacing.lg),

            // 5. TOOLS & TECHNOLOGIES
            _buildSectionHeader('4. Industry Tools & Software', Icons.handyman_rounded, isDark),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: branch.softwareTools
                  .map((tool) => Chip(
                        backgroundColor: AppColors.accentViolet.withValues(alpha: 0.15),
                        avatar: const Icon(Icons.build_circle_rounded, size: 16, color: AppColors.accentViolet),
                        label: Text(tool, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                      ))
                  .toList(),
            ),
            const SizedBox(height: AppSpacing.lg),

            // 6. CAREER PATHS
            _buildSectionHeader('5. Multiple Career Paths (${branch.careerPaths.length})', Icons.alt_route_rounded, isDark),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: branch.careerPaths
                  .map((path) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlue.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.25)),
                        ),
                        child: Text(
                          path,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
                        ),
                      ))
                  .toList(),
            ),
            const SizedBox(height: AppSpacing.lg),

            // 7. ROADMAP PREVIEW & ACTION
            _buildSectionHeader('6. Structured 4-Stage Learning Roadmap', Icons.map_rounded, isDark),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildRoadmapMilestoneItem('1. Foundational Theory & Math', branch.beginnerSkills.take(3).join(', '), isDark),
                    _buildRoadmapMilestoneItem('2. Core Engineering & Lab Practice', branch.intermediateSkills.take(3).join(', '), isDark),
                    _buildRoadmapMilestoneItem('3. Advanced Specialization', branch.advancedSkills.take(3).join(', '), isDark),
                    _buildRoadmapMilestoneItem('4. Capstone Portfolio Projects', branch.recommendedProjects.take(2).join(', '), isDark),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CareerRoadmapsScreen(targetBranch: branch),
                            ),
                          );
                        },
                        icon: const Icon(Icons.alt_route_rounded, size: 18),
                        label: Text('Open Full ${branch.shortName} Roadmap View'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // 8. RECOMMENDED PROJECTS
            _buildSectionHeader('7. Recommended Project Ideas', Icons.rocket_launch_rounded, isDark),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  children: branch.recommendedProjects.map((p) => ListTile(
                        leading: const Icon(Icons.lightbulb_rounded, color: Colors.amber, size: 22),
                        title: Text(p, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                      )).toList(),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // 9. HIGHER STUDIES & PUBLIC SECTOR OPPORTUNITIES
            _buildSectionHeader('8. Higher Studies & Government / PSU Opportunities', Icons.account_balance_rounded, isDark),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Higher Study Programs:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primaryBlue)),
                    const SizedBox(height: 4),
                    ...branch.higherStudyOptions.map((opt) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2.0),
                          child: Row(
                            children: [
                              const Icon(Icons.school_rounded, size: 16, color: AppColors.accentViolet),
                              const SizedBox(width: 8),
                              Expanded(child: Text(opt, style: const TextStyle(fontSize: 12))),
                            ],
                          ),
                        )),
                    const Divider(height: 20),
                    const Text('Government & Public Sector (PSU / Defense / Research):', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primaryBlue)),
                    const SizedBox(height: 4),
                    ...branch.governmentPublicSector.map((gov) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2.0),
                          child: Row(
                            children: [
                              const Icon(Icons.verified_rounded, size: 16, color: AppColors.statusSuccess),
                              const SizedBox(width: 8),
                              Expanded(child: Text(gov, style: const TextStyle(fontSize: 12))),
                            ],
                          ),
                        )),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // 10. CERTIFICATIONS & INDUSTRY APPLICATION
            _buildSectionHeader('9. Industry Certifications & Recruiters', Icons.verified_user_rounded, isDark),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: branch.recommendedCertifications
                  .map((cert) => Chip(
                        avatar: const Icon(Icons.card_membership_rounded, size: 16, color: AppColors.statusSuccess),
                        label: Text(cert, style: const TextStyle(fontSize: 11)),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: branch.topRecruiters
                  .map((rec) => Chip(
                        avatar: const Icon(Icons.business_center_rounded, size: 16),
                        label: Text(rec, style: const TextStyle(fontSize: 11)),
                      ))
                  .toList(),
            ),
            const SizedBox(height: AppSpacing.lg),

            // 11. RELATED BRANCHES
            _buildSectionHeader('10. Related Engineering Branches', Icons.hub_rounded, isDark),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: branch.relatedBranches.map((code) {
                final related = BranchService.getBranchById(code);
                return ActionChip(
                  avatar: const Icon(Icons.link_rounded, size: 16),
                  label: Text(related != null ? '${related.shortName} (${related.name})' : code),
                  onPressed: () {
                    if (related != null) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => BranchDetailScreen(branch: related)),
                      );
                    }
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.xl),

            // Connectors
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AiAssistantScreen()),
                      );
                    },
                    icon: const Icon(Icons.psychology_rounded, size: 18),
                    label: const Text('Ask AI Tutor'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxl),
          ],
        ),
      ),
    );
  }

  Widget _buildSkillTierCard(String tierTitle, List<String> skills, Color color, bool isDark) {
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                const SizedBox(width: 8),
                Text(tierTitle, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: color)),
              ],
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: skills.map((s) => Chip(
                    label: Text(s, style: const TextStyle(fontSize: 11)),
                    visualDensity: VisualDensity.compact,
                    backgroundColor: isDark ? AppColors.darkSurfaceBorder : Colors.grey.shade100,
                  )).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoadmapMilestoneItem(String title, String desc, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.radio_button_checked_rounded, color: AppColors.primaryBlue, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                Text(desc, style: TextStyle(fontSize: 11, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white12,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(text, style: const TextStyle(fontSize: 11, color: Colors.white)),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs + 2),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.primaryBlue),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
