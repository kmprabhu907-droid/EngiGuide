import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/project_model.dart';
import '../../providers/project_provider.dart';
import '../../services/url_launcher_service.dart';

class PortfolioDashboardScreen extends StatelessWidget {
  const PortfolioDashboardScreen({super.key});

  void _showAddProjectDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final techCtrl = TextEditingController();
    final skillsCtrl = TextEditingController();
    final githubCtrl = TextEditingController();
    final demoCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Add Project to Portfolio', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Project Title *', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: descCtrl,
                  decoration: const InputDecoration(labelText: 'Short Description', border: OutlineInputBorder()),
                  maxLines: 2,
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: techCtrl,
                  decoration: const InputDecoration(labelText: 'Technologies (comma separated)', hintText: 'Flutter, Firebase, Dart', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: skillsCtrl,
                  decoration: const InputDecoration(labelText: 'Skills (comma separated)', hintText: 'Clean Architecture, REST APIs', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: githubCtrl,
                  decoration: const InputDecoration(labelText: 'GitHub Repository URL *', hintText: 'https://github.com/user/repo', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: demoCtrl,
                  decoration: const InputDecoration(labelText: 'Live Demo URL (optional)', hintText: 'https://demo-app.com', border: OutlineInputBorder()),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                final title = titleCtrl.text.trim();
                final github = githubCtrl.text.trim();
                final demo = demoCtrl.text.trim();

                if (title.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter a project title.')));
                  return;
                }
                if (github.isEmpty || !UrlLauncherService.isValidWebUrl(github)) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter a valid HTTP/HTTPS GitHub URL.')));
                  return;
                }
                if (demo.isNotEmpty && !UrlLauncherService.isValidWebUrl(demo)) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter a valid live demo URL or leave it blank.')));
                  return;
                }

                final item = PortfolioProjectModel(
                  id: 'portfolio_custom_${DateTime.now().millisecondsSinceEpoch}',
                  title: title,
                  description: descCtrl.text.trim(),
                  technologies: techCtrl.text.split(',').map((t) => t.trim()).where((t) => t.isNotEmpty).toList(),
                  skills: skillsCtrl.text.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList(),
                  githubUrl: github,
                  demoUrl: demo.isNotEmpty ? demo : null,
                  completedAt: DateTime.now().toIso8601String().substring(0, 10),
                );

                context.read<ProjectProvider>().addPortfolioProject(item);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Project added to your portfolio!'), backgroundColor: Colors.green));
              },
              child: const Text('Add Project'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final projectProv = context.watch<ProjectProvider>();
    final portfolio = projectProv.portfolio;

    // Collect all unique skills and technologies demonstrated
    final allTech = <String>{};
    final allSkills = <String>{};
    for (final p in portfolio) {
      allTech.addAll(p.technologies);
      allSkills.addAll(p.skills);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Engineering Portfolio'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            tooltip: 'Add Project to Portfolio',
            onPressed: () => _showAddProjectDialog(context),
          ),
        ],
      ),
      body: portfolio.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.folder_special_outlined, size: 64, color: isDark ? Colors.grey[600] : Colors.grey[400]),
                    const SizedBox(height: 16),
                    const Text(
                      'No Portfolio Projects Yet',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Complete milestones in the Project Hub, publish your code to GitHub, and add projects here to showcase your skills to recruiters.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: Colors.grey, height: 1.4),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add Project Manually'),
                      onPressed: () => _showAddProjectDialog(context),
                    ),
                  ],
                ),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Portfolio Summary Card
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDark
                            ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
                            : [AppColors.primaryBlue.withValues(alpha: 0.08), Colors.white],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.verified_rounded, color: Colors.green, size: 24),
                            SizedBox(width: 8),
                            Text('VERIFIED STUDENT SHOWCASE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 1.0, color: Colors.green)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildStatItem('${portfolio.length}', 'Projects Completed'),
                            _buildStatItem('${allTech.length}', 'Technologies'),
                            _buildStatItem('${allSkills.length}', 'Skills Proven'),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Showcased Projects (${portfolio.length})', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      TextButton.icon(
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('Add Project', style: TextStyle(fontSize: 12)),
                        onPressed: () => _showAddProjectDialog(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Project List
                  ...portfolio.map((p) => _buildPortfolioCard(context, p, isDark, projectProv)),
                ],
              ),
            ),
    );
  }

  Widget _buildStatItem(String val, String label) {
    return Column(
      children: [
        Text(val, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
      ],
    );
  }

  Widget _buildPortfolioCard(BuildContext context, PortfolioProjectModel item, bool isDark, ProjectProvider prov) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(item.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Colors.red),
                  tooltip: 'Remove from Portfolio',
                  onPressed: () {
                    prov.removePortfolioProject(item.id);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Project removed from portfolio.')));
                  },
                ),
              ],
            ),
            if (item.description.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(item.description, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ],
            if (item.technologies.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: item.technologies.map((t) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurfaceVariant : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(t, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600)),
                )).toList(),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? const Color(0xFF334155) : const Color(0xFF24292E),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  icon: const Icon(Icons.code_rounded, size: 16),
                  label: const Text('Open GitHub Repo', style: TextStyle(fontSize: 12)),
                  onPressed: () => UrlLauncherService.launchURL(item.githubUrl),
                ),
                if (item.demoUrl != null && item.demoUrl!.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    icon: const Icon(Icons.open_in_browser_rounded, size: 16),
                    label: const Text('Live Demo', style: TextStyle(fontSize: 12)),
                    onPressed: () => UrlLauncherService.launchURL(item.demoUrl!),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
