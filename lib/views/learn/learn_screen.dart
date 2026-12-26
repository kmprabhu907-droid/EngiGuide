import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../providers/learning_provider.dart';
import '../../widgets/animated_press_card.dart';
import '../../widgets/empty_state_widget.dart';
import 'subject_detail_screen.dart';

class LearnScreen extends StatefulWidget {
  const LearnScreen({super.key});

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen> {
  String _selectedCategory = 'All';
  String _searchQuery = '';

  final List<String> _categories = [
    'All',
    'CSE',
    'Data Science',
    'AI/ML',
    'ECE',
    'EEE',
    'Mechanical',
    'Civil',
    'ISE',
  ];

  @override
  Widget build(BuildContext context) {
    final learning = context.watch<LearningProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final filteredSubjects = learning.subjects.where((sub) {
      final matchesCat = _selectedCategory == 'All' ||
          sub.branch.toLowerCase().contains(_selectedCategory.toLowerCase()) ||
          (_selectedCategory == 'CSE' && sub.branch.toLowerCase().contains('computer')) ||
          (_selectedCategory == 'AI/ML' && sub.name.toLowerCase().contains('ai'));

      final matchesQuery = _searchQuery.isEmpty ||
          sub.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          sub.code.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          sub.topics.any((t) => t.title.toLowerCase().contains(_searchQuery.toLowerCase()));

      return matchesCat && matchesQuery;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Learning Hub'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Rounded Modern Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
              child: TextField(
                onChanged: (val) => setState(() => _searchQuery = val.trim()),
                decoration: InputDecoration(
                  hintText: 'Search subjects, topics, or course codes...',
                  prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primaryBlue),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => setState(() => _searchQuery = ''),
                        )
                      : null,
                  filled: true,
                  fillColor: isDark ? AppColors.darkSurface : Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    borderSide: BorderSide(color: isDark ? AppColors.darkSurfaceBorder : AppColors.lightSurfaceBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    borderSide: BorderSide(color: isDark ? AppColors.darkSurfaceBorder : AppColors.lightSurfaceBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    borderSide: const BorderSide(color: AppColors.primaryBlue, width: 2),
                  ),
                ),
              ),
            ),

            // Horizontal Category Chips Bar
            SizedBox(
              height: 46,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 4),
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final isSelected = cat == _selectedCategory;

                  return Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: ChoiceChip(
                      label: Text(cat),
                      selected: isSelected,
                      selectedColor: AppColors.primaryBlue,
                      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        fontSize: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        side: BorderSide(
                          color: isSelected
                              ? AppColors.primaryBlue
                              : (isDark ? AppColors.darkSurfaceBorder : AppColors.lightSurfaceBorder),
                        ),
                      ),
                      onSelected: (sel) {
                        if (sel) setState(() => _selectedCategory = cat);
                      },
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.sm),

            // Course List Viewport
            Expanded(
              child: filteredSubjects.isEmpty
                  ? EmptyStateWidget(
                      icon: Icons.menu_book_outlined,
                      title: 'No Subjects Found',
                      description: 'No engineering subjects match your search keyword or selected department filter.',
                      actionLabel: 'Reset Filters',
                      onActionPressed: () {
                        setState(() {
                          _selectedCategory = 'All';
                          _searchQuery = '';
                        });
                      },
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      physics: const BouncingScrollPhysics(),
                      itemCount: filteredSubjects.length,
                      itemBuilder: (context, index) {
                        final subject = filteredSubjects[index];
                        final completedCount = subject.topics.where((t) => t.isCompleted).length;
                        final progress = subject.topics.isNotEmpty ? completedCount / subject.topics.length : 0.0;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.md),
                          child: AnimatedPressCard(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => SubjectDetailScreen(subject: subject),
                                ),
                              );
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(AppSpacing.md),
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryBlue.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(AppRadius.md),
                                      ),
                                      child: const Icon(Icons.auto_stories_rounded, color: AppColors.primaryBlue, size: 24),
                                    ),
                                    const SizedBox(width: AppSpacing.md),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  subject.name,
                                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: -0.2),
                                                ),
                                              ),
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: AppColors.primaryBlue.withValues(alpha: 0.1),
                                                  borderRadius: BorderRadius.circular(AppRadius.sm),
                                                ),
                                                child: Text(
                                                  subject.code,
                                                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${subject.branch} • Sem ${subject.semester}',
                                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.md),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${subject.topics.length} Topics • $completedCount Completed',
                                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey),
                                    ),
                                    Text(
                                      '${(progress * 100).toInt()}%',
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(AppRadius.pill),
                                  child: LinearProgressIndicator(
                                    value: progress,
                                    minHeight: 6,
                                    backgroundColor: Colors.black12,
                                    valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryBlue),
                                  ),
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
      ),
    );
  }
}
