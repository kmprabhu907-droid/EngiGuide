import 'package:flutter/material.dart';
import '../../app/app_theme.dart';
import '../../models/career_model.dart';
import '../../services/career_service.dart';
import 'career_detail_screen.dart';

class CareerComparisonScreen extends StatefulWidget {
  final List<String>? initialCareerIds;

  const CareerComparisonScreen({super.key, this.initialCareerIds});

  @override
  State<CareerComparisonScreen> createState() => _CareerComparisonScreenState();
}

class _CareerComparisonScreenState extends State<CareerComparisonScreen> {
  final List<CareerModel> _selectedCareers = [];

  @override
  void initState() {
    super.initState();
    if (widget.initialCareerIds != null && widget.initialCareerIds!.isNotEmpty) {
      for (final id in widget.initialCareerIds!.take(3)) {
        final c = CareerService.getCareerById(id);
        if (c != null) _selectedCareers.add(c);
      }
    }

    // Default to at least 2 careers if empty
    if (_selectedCareers.isEmpty) {
      final ds = CareerService.getCareerById('data_scientist');
      final ml = CareerService.getCareerById('machine_learning_engineer');
      if (ds != null) _selectedCareers.add(ds);
      if (ml != null) _selectedCareers.add(ml);
    }
  }

  void _showAddCareerModal() {
    final all = CareerService.getAllCareers();

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.card)),
      ),
      builder: (ctx) {
        return ListView.builder(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: all.length,
          itemBuilder: (context, index) {
            final c = all[index];
            final isAlreadySelected = _selectedCareers.any((sc) => sc.id == c.id);

            return ListTile(
              title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(c.category),
              trailing: isAlreadySelected
                  ? const Icon(Icons.check_rounded, color: Colors.green)
                  : const Icon(Icons.add_circle_outline_rounded, color: AppColors.primaryBlue),
              enabled: !isAlreadySelected && _selectedCareers.length < 3,
              onTap: () {
                Navigator.pop(ctx);
                setState(() {
                  _selectedCareers.add(c);
                });
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Compare Careers'),
        actions: [
          if (_selectedCareers.length < 3)
            IconButton(
              icon: const Icon(Icons.add_circle_outline_rounded),
              tooltip: 'Add Career to Compare',
              onPressed: _showAddCareerModal,
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header description
              Text(
                'Comparing ${_selectedCareers.length} Careers side-by-side',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                'Compare technical focus, mathematics, programming languages, and industry tool requirements.',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Horizontal comparison table
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: _selectedCareers.map((c) {
                    return _buildComparisonColumn(context, c, isDark);
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildComparisonColumn(BuildContext context, CareerModel c, bool isDark) {
    const double colWidth = 260.0;

    return Container(
      width: colWidth,
      margin: const EdgeInsets.only(right: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: isDark ? AppColors.darkDivider : AppColors.lightDivider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with remove button
          Row(
            children: [
              Expanded(
                child: Text(
                  c.name,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              if (_selectedCareers.length > 1)
                IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18),
                  tooltip: 'Remove',
                  onPressed: () {
                    setState(() {
                      _selectedCareers.removeWhere((item) => item.id == c.id);
                    });
                  },
                ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              c.category,
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
            ),
          ),
          const SizedBox(height: 12),

          // Primary Focus
          _buildCompareSection('Primary Focus', c.description, isDark),

          // Required Skills
          _buildCompareSection(
            'Core Skills',
            c.requiredSkills.join(', '),
            isDark,
          ),

          // Programming
          _buildCompareSection(
            'Programming Languages',
            c.programmingLanguages.join(', '),
            isDark,
          ),

          // Tools
          _buildCompareSection(
            'Tools & Platforms',
            c.tools.join(', '),
            isDark,
          ),

          // Mathematics
          _buildCompareSection(
            'Mathematics / Problem Solving',
            c.mathStatisticsRequirements,
            isDark,
          ),

          // Typical Projects
          _buildCompareSection(
            'Typical Projects',
            c.recommendedProjects.take(2).join('\n• '),
            isDark,
            isList: true,
          ),

          // Related Domains
          _buildCompareSection(
            'Technology Domains',
            c.relatedDomains.map((d) => d.replaceAll('_', ' ').toUpperCase()).join(', '),
            isDark,
          ),

          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
                visualDensity: VisualDensity.compact,
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => CareerDetailScreen(career: c)),
                );
              },
              child: const Text('View Career Details', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompareSection(String title, String content, bool isDark, {bool isList = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
          ),
          const SizedBox(height: 3),
          Text(
            isList ? '• $content' : content,
            style: TextStyle(
              fontSize: 12,
              height: 1.35,
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
