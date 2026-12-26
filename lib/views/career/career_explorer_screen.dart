import 'package:flutter/material.dart';
import '../../app/app_theme.dart';
import '../../models/career_model.dart';
import '../../services/career_service.dart';
import 'career_detail_screen.dart';
import 'career_comparison_screen.dart';

class CareerExplorerScreen extends StatefulWidget {
  final String? initialCategory;
  final String? initialBranch;

  const CareerExplorerScreen({
    super.key,
    this.initialCategory,
    this.initialBranch,
  });

  @override
  State<CareerExplorerScreen> createState() => _CareerExplorerScreenState();
}

class _CareerExplorerScreenState extends State<CareerExplorerScreen> {
  final TextEditingController _searchController = TextEditingController();
  late String _selectedCategory;
  String _selectedBranch = 'All';
  final Set<String> _selectedForComparison = {};

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory ?? 'All';
    _selectedBranch = widget.initialBranch ?? 'All';
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final categories = CareerService.getCareerCategories();

    final filtered = CareerService.filterCareers(
      category: _selectedCategory,
      branch: _selectedBranch,
      query: _searchController.text,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore Careers'),
        actions: [
          if (_selectedForComparison.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: ActionChip(
                backgroundColor: AppColors.accentTeal.withValues(alpha: 0.2),
                avatar: CircleAvatar(
                  backgroundColor: AppColors.accentTeal,
                  radius: 10,
                  child: Text(
                    '${_selectedForComparison.length}',
                    style: const TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
                label: const Text('Compare', style: TextStyle(fontWeight: FontWeight.bold)),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CareerComparisonScreen(initialCareerIds: _selectedForComparison.toList()),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // 1. SEARCH INPUT
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, 0),
              child: TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search careers, skills, domains...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: isDark ? AppColors.darkSurface : Colors.grey[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.input),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            // 2. CATEGORY HORIZONTAL FILTER LIST
            SizedBox(
              height: 48,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 6),
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cat = categories[index];
                  final isSelected = _selectedCategory == cat;

                  return ChoiceChip(
                    label: Text(cat, style: const TextStyle(fontSize: 12)),
                    selected: isSelected,
                    onSelected: (val) {
                      if (val) {
                        setState(() {
                          _selectedCategory = cat;
                        });
                      }
                    },
                  );
                },
              ),
            ),

            // 3. RESULTS SUMMARY
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 4),
              child: Row(
                children: [
                  Text(
                    '${filtered.length} careers found',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    ),
                  ),
                  const Spacer(),
                  if (_selectedForComparison.isNotEmpty)
                    Text(
                      '${_selectedForComparison.length}/3 selected to compare',
                      style: const TextStyle(fontSize: 11, color: AppColors.accentTeal, fontWeight: FontWeight.bold),
                    ),
                ],
              ),
            ),

            // 4. CAREER CARDS
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Text(
                        'No careers match your search criteria.',
                        style: TextStyle(color: Colors.grey[500]),
                      ),
                    )
                  : ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.all(AppSpacing.md),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final c = filtered[index];
                        final isComparing = _selectedForComparison.contains(c.id);

                        return _buildCareerCard(context, c, isComparing, isDark);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCareerCard(BuildContext context, CareerModel c, bool isComparing, bool isDark) {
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
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    c.category,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  c.salaryRange,
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey[600]),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              c.name,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              c.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
            ),
            const SizedBox(height: 10),
            // Top Skills
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: c.requiredSkills.take(3).map((s) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(s, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600)),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                // Compare toggle button
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    side: BorderSide(
                      color: isComparing ? AppColors.accentTeal : Colors.grey[400]!,
                    ),
                    backgroundColor: isComparing ? AppColors.accentTeal.withValues(alpha: 0.1) : null,
                  ),
                  onPressed: () {
                    setState(() {
                      if (isComparing) {
                        _selectedForComparison.remove(c.id);
                      } else {
                        if (_selectedForComparison.length >= 3) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('You can compare up to 3 careers at once.')),
                          );
                        } else {
                          _selectedForComparison.add(c.id);
                        }
                      }
                    });
                  },
                  icon: Icon(
                    isComparing ? Icons.check_circle_rounded : Icons.add_circle_outline_rounded,
                    size: 14,
                    color: isComparing ? AppColors.accentTeal : null,
                  ),
                  label: Text(
                    isComparing ? 'Comparing' : 'Compare',
                    style: TextStyle(
                      fontSize: 11,
                      color: isComparing ? AppColors.accentTeal : null,
                    ),
                  ),
                ),
                const Spacer(),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => CareerDetailScreen(career: c)),
                    );
                  },
                  child: const Text('Explore Career', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
