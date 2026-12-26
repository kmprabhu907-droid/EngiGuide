import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/project_model.dart';
import '../../providers/career_provider.dart';
import '../../providers/project_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/project_service.dart';
import '../practice/practice_hub_screen.dart';
import 'portfolio_dashboard_screen.dart';
import 'project_detail_screen.dart';

class ProjectHubScreen extends StatefulWidget {
  const ProjectHubScreen({super.key});

  @override
  State<ProjectHubScreen> createState() => _ProjectHubScreenState();
}

class _ProjectHubScreenState extends State<ProjectHubScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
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

  void _showFilterModal(BuildContext context, ProjectProvider prov) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder: (_, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Filter Projects', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      TextButton(
                        onPressed: () {
                          prov.resetFilters();
                          Navigator.pop(ctx);
                        },
                        child: const Text('Reset All'),
                      ),
                    ],
                  ),
                  const Divider(),
                  const SizedBox(height: 10),

                  // Difficulty Filter
                  const Text('Difficulty Level', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ProjectService.difficultyLevels.map((diff) {
                      final isSelected = prov.selectedDifficulty == diff;
                      return ChoiceChip(
                        label: Text(diff),
                        selected: isSelected,
                        onSelected: (selected) {
                          if (selected) {
                            prov.setDifficulty(diff);
                          }
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  // Category Filter
                  const Text('Category', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ProjectService.allCategories.map((cat) {
                      final isSelected = prov.selectedCategory == cat;
                      return ChoiceChip(
                        label: Text(cat),
                        selected: isSelected,
                        onSelected: (selected) {
                          if (selected) {
                            prov.setCategory(cat);
                          }
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  // Sort Option
                  const Text('Sort By', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: prov.selectedSort,
                    decoration: const InputDecoration(border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: 'recommended', child: Text('Recommended')),
                      DropdownMenuItem(value: 'beginner', child: Text('Beginner Friendly')),
                      DropdownMenuItem(value: 'advanced', child: Text('Most Advanced')),
                      DropdownMenuItem(value: 'title', child: Text('Alphabetical (A-Z)')),
                    ],
                    onChanged: (val) {
                      if (val != null) prov.setSortBy(val);
                    },
                  ),
                  const SizedBox(height: 24),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 46),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Apply Filters', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final projectProv = context.watch<ProjectProvider>();
    final careerProv = context.watch<CareerProvider>();
    final userProv = context.watch<UserProvider>();

    final filteredProjects = projectProv.filteredProjects;

    // Recommended projects for current student
    final recommended = ProjectService.getRecommendedProjects(
      branchId: userProv.userProfile.branch.isNotEmpty ? userProv.userProfile.branch : 'CSE',
      careerId: careerProv.activeCareerGoal?.id,
      currentSkills: careerProv.activeCareerGoal?.requiredSkills ?? ['Python', 'Dart'],
      limit: 3,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Project & Practice Hub'),
        actions: [
          IconButton(
            icon: const Icon(Icons.code_rounded),
            tooltip: 'Coding Practice & DSA',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PracticeHubScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.folder_special_rounded),
            tooltip: 'My Portfolio',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PortfolioDashboardScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search & Filter Header
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            color: isDark ? AppColors.darkSurface : Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search title, tech, skill, branch...',
                      hintStyle: const TextStyle(fontSize: 13),
                      prefixIcon: const Icon(Icons.search_rounded, size: 20),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                projectProv.setSearchQuery('');
                              },
                            )
                          : null,
                      contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                      ),
                    ),
                    onChanged: (val) => projectProv.setSearchQuery(val),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  icon: const Icon(Icons.tune_rounded),
                  tooltip: 'Filter Projects',
                  onPressed: () => _showFilterModal(context, projectProv),
                ),
              ],
            ),
          ),

          // Quick Category Chips
          Container(
            height: 48,
            color: isDark ? AppColors.darkSurface : Colors.white,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              itemCount: ProjectService.allCategories.length,
              itemBuilder: (context, index) {
                final cat = ProjectService.allCategories[index];
                final isSelected = cat == projectProv.selectedCategory;
                return Padding(
                  padding: const EdgeInsets.only(right: 6.0),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: isSelected,
                    labelStyle: TextStyle(
                      fontSize: 11,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      color: isSelected ? Colors.white : (isDark ? Colors.grey[300] : Colors.grey[800]),
                    ),
                    selectedColor: AppColors.primaryBlue,
                    onSelected: (selected) {
                      if (selected) projectProv.setCategory(cat);
                    },
                  ),
                );
              },
            ),
          ),
          const Divider(height: 1),

          // Project List Body
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // "Projects For You" Recommendation Card (when not searching)
                if (projectProv.searchQuery.isEmpty && projectProv.selectedCategory == 'All') ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDark
                            ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
                            : [AppColors.primaryBlue.withValues(alpha: 0.08), Colors.white],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.auto_awesome_rounded, color: Colors.amber, size: 20),
                            SizedBox(width: 8),
                            Text('PROJECTS FOR YOU', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.0, color: AppColors.primaryBlue)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Curated recommendations matching your engineering branch and learning career track.',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        const SizedBox(height: 10),
                        ...recommended.map((rec) => _buildRecommendationRow(context, rec, isDark)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Filter Results Count
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('All Projects (${filteredProjects.length})', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                    if (projectProv.selectedCategory != 'All' || projectProv.selectedDifficulty != 'All Difficulties')
                      TextButton(
                        onPressed: () => projectProv.resetFilters(),
                        child: const Text('Clear Filters', style: TextStyle(fontSize: 12)),
                      ),
                  ],
                ),
                const SizedBox(height: 8),

                if (filteredProjects.isEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Center(
                      child: Column(
                        children: [
                          const Icon(Icons.search_off_rounded, size: 48, color: Colors.grey),
                          const SizedBox(height: 12),
                          const Text('No projects match your filter criteria.', style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          TextButton(onPressed: () => projectProv.resetFilters(), child: const Text('Reset All Filters')),
                        ],
                      ),
                    ),
                  ),
                ] else ...[
                  ...filteredProjects.map((p) => _buildProjectCard(context, p, isDark, userProv)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationRow(BuildContext context, ProjectModel p, bool isDark) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ProjectDetailScreen(project: p)),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: _getDifficultyColor(p.difficulty).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(p.difficulty, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: _getDifficultyColor(p.difficulty))),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(p.title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
            const Icon(Icons.chevron_right_rounded, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildProjectCard(BuildContext context, ProjectModel p, bool isDark, UserProvider userProv) {
    final bookmarkKey = 'project_${p.id}';
    final isSaved = userProv.userProfile.bookmarks.contains(bookmarkKey) ||
        userProv.userProfile.bookmarks.contains(p.id);

    final completedCount = p.completedMilestonesCount;
    final totalCount = p.totalMilestonesCount;
    final progress = p.progressPercentage;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ProjectDetailScreen(project: p)),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(14.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: _getDifficultyColor(p.difficulty).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          p.difficulty,
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: _getDifficultyColor(p.difficulty)),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkSurfaceVariant : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          p.category,
                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: Icon(
                      isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                      size: 20,
                      color: isSaved ? Colors.amber : Colors.grey,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => userProv.toggleBookmark(bookmarkKey),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(p.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(
                p.shortDescription,
                style: const TextStyle(fontSize: 12, color: Colors.grey, height: 1.3),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 10),

              // Technologies Wrap
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: p.technologies.take(4).map((t) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                  ),
                  child: Text(t, style: const TextStyle(fontSize: 10)),
                )).toList(),
              ),
              const SizedBox(height: 12),

              // Milestone Progress Bar
              if (completedCount > 0) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('$completedCount of $totalCount Milestones', style: const TextStyle(fontSize: 10, color: Colors.grey)),
                    Text('${(progress * 100).round()}%', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
                  ],
                ),
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: progress,
                  backgroundColor: isDark ? AppColors.darkSurfaceVariant : Colors.grey[200],
                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryBlue),
                  minHeight: 4,
                  borderRadius: BorderRadius.circular(2),
                ),
                const SizedBox(height: 10),
              ],

              // Footer
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.schedule_rounded, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(p.estimatedTime, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                    ],
                  ),
                  const Row(
                    children: [
                      Text('Build Project', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
                      SizedBox(width: 4),
                      Icon(Icons.arrow_forward_rounded, size: 14, color: AppColors.primaryBlue),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
