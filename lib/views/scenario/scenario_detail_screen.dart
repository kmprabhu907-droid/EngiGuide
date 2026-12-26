import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../services/career_scenario_service.dart';
import '../../providers/career_os_provider.dart';

class ScenarioDetailScreen extends StatelessWidget {
  final ScenarioAnalysisResult analysis;

  const ScenarioDetailScreen({
    super.key,
    required this.analysis,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final careerOsProvider = context.watch<CareerOSProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(analysis.scenario.name),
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
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(color: AppColors.primaryBlue, borderRadius: BorderRadius.circular(4)),
                          child: const Text('HYPOTHETICAL SIMULATION', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                        const Spacer(),
                        Chip(
                          backgroundColor: Colors.green.withValues(alpha: 0.15),
                          label: Text('${analysis.preparationCoveragePercentage}% Coverage', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.green)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    Text(analysis.scenario.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),

                    Text('Base Goal: ${analysis.baseCareerName} • Target Goal: ${analysis.targetCareerName}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // 2. RETAINED SKILLS
              const Text('SKILLS YOU ALREADY HAVE (TRANSFERABLE)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
              const SizedBox(height: 8),
              if (analysis.retainedSkills.isEmpty)
                const Text('No retained skills recorded yet.', style: TextStyle(fontSize: 11, color: Colors.grey))
              else
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: analysis.retainedSkills
                      .map((s) => Chip(
                            backgroundColor: Colors.green.withValues(alpha: 0.15),
                            label: Text('✓ $s', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.green)),
                          ))
                      .toList(),
                ),

              const SizedBox(height: AppSpacing.lg),

              // 3. NEW REQUIRED SKILLS
              const Text('NEW SKILLS REQUIRED FOR TARGET', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
              const SizedBox(height: 8),
              if (analysis.newRequiredSkills.isEmpty)
                const Text('All core required skills are completed!', style: TextStyle(fontSize: 11, color: Colors.green))
              else
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: analysis.newRequiredSkills
                      .map((s) => Chip(
                            backgroundColor: Colors.orange.withValues(alpha: 0.15),
                            label: Text('⚠ $s', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.orange)),
                          ))
                      .toList(),
                ),

              const SizedBox(height: AppSpacing.lg),

              // 4. RECOMMENDED NEW PROJECTS
              const Text('RECOMMENDED TARGET PROJECTS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
              const SizedBox(height: 8),
              ...analysis.newRecommendedProjects.map((p) => Card(
                    margin: const EdgeInsets.only(bottom: 6),
                    child: ListTile(
                      dense: true,
                      leading: const Icon(Icons.construction_rounded, size: 16, color: AppColors.primaryBlue),
                      title: Text(p, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      subtitle: const Text('Target career practical project recommendation', style: TextStyle(fontSize: 9, color: Colors.grey)),
                    ),
                  )),

              const SizedBox(height: AppSpacing.xl),

              // 5. APPLY CAREER CHANGE BUTTON
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(46),
                ),
                icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                label: const Text('APPLY CAREER CHANGE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                onPressed: () {
                  _showApplyConfirmationModal(context, careerOsProvider);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showApplyConfirmationModal(BuildContext context, CareerOSProvider careerOsProvider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Apply Career Change?'),
        content: const Text(
          'This changes your primary career goal. Your existing completed learning, projects, and evidence will remain 100% intact.',
          style: TextStyle(fontSize: 11),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryBlue, foregroundColor: Colors.white),
            onPressed: () {
              careerOsProvider.setPrimaryCareer(analysis.scenario.targetCareerId);
              Navigator.pop(ctx);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Primary career updated to ${analysis.targetCareerName}')),
              );
            },
            child: const Text('CONFIRM & APPLY'),
          ),
        ],
      ),
    );
  }
}
