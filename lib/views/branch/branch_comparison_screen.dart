import 'package:flutter/material.dart';
import '../../app/app_theme.dart';
import '../../models/branch_model.dart';
import '../../services/branch_service.dart';
import 'branch_detail_screen.dart';

class BranchComparisonScreen extends StatefulWidget {
  final List<String>? initialBranchIds;

  const BranchComparisonScreen({super.key, this.initialBranchIds});

  @override
  State<BranchComparisonScreen> createState() => _BranchComparisonScreenState();
}

class _BranchComparisonScreenState extends State<BranchComparisonScreen> {
  final List<BranchModel> _selectedBranches = [];

  @override
  void initState() {
    super.initState();
    final ids = widget.initialBranchIds ?? ['cse', 'ece', 'aiml'];
    for (final id in ids) {
      final b = BranchService.getBranchById(id);
      if (b != null && !_selectedBranches.contains(b) && _selectedBranches.length < 3) {
        _selectedBranches.add(b);
      }
    }
    if (_selectedBranches.isEmpty) {
      final all = BranchService.getAllBranches();
      if (all.isNotEmpty) _selectedBranches.add(all[0]);
      if (all.length > 1) _selectedBranches.add(all[1]);
    }
  }

  void _addOrSwapBranch(int slotIndex) {
    final allBranches = BranchService.getAllBranches();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.card)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder: (_, scrollController) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    children: [
                      const Text(
                        'Select Branch to Compare',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    itemCount: allBranches.length,
                    itemBuilder: (context, index) {
                      final b = allBranches[index];
                      final isAlreadySelected = _selectedBranches.any((sb) => sb.id == b.id);

                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primaryBlue.withValues(alpha: 0.15),
                          child: Text(
                            b.shortName.length > 3 ? b.shortName.substring(0, 3) : b.shortName,
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
                          ),
                        ),
                        title: Text(b.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                        subtitle: Text('${b.category} • ${b.difficultyLevel}', style: const TextStyle(fontSize: 12)),
                        trailing: isAlreadySelected
                            ? const Icon(Icons.check_circle_rounded, color: AppColors.statusSuccess)
                            : const Icon(Icons.add_circle_outline_rounded),
                        onTap: () {
                          setState(() {
                            if (slotIndex < _selectedBranches.length) {
                              _selectedBranches[slotIndex] = b;
                            } else if (_selectedBranches.length < 3) {
                              _selectedBranches.add(b);
                            }
                          });
                          Navigator.pop(ctx);
                        },
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _removeBranch(int index) {
    if (_selectedBranches.length > 1) {
      setState(() {
        _selectedBranches.removeAt(index);
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('At least 1 branch must remain selected for comparison.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Compare Branches', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          if (_selectedBranches.length < 3)
            TextButton.icon(
              onPressed: () => _addOrSwapBranch(_selectedBranches.length),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add Branch'),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Branch Selection Chips Header
            Row(
              children: List.generate(3, (index) {
                if (index < _selectedBranches.length) {
                  final b = _selectedBranches[index];
                  return Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.3)),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                b.shortName,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primaryBlue),
                              ),
                              InkWell(
                                onTap: () => _removeBranch(index),
                                child: const Icon(Icons.close_rounded, size: 14, color: AppColors.dangerRed),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          InkWell(
                            onTap: () => _addOrSwapBranch(index),
                            child: const Text(
                              'Change',
                              style: TextStyle(fontSize: 10, decoration: TextDecoration.underline, color: AppColors.accentViolet),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                } else {
                  return Expanded(
                    child: InkWell(
                      onTap: () => _addOrSwapBranch(index),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkSurfaceBorder : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(color: Colors.grey.shade400, style: BorderStyle.solid),
                        ),
                        child: const Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_circle_outline_rounded, size: 14),
                              SizedBox(width: 4),
                              Text('Add', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }
              }),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Comparison Metrics
            _buildComparisonCard('Full Name', _selectedBranches.map((b) => b.name).toList(), isDark),
            _buildComparisonCard('Category', _selectedBranches.map((b) => b.category).toList(), isDark),
            _buildComparisonCard('Difficulty Level', _selectedBranches.map((b) => b.difficultyLevel).toList(), isDark),
            _buildComparisonCard('Programming Intensity', _selectedBranches.map((b) => b.codingRequirement).toList(), isDark),
            _buildComparisonCard('Mathematics Level', _selectedBranches.map((b) => b.mathRequirement).toList(), isDark),
            _buildComparisonCard(
              'What You Study',
              _selectedBranches.map((b) => b.whatYouStudy.take(3).map((w) => '• $w').join('\n')).toList(),
              isDark,
            ),
            _buildComparisonCard(
              'Core Subjects',
              _selectedBranches.map((b) => b.coreSubjects.take(4).join(', ')).toList(),
              isDark,
            ),
            _buildComparisonCard(
              'Languages & Tools',
              _selectedBranches.map((b) => [...b.programmingLanguages.take(3), ...b.softwareTools.take(3)].join(', ')).toList(),
              isDark,
            ),
            _buildComparisonCard(
              'Career Domains',
              _selectedBranches.map((b) => b.careerDomains.take(3).join('\n• ')).toList(),
              isDark,
            ),
            _buildComparisonCard(
              'Top Job Roles',
              _selectedBranches.map((b) => b.jobRoles.take(3).join('\n• ')).toList(),
              isDark,
            ),
            _buildComparisonCard(
              'Salary Outlook (Qualitative)',
              _selectedBranches.map((b) => b.salaryRange).toList(),
              isDark,
            ),
            _buildComparisonCard(
              'Higher Studies',
              _selectedBranches.map((b) => b.higherStudyOptions.take(2).join('\n• ')).toList(),
              isDark,
            ),

            const SizedBox(height: AppSpacing.lg),
            // Actions to view full details
            const Text('Explore in Depth:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: 8,
              children: _selectedBranches.map((b) {
                return ActionChip(
                  avatar: const Icon(Icons.arrow_forward_rounded, size: 16),
                  label: Text('Explore ${b.shortName}'),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => BranchDetailScreen(branch: b)),
                    );
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }

  Widget _buildComparisonCard(String title, List<String> values, bool isDark) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primaryBlue),
            ),
            const Divider(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: values.map((val) {
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: Text(
                      val,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.4,
                        color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
