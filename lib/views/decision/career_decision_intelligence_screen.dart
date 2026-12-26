import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/career_decision_model.dart';
import '../../services/career_decision_service.dart';
import '../../providers/user_provider.dart';
import '../../providers/career_os_provider.dart';
import '../../providers/project_provider.dart';
import 'career_decision_detail_screen.dart';

class CareerDecisionIntelligenceScreen extends StatefulWidget {
  const CareerDecisionIntelligenceScreen({super.key});

  @override
  State<CareerDecisionIntelligenceScreen> createState() => _CareerDecisionIntelligenceScreenState();
}

class _CareerDecisionIntelligenceScreenState extends State<CareerDecisionIntelligenceScreen> {
  final List<String> _selectedDomains = [];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = context.watch<UserProvider>().userProfile;
    final careerOsProvider = context.watch<CareerOSProvider>();
    final projectProvider = context.watch<ProjectProvider>();

    final completedSkills = careerOsProvider.completedSkills.toSet();

    final results = CareerDecisionService.analyzeCareerFit(
      branch: user.branch.isNotEmpty ? user.branch : 'CSE',
      selectedDomains: _selectedDomains,
      completedSkillIds: completedSkills,
      portfolio: projectProvider.portfolio,
    );

    final domains = ['Software', 'Data', 'AI', 'Cloud', 'Cybersecurity', 'Hardware', 'Design'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Career Decision Intelligence'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. HERO HEADER CARD
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? [const Color(0xFF0F172A), const Color(0xFF1E293B)]
                        : [const Color(0xFFEFF6FF), const Color(0xFFDBEAFE)],
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(color: AppColors.primaryBlue, borderRadius: BorderRadius.circular(4)),
                          child: const Text('PATH EXPLORATION', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                        const Spacer(),
                        Chip(
                          visualDensity: VisualDensity.compact,
                          backgroundColor: AppColors.accentTeal.withValues(alpha: 0.15),
                          label: Text(user.branch.isNotEmpty ? user.branch : 'CSE', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppColors.accentTeal)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    const Text('Explore Career Paths Based On Your Real Evidence', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),

                    const Text(
                      'No personality matching or arbitrary scoring. Discover which career paths match your recorded ENGIGUIDE preparation signals.',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // 2. DOMAIN INTEREST FILTER BAR
              const Text('EXPLORE DOMAINS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: domains.map((d) {
                    final isSelected = _selectedDomains.contains(d);
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: FilterChip(
                        selected: isSelected,
                        label: Text(d, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: isSelected ? Colors.white : AppColors.primaryBlue)),
                        selectedColor: AppColors.primaryBlue,
                        onSelected: (val) {
                          setState(() {
                            if (val) {
                              _selectedDomains.add(d);
                            } else {
                              _selectedDomains.remove(d);
                            }
                          });
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // 3. CAREER PATH CARDS
              const Text('CAREER PATH ALIGNMENTS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
              const SizedBox(height: 8),

              ...results.map((r) => _buildCareerCard(context, r, isDark)),

              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCareerCard(BuildContext context, CareerDecisionResult result, bool isDark) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(result.careerName, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: _getLabelColor(result.alignmentLabel).withValues(alpha: 0.15), borderRadius: BorderRadius.circular(4)),
                  child: Text(result.alignmentLabel, style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: _getLabelColor(result.alignmentLabel))),
                ),
              ],
            ),
            const SizedBox(height: 4),

            Text(result.category, style: const TextStyle(fontSize: 10, color: Colors.grey)),
            const SizedBox(height: 10),

            Row(
              children: [
                Text('${result.alignmentPercentage}% Recorded Signal Alignment', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
                const Spacer(),
                Text('${result.matchingSkills.length} Matching / ${result.missingSkills.length} Missing', style: const TextStyle(fontSize: 9, color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 6),

            LinearProgressIndicator(
              value: result.alignmentPercentage / 100.0,
              backgroundColor: Colors.grey.withValues(alpha: 0.2),
              color: AppColors.primaryBlue,
              minHeight: 4,
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                OutlinedButton(
                  style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => CareerDecisionDetailScreen(result: result)),
                    );
                  },
                  child: const Text('WHY THIS PATH?', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                ),
                const Spacer(),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                    visualDensity: VisualDensity.compact,
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => CareerDecisionDetailScreen(result: result)),
                    );
                  },
                  child: const Text('EXPLORE PATH', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getLabelColor(String label) {
    switch (label) {
      case 'STRONG CURRENT ALIGNMENT':
        return Colors.green;
      case 'MODERATE CURRENT ALIGNMENT':
        return AppColors.primaryBlue;
      default:
        return Colors.grey;
    }
  }
}
