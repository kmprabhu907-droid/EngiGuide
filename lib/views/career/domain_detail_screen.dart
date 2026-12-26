import 'package:flutter/material.dart';
import '../../app/app_theme.dart';
import '../../models/technology_domain_model.dart';
import '../../services/career_service.dart';
import '../../services/skill_service.dart';
import '../../services/branch_service.dart';
import '../skills/skill_detail_screen.dart';
import '../branch/branch_detail_screen.dart';
import 'career_detail_screen.dart';

class DomainDetailScreen extends StatelessWidget {
  final TechnologyDomainModel domain;

  const DomainDetailScreen({super.key, required this.domain});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(domain.name),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. HERO HEADER
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
                        : [const Color(0xFFEFF6FF), const Color(0xFFDBEAFE)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  border: Border.all(color: isDark ? AppColors.darkDivider : AppColors.lightDivider),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (domain.isPopular)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              color: AppColors.primaryBlue.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(AppRadius.pill),
                            ),
                            child: const Text('POPULAR', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
                          ),
                        if (domain.isEmerging)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.accentTeal.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(AppRadius.pill),
                            ),
                            child: const Text('EMERGING', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.accentTeal)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(domain.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(
                      domain.description,
                      style: TextStyle(fontSize: 14, height: 1.5, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // 2. WHY IT MATTERS
              _buildSectionHeader('Why This Domain Matters', Icons.lightbulb_outline_rounded, isDark),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  border: Border.all(color: isDark ? AppColors.darkDivider : AppColors.lightDivider),
                ),
                child: Text(
                  domain.whyItMatters,
                  style: TextStyle(fontSize: 13, height: 1.4, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // 3. INDUSTRY APPLICATIONS
              _buildSectionHeader('Industry Applications', Icons.precision_manufacturing_outlined, isDark),
              ...domain.industryApplications.map((app) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6.0),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_outline_rounded, size: 16, color: AppColors.accentTeal),
                      const SizedBox(width: 8),
                      Expanded(child: Text(app, style: const TextStyle(fontSize: 13))),
                    ],
                  ),
                );
              }),
              const SizedBox(height: AppSpacing.xl),

              // 4. CONNECTED CAREERS
              _buildSectionHeader('Careers in this Domain', Icons.work_rounded, isDark),
              ...domain.relatedCareerIds.map((careerId) {
                final c = CareerService.getCareerById(careerId);
                if (c == null) return const SizedBox.shrink();

                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
                  child: ListTile(
                    leading: const Icon(Icons.stars_rounded, color: AppColors.primaryBlue),
                    title: Text(c.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                    subtitle: Text('${c.category} • ${c.salaryRange}'),
                    trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => CareerDetailScreen(career: c)),
                      );
                    },
                  ),
                );
              }),
              const SizedBox(height: AppSpacing.xl),

              // 5. KEY SKILLS
              _buildSectionHeader('Key Skills & Technologies', Icons.psychology_outlined, isDark),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: domain.keySkillIds.map((skillId) {
                  final s = SkillService.getSkillById(skillId);
                  final label = s != null ? s.title : skillId.replaceAll('_', ' ').toUpperCase();

                  return ActionChip(
                    avatar: const Icon(Icons.school_outlined, size: 14),
                    label: Text(label, style: const TextStyle(fontSize: 12)),
                    onPressed: () {
                      if (s != null) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => SkillDetailScreen(skill: s)),
                        );
                      }
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.xl),

              // 6. PROGRAMMING LANGUAGES & TOOLS
              _buildSectionHeader('Languages & Tools', Icons.code_rounded, isDark),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  ...domain.programmingLanguages.map((l) => Chip(
                        label: Text(l, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
                        backgroundColor: AppColors.primaryBlue.withValues(alpha: 0.1),
                      )),
                  ...domain.tools.map((t) => Chip(
                        label: Text(t, style: const TextStyle(fontSize: 11, color: AppColors.accentViolet)),
                        backgroundColor: AppColors.accentViolet.withValues(alpha: 0.1),
                      )),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),

              // 7. LEARNING ROADMAP
              _buildSectionHeader('Step-by-Step Learning Roadmap', Icons.alt_route_rounded, isDark),
              ...List.generate(domain.learningPath.length, (index) {
                final step = domain.learningPath[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: AppColors.primaryBlue,
                        child: Text('${index + 1}', style: const TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(step, style: const TextStyle(fontSize: 13, height: 1.4)),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: AppSpacing.xl),

              // 8. RELATED ENGINEERING BRANCHES
              _buildSectionHeader('Related Engineering Branches', Icons.account_tree_outlined, isDark),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: domain.relatedBranches.map((code) {
                  final branch = BranchService.getBranchById(code);
                  return ActionChip(
                    backgroundColor: AppColors.primaryBlue.withValues(alpha: 0.1),
                    label: Text(branch != null ? branch.shortName : code, style: const TextStyle(color: AppColors.primaryBlue, fontWeight: FontWeight.bold, fontSize: 12)),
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
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.primaryBlue),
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
