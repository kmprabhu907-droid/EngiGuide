import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/project_model.dart';
import '../../providers/project_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/skill_service.dart';
import '../../services/url_launcher_service.dart';
import '../../widgets/section_header.dart';
import '../skills/skill_detail_screen.dart';
import 'roadmap_wizard_screen.dart';

class ProjectDetailScreen extends StatefulWidget {
  final ProjectModel project;

  const ProjectDetailScreen({super.key, required this.project});

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> {
  final TextEditingController _githubController = TextEditingController();
  final TextEditingController _demoController = TextEditingController();

  final Map<String, bool> _qualityChecklist = {
    'Problem clearly defined': false,
    'Solution implemented': false,
    'README documentation created': false,
    'Code cleanly organized & formatted': false,
    'Test cases verified': false,
    'GitHub repository created': false,
    'Live demo deployed (if applicable)': false,
    'Architecture diagram added': false,
  };

  @override
  void dispose() {
    _githubController.dispose();
    _demoController.dispose();
    super.dispose();
  }

  Color _getDifficultyColor(String diff) {
    switch (diff.toLowerCase()) {
      case 'beginner':
        return Colors.green;
      case 'intermediate':
        return AppColors.primaryBlue;
      case 'advanced':
        return Colors.orange[800]!;
      case 'expert':
        return Colors.purple;
      default:
        return Colors.blue;
    }
  }

  void _openSkill(BuildContext context, String skillName) {
    final skill = SkillService.getSkillById(skillName) ??
        SkillService.getAllSkills().firstWhere(
          (s) => s.name.toLowerCase() == skillName.toLowerCase() || s.id.toLowerCase() == skillName.toLowerCase(),
          orElse: () => SkillService.getAllSkills().first,
        );

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => SkillDetailScreen(skill: skill)),
    );
  }

  void _submitToPortfolio(BuildContext context, ProjectModel project) {
    final githubUrl = _githubController.text.trim();
    final demoUrl = _demoController.text.trim();

    if (githubUrl.isEmpty || !UrlLauncherService.isValidWebUrl(githubUrl)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid HTTP/HTTPS GitHub repository URL.')),
      );
      return;
    }

    if (demoUrl.isNotEmpty && !UrlLauncherService.isValidWebUrl(demoUrl)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid live demo URL or leave it blank.')),
      );
      return;
    }

    final portfolioItem = PortfolioProjectModel(
      id: 'portfolio_${project.id}_${DateTime.now().millisecondsSinceEpoch}',
      projectId: project.id,
      title: project.title,
      description: project.shortDescription,
      technologies: project.technologies,
      skills: project.requiredSkills,
      githubUrl: githubUrl,
      demoUrl: demoUrl.isNotEmpty ? demoUrl : null,
      completedAt: DateTime.now().toIso8601String().substring(0, 10),
      qualityChecklist: Map.from(_qualityChecklist),
    );

    context.read<ProjectProvider>().addPortfolioProject(portfolioItem);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${project.title}" saved to your Portfolio!'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final projectProv = context.watch<ProjectProvider>();
    final userProv = context.watch<UserProvider>();

    // Get live project state with user milestone toggles
    final project = projectProv.getProject(widget.project.id);

    final bookmarkKey = 'project_${project.id}';
    final isSaved = userProv.userProfile.bookmarks.contains(bookmarkKey) ||
        userProv.userProfile.bookmarks.contains(project.id);

    final completedCount = project.completedMilestonesCount;
    final totalCount = project.totalMilestonesCount;
    final progress = project.progressPercentage;

    return Scaffold(
      appBar: AppBar(
        title: Text(project.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        actions: [
          IconButton(
            icon: Icon(
              isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              color: isSaved ? Colors.amber : null,
            ),
            tooltip: isSaved ? 'Saved in Profile' : 'Save Project',
            onPressed: () {
              userProv.toggleBookmark(bookmarkKey);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(isSaved ? 'Removed from saved projects' : 'Project bookmarked in your profile'),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero Header Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
                      : [AppColors.primaryBlue.withValues(alpha: 0.06), Colors.white],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getDifficultyColor(project.difficulty).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          project.difficulty.toUpperCase(),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: _getDifficultyColor(project.difficulty),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.schedule_rounded, size: 16, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text(project.estimatedTime, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    project.title,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, height: 1.3),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    project.shortDescription,
                    style: const TextStyle(fontSize: 13, height: 1.4, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),

                  // Progress Bar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Project Progress: $completedCount of $totalCount Milestones', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      Text('${(progress * 100).round()}%', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: progress,
                    backgroundColor: isDark ? AppColors.darkSurfaceVariant : Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(progress == 1.0 ? Colors.green : AppColors.primaryBlue),
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Overview & Problem Statement
            const SectionHeader(title: 'Problem Statement'),
            const SizedBox(height: 8),
            Text(project.fullDescription, style: const TextStyle(fontSize: 14, height: 1.5)),
            const SizedBox(height: 20),

            // Technologies Stack
            const SectionHeader(title: 'Technologies Used'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: project.technologies.map((t) => Chip(
                avatar: const Icon(Icons.code_rounded, size: 16, color: AppColors.primaryBlue),
                label: Text(t, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              )).toList(),
            ),
            const SizedBox(height: 20),

            // Required Skills (Links to Skills Hub)
            const SectionHeader(title: 'Required Skills (Tap to Learn)'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: project.requiredSkills.map((s) => ActionChip(
                avatar: const Icon(Icons.school_rounded, size: 16, color: AppColors.accentTeal),
                label: Text(s, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.accentTeal)),
                onPressed: () => _openSkill(context, s),
              )).toList(),
            ),
            const SizedBox(height: 20),

            // Learning Objectives
            const SectionHeader(title: 'What You Will Learn'),
            const SizedBox(height: 8),
            ...project.learningObjectives.map((obj) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 3.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.check_circle_outline_rounded, size: 16, color: Colors.green),
                  const SizedBox(width: 8),
                  Expanded(child: Text(obj, style: const TextStyle(fontSize: 13))),
                ],
              ),
            )),
            const SizedBox(height: 20),

            // Key Features
            const SectionHeader(title: 'Core Features to Build'),
            const SizedBox(height: 8),
            ...project.features.map((f) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 3.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.star_border_rounded, size: 16, color: Colors.amber),
                  const SizedBox(width: 8),
                  Expanded(child: Text(f, style: const TextStyle(fontSize: 13))),
                ],
              ),
            )),
            const SizedBox(height: 24),

            // Interactive Milestone Tracker
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SectionHeader(title: 'Step-by-Step Milestones'),
                Text('Tap to cycle status', style: TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 10),
            ...project.milestones.map((m) => _buildMilestoneTile(project.id, m, isDark, projectProv)),
            const SizedBox(height: 24),

            // Quality Checklist
            const SectionHeader(title: 'Project Quality Checklist'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
              ),
              child: Column(
                children: _qualityChecklist.keys.map((key) {
                  return CheckboxListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(key, style: const TextStyle(fontSize: 12)),
                    value: _qualityChecklist[key],
                    onChanged: (val) {
                      setState(() {
                        _qualityChecklist[key] = val ?? false;
                      });
                    },
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 24),

            // GitHub & Portfolio Section
            const SectionHeader(title: 'Add to My Portfolio'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Showcase your completed project to recruiters and mentors.', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _githubController,
                    decoration: const InputDecoration(
                      labelText: 'GitHub Repository URL *',
                      hintText: 'https://github.com/username/project',
                      prefixIcon: Icon(Icons.link_rounded),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _demoController,
                    decoration: const InputDecoration(
                      labelText: 'Live Demo URL (Optional)',
                      hintText: 'https://my-demo-app.com',
                      prefixIcon: Icon(Icons.open_in_browser_rounded),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 44),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.verified_rounded, size: 18),
                    label: const Text('Save to My Portfolio', style: TextStyle(fontWeight: FontWeight.bold)),
                    onPressed: () => _submitToPortfolio(context, project),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
      bottomNavigationBar: _buildStickyBottomBar(context, project, isDark),
    );
  }

  Widget _buildMilestoneTile(String projectId, ProjectMilestoneModel m, bool isDark, ProjectProvider prov) {
    IconData icon;
    Color color;
    String statusText;

    if (m.isCompleted) {
      icon = Icons.check_circle_rounded;
      color = Colors.green;
      statusText = 'Completed';
    } else if (m.isInProgress) {
      icon = Icons.hourglass_top_rounded;
      color = Colors.orange;
      statusText = 'In Progress';
    } else {
      icon = Icons.radio_button_unchecked_rounded;
      color = Colors.grey;
      statusText = 'Not Started';
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: ListTile(
        leading: Icon(icon, color: color, size: 24),
        title: Text(m.title, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, decoration: m.isCompleted ? TextDecoration.lineThrough : null)),
        subtitle: Text(m.description, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(statusText, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color)),
        ),
        onTap: () => prov.toggleProjectMilestone(projectId, m.id),
      ),
    );
  }

  Widget _buildStickyBottomBar(BuildContext context, ProjectModel project, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 10, offset: const Offset(0, -2)),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  side: const BorderSide(color: AppColors.primaryBlue),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: const Icon(Icons.alt_route_rounded, size: 18),
                label: const Text('Add to Roadmap', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                onPressed: () {
                  final initialBranch = project.relatedBranches.isNotEmpty ? project.relatedBranches.first : 'CSE';
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => RoadmapWizardScreen(initialBranchId: initialBranch)),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: const Icon(Icons.play_arrow_rounded, size: 18),
                label: const Text('Start Project', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                onPressed: () {
                  if (project.milestones.isNotEmpty && project.milestones.first.status == 'notStarted') {
                    context.read<ProjectProvider>().toggleProjectMilestone(project.id, project.milestones.first.id);
                  }
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Project started! Track your step-by-step milestones below.')),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
