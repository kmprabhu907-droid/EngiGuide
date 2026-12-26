import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/skill_model.dart';
import '../../providers/skill_provider.dart';
import '../../providers/user_provider.dart';
import '../../models/learning_resource_model.dart';
import '../../services/resource_service.dart';
import '../../services/url_launcher_service.dart';
import '../ai/ai_assistant_screen.dart';
import 'course_player_screen.dart';

class SkillDetailScreen extends StatelessWidget {
  final SkillModel skill;

  const SkillDetailScreen({super.key, required this.skill});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final skillProvider = context.watch<SkillProvider>();
    final progress = skillProvider.getSkillProgress(skill.id);
    final percentage = (progress * 100).round();
    final status = skillProvider.getSkillStatus(skill.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(skill.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Reset Progress',
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Reset Progress?'),
                  content: Text('Reset completed topics and lessons for ${skill.name}?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                    ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Reset')),
                  ],
                ),
              );
              if (confirmed == true) {
                await skillProvider.resetSkillProgress(skill.id);
              }
            },
          ),
        ],
      ),
      bottomNavigationBar: skill.courseModules.isNotEmpty
          ? Container(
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
                          builder: (_) => CoursePlayerScreen(skill: skill, module: skill.courseModules.first),
                        ),
                      );
                    },
                    icon: const Icon(Icons.play_circle_fill_rounded),
                    label: Text('START INTERACTIVE ${skill.name.toUpperCase()} COURSE'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
                    ),
                  ),
                ),
              ),
            )
          : null,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. HERO BANNER & PROGRESS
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
                          skill.category,
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 11),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Chip(
                        label: Text(skill.difficulty, style: const TextStyle(color: Colors.white, fontSize: 11)),
                        backgroundColor: Colors.black26,
                        visualDensity: VisualDensity.compact,
                      ),
                      const Spacer(),
                      Chip(
                        label: Text(status, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                        backgroundColor: status == 'Completed' ? Colors.green.shade700 : (status == 'In Progress' ? Colors.orange.shade800 : Colors.black26),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    skill.name,
                    style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    skill.description,
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 13, height: 1.45),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _buildHeaderTag('Estimated: ${skill.estimatedLearningTime}'),
                      const SizedBox(width: 8),
                      _buildHeaderTag('${skill.allTopics.length} Topics'),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Progress Bar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Mastery Progress: $percentage%',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                      Text(
                        '${skillProvider.getCompletedTopicsCount(skill.id)} / ${skill.allTopics.length} Topics',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 11),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      backgroundColor: Colors.white24,
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.greenAccent),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // 2. WHY LEARN & WHERE USED
            _buildSectionHeader('Why Learn & Real-World Use', Icons.lightbulb_rounded, isDark),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (skill.whyLearn.isNotEmpty) ...[
                      const Text('Why Learn This Skill?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.primaryBlue)),
                      const SizedBox(height: 4),
                      Text(skill.whyLearn, style: const TextStyle(fontSize: 13, height: 1.45)),
                      const SizedBox(height: 12),
                    ],
                    if (skill.whereUsed.isNotEmpty) ...[
                      const Text('Where It Is Used in Industry:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.primaryBlue)),
                      const SizedBox(height: 6),
                      ...skill.whereUsed.map((u) => Padding(
                            padding: const EdgeInsets.only(bottom: 4.0),
                            child: Row(
                              children: [
                                const Icon(Icons.check_circle_outline_rounded, size: 16, color: AppColors.statusSuccess),
                                const SizedBox(width: 8),
                                Expanded(child: Text(u, style: const TextStyle(fontSize: 12))),
                              ],
                            ),
                          )),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // 3. PREREQUISITES, CAREERS & BRANCHES
            _buildSectionHeader('Prerequisites & Career Pathways', Icons.alt_route_rounded, isDark),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Prerequisites:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primaryBlue)),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      children: skill.prerequisites.map((p) => Chip(label: Text(p, style: const TextStyle(fontSize: 11)), visualDensity: VisualDensity.compact)).toList(),
                    ),
                    const Divider(height: 20),
                    const Text('Connected Career Paths:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primaryBlue)),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: skill.careerPaths.map((c) => Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.accentCyan.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(AppRadius.pill),
                            ),
                            child: Text(c, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.accentCyan)),
                          )).toList(),
                    ),
                    const Divider(height: 20),
                    const Text('Relevant Engineering Branches:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primaryBlue)),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      children: skill.relatedBranches.map((b) => Chip(
                            avatar: const Icon(Icons.school_rounded, size: 14),
                            label: Text(b, style: const TextStyle(fontSize: 11)),
                            visualDensity: VisualDensity.compact,
                          )).toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // 4. INTERACTIVE TOPICS BREAKDOWN (Check off topics!)
            _buildSectionHeader('Interactive Learning Path', Icons.checklist_rounded, isDark),
            const Text(
              'Tap each topic as you master it to increment your real progress percentage.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            _buildInteractiveTierList('1. Beginner Foundations', skill.beginnerTopics, skill.id, Colors.green, skillProvider, isDark),
            const SizedBox(height: 8),
            _buildInteractiveTierList('2. Intermediate Core', skill.intermediateTopics, skill.id, Colors.blue, skillProvider, isDark),
            const SizedBox(height: 8),
            _buildInteractiveTierList('3. Advanced Specialization', skill.advancedTopics, skill.id, Colors.deepPurple, skillProvider, isDark),
            const SizedBox(height: AppSpacing.lg),

            // 5. COURSE MODULES (if configured)
            if (skill.courseModules.isNotEmpty) ...[
              _buildSectionHeader('Structured Course Modules (${skill.courseModules.length})', Icons.menu_book_rounded, isDark),
              ...skill.courseModules.map((m) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
                    child: ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlue.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.play_arrow_rounded, color: AppColors.primaryBlue),
                      ),
                      title: Text(m.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      subtitle: Text('${m.lessons.length} Lessons • Quiz included', style: const TextStyle(fontSize: 12)),
                      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => CoursePlayerScreen(skill: skill, module: m)),
                        );
                      },
                    ),
                  )),
              const SizedBox(height: AppSpacing.lg),
            ],

            // 6. RECOMMENDED PROJECTS
            if (skill.projects.isNotEmpty) ...[
              _buildSectionHeader('Tiered Hands-On Projects', Icons.rocket_launch_rounded, isDark),
              ...skill.projects.map((proj) => Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(proj.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                              ),
                              Chip(
                                label: Text(proj.difficulty, style: const TextStyle(fontSize: 10)),
                                visualDensity: VisualDensity.compact,
                                backgroundColor: isDark ? AppColors.darkSurfaceBorder : Colors.grey.shade100,
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(proj.description, style: const TextStyle(fontSize: 12, height: 1.4)),
                          const SizedBox(height: 8),
                          Text('Expected Output: ${proj.expectedOutput}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.primaryBlue)),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Text('Est. Time: ${proj.estimatedTime}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                              const Spacer(),
                              Wrap(
                                spacing: 4,
                                children: proj.technologies.map((t) => Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.black12,
                                        borderRadius: BorderRadius.circular(AppRadius.sm),
                                      ),
                                      child: Text(t, style: const TextStyle(fontSize: 10)),
                                    )).toList(),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  )),
              const SizedBox(height: AppSpacing.lg),
            ],

            // 7. PRACTICE & CODING PLATFORMS
            _buildSectionHeader('Practice & Coding Platforms', Icons.code_rounded, isDark),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Supported Practice Platforms:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: skill.practicePlatforms.map((plat) => ActionChip(
                            avatar: const Icon(Icons.open_in_new_rounded, size: 14),
                            label: Text(plat),
                            onPressed: () {
                              _openPlatformModal(context, plat);
                            },
                          )).toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // 8. VERIFIED RESOURCES (Grouped: START HERE -> BEGINNER -> INTERMEDIATE -> ADVANCED)
            _buildSectionHeader('Recommended Learning Resources', Icons.verified_rounded, isDark),
            Builder(builder: (ctx) {
              final userProvider = ctx.watch<UserProvider>();
              final bookmarkedIds = userProvider.userProfile.bookmarks;
              final groupedResources = ResourceService.getResourcesBySkillGrouped(skill.id);
              final hasVerified = groupedResources.values.any((list) => list.isNotEmpty);

              if (hasVerified) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTieredResourceList(ctx, 'START HERE', groupedResources[ResourceTier.startHere]!, Colors.teal, isDark, userProvider, bookmarkedIds),
                    _buildTieredResourceList(ctx, 'BEGINNER', groupedResources[ResourceTier.beginner]!, Colors.green, isDark, userProvider, bookmarkedIds),
                    _buildTieredResourceList(ctx, 'INTERMEDIATE', groupedResources[ResourceTier.intermediate]!, Colors.blue, isDark, userProvider, bookmarkedIds),
                    _buildTieredResourceList(ctx, 'ADVANCED', groupedResources[ResourceTier.advanced]!, Colors.purple, isDark, userProvider, bookmarkedIds),
                  ],
                );
              }

              // Fallback to skill model resources if not in ResourceService
              if (skill.resources.isNotEmpty) {
                return Column(
                  children: skill.resources.map((res) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
                      child: ListTile(
                        leading: const Icon(Icons.menu_book_rounded, color: AppColors.primaryBlue),
                        title: Text(res.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        subtitle: Text('${res.provider} • ${res.type}'),
                        trailing: const Icon(Icons.open_in_new_rounded, size: 16),
                        onTap: () {
                          UrlLauncherService.launchResource(ctx, res.url, resourceTitle: res.title);
                        },
                      ),
                    );
                  }).toList(),
                );
              }

              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 8.0),
                child: Text('Curated resources are currently being verified for this skill.', style: TextStyle(fontSize: 12, color: Colors.grey)),
              );
            }),
            const SizedBox(height: AppSpacing.lg),

            // 9. CONNECTORS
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
                    label: Text('Ask AI Tutor about ${skill.name}'),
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

  Widget _buildInteractiveTierList(
    String tierTitle,
    List<String> topics,
    String skillId,
    Color color,
    SkillProvider provider,
    bool isDark,
  ) {
    if (topics.isEmpty) return const SizedBox.shrink();

    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
      child: ExpansionTile(
        initiallyExpanded: true,
        leading: Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        title: Text(tierTitle, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: color)),
        subtitle: Text('${topics.where((t) => provider.isTopicCompleted(skillId, t)).length} of ${topics.length} mastered', style: const TextStyle(fontSize: 11, color: Colors.grey)),
        children: topics.map((t) {
          final isCompleted = provider.isTopicCompleted(skillId, t);
          return CheckboxListTile(
            value: isCompleted,
            onChanged: (val) async {
              await provider.toggleTopicCompletion(skillId, t);
            },
            title: Text(
              t,
              style: TextStyle(
                fontSize: 13,
                decoration: isCompleted ? TextDecoration.lineThrough : null,
                color: isCompleted ? Colors.grey : (isDark ? Colors.white : Colors.black87),
              ),
            ),
            dense: true,
            activeColor: color,
          );
        }).toList(),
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

  Widget _buildTieredResourceList(
    BuildContext context,
    String tierTitle,
    List<LearningResourceModel> list,
    Color color,
    bool isDark,
    UserProvider userProvider,
    List<String> bookmarkedIds,
  ) {
    if (list.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
              const SizedBox(width: 6),
              Text(
                tierTitle,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: color, letterSpacing: 0.5),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ...list.map((res) {
            final isBookmarked = bookmarkedIds.contains(res.id);
            final isYT = res.type == ResourceType.youtube;

            return Card(
              margin: const EdgeInsets.only(bottom: 6),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
              child: ListTile(
                leading: Icon(
                  isYT ? Icons.smart_display_rounded : Icons.menu_book_rounded,
                  color: isYT ? Colors.red : color,
                ),
                title: Text(res.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                subtitle: Text('${res.provider} • ${res.typeLabel} • ${res.duration}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(
                        isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                        color: isBookmarked ? AppColors.accentAmber : Colors.grey,
                        size: 20,
                      ),
                      onPressed: () {
                        userProvider.toggleBookmark(res.id);
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.open_in_new_rounded, size: 18, color: AppColors.primaryBlue),
                      tooltip: 'Open in Browser',
                      onPressed: () {
                        UrlLauncherService.launchResource(
                          context,
                          res.url,
                          resourceTitle: res.title,
                          resourceId: res.id,
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  void _openPlatformModal(BuildContext context, String platform) {
    String url = 'https://leetcode.com';
    if (platform.toLowerCase().contains('kaggle')) url = 'https://www.kaggle.com';
    if (platform.toLowerCase().contains('hackerrank')) url = 'https://www.hackerrank.com';
    if (platform.toLowerCase().contains('codeforces')) url = 'https://codeforces.com';

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.card))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.open_in_browser_rounded, color: AppColors.primaryBlue),
                const SizedBox(width: 10),
                Text(platform, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 12),
            Text('Practice coding challenges, exercises, and assessments directly on $platform.'),
            const SizedBox(height: 8),
            Text('URL: $url', style: const TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  UrlLauncherService.launchResource(context, url, resourceTitle: platform);
                },
                icon: const Icon(Icons.open_in_new_rounded),
                label: Text('Launch $platform'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
