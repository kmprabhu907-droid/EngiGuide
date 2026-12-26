import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../providers/skill_provider.dart';
import '../../services/skill_service.dart';
import 'skill_detail_screen.dart';

class SkillsExplorerScreen extends StatefulWidget {
  const SkillsExplorerScreen({super.key});

  @override
  State<SkillsExplorerScreen> createState() => _SkillsExplorerScreenState();
}

class _SkillsExplorerScreenState extends State<SkillsExplorerScreen> with SingleTickerProviderStateMixin {
  late TabController _viewTabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = 'All';
  String _selectedDifficulty = 'All';
  final String _selectedSort = 'Recommended';

  @override
  void initState() {
    super.initState();
    _viewTabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _viewTabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final skillProvider = context.watch<SkillProvider>();

    final skills = SkillService.filterSkills(
      category: _selectedCategory,
      difficulty: _selectedDifficulty,
      query: _searchQuery,
      sortBy: _selectedSort,
    );

    final categories = SkillService.getCategories();
    final difficulties = SkillService.getDifficultyLevels();
    final dependencyPaths = SkillService.getDependencyPaths();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Skills & Courses Hub', style: TextStyle(fontWeight: FontWeight.bold)),
        bottom: TabBar(
          controller: _viewTabController,
          indicatorColor: AppColors.primaryBlue,
          labelColor: AppColors.primaryBlue,
          unselectedLabelColor: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
          tabs: const [
            Tab(icon: Icon(Icons.grid_view_rounded), text: 'Skills Directory'),
            Tab(icon: Icon(Icons.hub_rounded), text: 'Learning Paths (Dependencies)'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _viewTabController,
        children: [
          // VIEW 1: ALL SKILLS DIRECTORY
          Column(
            children: [
              // Search Input
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.xs),
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val),
                  decoration: InputDecoration(
                    hintText: 'Search skills (Python, Docker, CAD, React)...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
                    filled: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),

              // Category Filter Pills
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 4),
                child: Row(
                  children: categories.map((cat) {
                    final isSel = _selectedCategory == cat;
                    return Padding(
                      padding: const EdgeInsets.only(right: 6.0),
                      child: FilterChip(
                        label: Text(cat, style: const TextStyle(fontSize: 11)),
                        selected: isSel,
                        onSelected: (selected) {
                          setState(() => _selectedCategory = cat);
                        },
                        selectedColor: AppColors.primaryBlue.withValues(alpha: 0.18),
                        checkmarkColor: AppColors.primaryBlue,
                        visualDensity: VisualDensity.compact,
                      ),
                    );
                  }).toList(),
                ),
              ),

              // Difficulty & Sort Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 2),
                child: Row(
                  children: [
                    Text(
                      '${skills.length} Skills',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
                    ),
                    const Spacer(),
                    // Difficulty Chips
                    Row(
                      children: difficulties.map((diff) {
                        final isSel = _selectedDifficulty == diff;
                        return Padding(
                          padding: const EdgeInsets.only(left: 4.0),
                          child: ChoiceChip(
                            label: Text(diff, style: const TextStyle(fontSize: 10)),
                            selected: isSel,
                            onSelected: (val) {
                              setState(() => _selectedDifficulty = diff);
                            },
                            visualDensity: VisualDensity.compact,
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 4),

              // Skill Cards List
              Expanded(
                child: skills.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.search_off_rounded, size: 48, color: Colors.grey),
                            const SizedBox(height: 8),
                            const Text('No skills match your search or filter.'),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  _selectedCategory = 'All';
                                  _selectedDifficulty = 'All';
                                  _searchController.clear();
                                  _searchQuery = '';
                                });
                              },
                              child: const Text('Reset All Filters'),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        itemCount: skills.length,
                        itemBuilder: (context, index) {
                          final s = skills[index];
                          final progress = skillProvider.getSkillProgress(s.id);
                          final percentage = (progress * 100).round();
                          final status = skillProvider.getSkillStatus(s.id);

                          return Card(
                            margin: const EdgeInsets.only(bottom: AppSpacing.md),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryBlue.withValues(alpha: 0.12),
                                          borderRadius: BorderRadius.circular(AppRadius.sm),
                                        ),
                                        child: Text(
                                          s.name,
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.primaryBlue),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          s.category,
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Chip(
                                        label: Text(s.difficulty, style: const TextStyle(fontSize: 10)),
                                        visualDensity: VisualDensity.compact,
                                        backgroundColor: isDark ? AppColors.darkSurfaceBorder : Colors.grey.shade100,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    s.description,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: 12, height: 1.4, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                                  ),
                                  const SizedBox(height: 10),
                                  // Top Careers
                                  Wrap(
                                    spacing: 4,
                                    runSpacing: 4,
                                    children: s.careerPaths.take(3).map((c) => Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: AppColors.accentCyan.withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(AppRadius.sm),
                                          ),
                                          child: Text(c, style: const TextStyle(fontSize: 10, color: AppColors.accentCyan)),
                                        )).toList(),
                                  ),
                                  const SizedBox(height: 12),
                                  // Progress Bar
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Text(
                                                  '$status ($percentage%)',
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.bold,
                                                    color: skillProvider.getStatusColor(status),
                                                  ),
                                                ),
                                                Text(
                                                  s.estimatedLearningTime,
                                                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            ClipRRect(
                                              borderRadius: BorderRadius.circular(AppRadius.pill),
                                              child: LinearProgressIndicator(
                                                value: progress,
                                                minHeight: 4,
                                                backgroundColor: Colors.black12,
                                                valueColor: AlwaysStoppedAnimation<Color>(
                                                  status == 'Completed' ? Colors.green : AppColors.primaryBlue,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      ElevatedButton(
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(builder: (_) => SkillDetailScreen(skill: s)),
                                          );
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.primaryBlue,
                                          foregroundColor: Colors.white,
                                          visualDensity: VisualDensity.compact,
                                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                        ),
                                        child: const Text('Learn Skill', style: TextStyle(fontSize: 11)),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),

          // VIEW 2: VISUAL LEARNING PATHS (DEPENDENCY CHAINS)
          ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: dependencyPaths.length,
            itemBuilder: (context, index) {
              final path = dependencyPaths[index];
              return Card(
                margin: const EdgeInsets.only(bottom: AppSpacing.lg),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.accentViolet.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(AppRadius.pill),
                            ),
                            child: Text(path.domain, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.accentViolet)),
                          ),
                          const Spacer(),
                          const Icon(Icons.arrow_forward_rounded, size: 16, color: AppColors.primaryBlue),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(path.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 4),
                      Text(path.description, style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary, height: 1.4)),
                      const SizedBox(height: 12),
                      const Text('Target Career Outcome:', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey)),
                      Text(path.targetCareer, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
                      const SizedBox(height: 14),
                      // Ordered Skill Chain
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          for (int i = 0; i < path.skillIds.length; i++) ...[
                            Builder(builder: (ctx) {
                              final sk = SkillService.getSkillById(path.skillIds[i]);
                              final label = sk != null ? sk.name : path.skillIds[i];
                              return ActionChip(
                                avatar: const Icon(Icons.check_circle_outline_rounded, size: 14),
                                label: Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                                onPressed: sk != null
                                    ? () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(builder: (_) => SkillDetailScreen(skill: sk)),
                                        );
                                      }
                                    : null,
                              );
                            }),
                            if (i < path.skillIds.length - 1)
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 4.0),
                                child: Icon(Icons.arrow_right_alt_rounded, size: 18, color: Colors.grey),
                              ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
