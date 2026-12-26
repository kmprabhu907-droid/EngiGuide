import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/learning_resource_model.dart';
import '../../providers/user_provider.dart';
import '../../services/resource_service.dart';
import '../../services/url_launcher_service.dart';

class LearningResourcesScreen extends StatefulWidget {
  final String? initialSkillId;

  const LearningResourcesScreen({super.key, this.initialSkillId});

  @override
  State<LearningResourcesScreen> createState() => _LearningResourcesScreenState();
}

class _LearningResourcesScreenState extends State<LearningResourcesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedType = 'All';
  String _selectedCategory = 'All';
  String _selectedDifficulty = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final userProvider = context.watch<UserProvider>();
    final bookmarkedIds = userProvider.userProfile.bookmarks;

    final resources = ResourceService.filterResources(
      query: _searchQuery,
      category: _selectedCategory,
      typeLabel: _selectedType,
      difficulty: _selectedDifficulty,
      skillId: widget.initialSkillId,
    );

    final resourceTypes = ResourceService.getResourceTypes();
    final categories = ResourceService.getCategories();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Verified Learning Resources', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // 1. Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.xs),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                hintText: 'Search Python, React, LeetCode, MIT OCW...',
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

          // 2. Resource Type Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 4),
            child: Row(
              children: resourceTypes.map((type) {
                final isSel = _selectedType == type;
                return Padding(
                  padding: const EdgeInsets.only(right: 6.0),
                  child: FilterChip(
                    label: Text(type, style: const TextStyle(fontSize: 11)),
                    selected: isSel,
                    onSelected: (selected) {
                      setState(() => _selectedType = type);
                    },
                    selectedColor: AppColors.primaryBlue.withValues(alpha: 0.18),
                    checkmarkColor: AppColors.primaryBlue,
                    visualDensity: VisualDensity.compact,
                  ),
                );
              }).toList(),
            ),
          ),

          // 3. Category & Count Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 2),
            child: Row(
              children: [
                Text(
                  '${resources.length} Resources',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
                ),
                const Spacer(),
                // Category Filter Dropdown
                DropdownButton<String>(
                  value: _selectedCategory,
                  underline: const SizedBox.shrink(),
                  icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                  ),
                  items: categories.map((cat) {
                    return DropdownMenuItem<String>(
                      value: cat,
                      child: Text(cat, overflow: TextOverflow.ellipsis),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedCategory = val);
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 4),

          // 4. Resource Cards List
          Expanded(
            child: resources.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.search_off_rounded, size: 48, color: Colors.grey),
                        const SizedBox(height: 8),
                        const Text('No verified resources found matching your criteria.'),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _selectedType = 'All';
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
                    itemCount: resources.length,
                    itemBuilder: (context, index) {
                      final r = resources[index];
                      final isBookmarked = bookmarkedIds.contains(r.id);
                      final isActionable = r.isActionable;
                      final isYT = r.type == ResourceType.youtube;

                      return Card(
                        margin: const EdgeInsets.only(bottom: AppSpacing.md),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Top Row: Type, Provider Badge, Bookmark
                              Row(
                                children: [
                                  _buildTypeIcon(r.type),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          r.provider,
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                        ),
                                        Text(
                                          '${r.typeLabel} • ${r.difficulty}',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (r.isVerified)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.green.withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(AppRadius.pill),
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.verified_rounded, color: Colors.green, size: 12),
                                          SizedBox(width: 3),
                                          Text('Verified', style: TextStyle(fontSize: 10, color: Colors.green, fontWeight: FontWeight.bold)),
                                        ],
                                      ),
                                    )
                                  else
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.orange.withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(AppRadius.pill),
                                      ),
                                      child: const Text('Unconfigured', style: TextStyle(fontSize: 10, color: Colors.orange, fontWeight: FontWeight.bold)),
                                    ),
                                  const SizedBox(width: 4),
                                  IconButton(
                                    icon: Icon(
                                      isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                                      color: isBookmarked ? AppColors.accentAmber : Colors.grey,
                                      size: 22,
                                    ),
                                    tooltip: isBookmarked ? 'Remove Bookmark' : 'Save Resource',
                                    onPressed: () {
                                      userProvider.toggleBookmark(r.id);
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),

                              // Title & Description
                              Text(
                                r.title,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                r.description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  height: 1.4,
                                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                ),
                              ),
                              const SizedBox(height: 12),

                              // Bottom Row: Duration & Action Button
                              Row(
                                children: [
                                  Icon(Icons.schedule_rounded, size: 14, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                                  const SizedBox(width: 4),
                                  Text(
                                    r.duration,
                                    style: TextStyle(fontSize: 11, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                                  ),
                                  const Spacer(),
                                  if (isActionable)
                                    ElevatedButton.icon(
                                      onPressed: () {
                                        UrlLauncherService.launchResource(
                                          context,
                                          r.url,
                                          resourceTitle: r.title,
                                          resourceId: r.id,
                                          userId: userProvider.userProfile.uid,
                                        );
                                      },
                                      icon: Icon(
                                        isYT ? Icons.play_arrow_rounded : Icons.open_in_new_rounded,
                                        size: 16,
                                      ),
                                      label: Text(
                                        isYT ? 'Watch on YouTube' : 'Open Resource',
                                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                      ),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: isYT ? Colors.red.shade700 : AppColors.primaryBlue,
                                        foregroundColor: Colors.white,
                                        visualDensity: VisualDensity.compact,
                                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                      ),
                                    )
                                  else
                                    OutlinedButton.icon(
                                      onPressed: null, // Disabled when unconfigured
                                      icon: const Icon(Icons.build_circle_outlined, size: 14),
                                      label: const Text('Needs Configuration', style: TextStyle(fontSize: 11)),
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
    );
  }

  Widget _buildTypeIcon(ResourceType type) {
    Color bg;
    IconData icon;
    Color iconColor;

    switch (type) {
      case ResourceType.youtube:
        bg = Colors.red.withValues(alpha: 0.15);
        icon = Icons.smart_display_rounded;
        iconColor = Colors.red;
        break;
      case ResourceType.documentation:
        bg = AppColors.primaryBlue.withValues(alpha: 0.15);
        icon = Icons.menu_book_rounded;
        iconColor = AppColors.primaryBlue;
        break;
      case ResourceType.practice:
        bg = Colors.amber.withValues(alpha: 0.15);
        icon = Icons.code_rounded;
        iconColor = Colors.amber.shade800;
        break;
      case ResourceType.github:
        bg = Colors.purple.withValues(alpha: 0.15);
        icon = Icons.terminal_rounded;
        iconColor = Colors.purple;
        break;
      case ResourceType.course:
        bg = Colors.green.withValues(alpha: 0.15);
        icon = Icons.school_rounded;
        iconColor = Colors.green;
        break;
      default:
        bg = Colors.teal.withValues(alpha: 0.15);
        icon = Icons.public_rounded;
        iconColor = Colors.teal;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: Icon(icon, color: iconColor, size: 20),
    );
  }
}
