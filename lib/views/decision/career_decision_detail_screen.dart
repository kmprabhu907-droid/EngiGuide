import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/career_decision_model.dart';
import '../../providers/career_os_provider.dart';

class CareerDecisionDetailScreen extends StatelessWidget {
  final CareerDecisionResult result;

  const CareerDecisionDetailScreen({
    super.key,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final careerOsProvider = context.watch<CareerOSProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(result.careerName),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. HERO HEADER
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
                    Text(result.careerName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(result.category, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Chip(
                          backgroundColor: AppColors.primaryBlue.withValues(alpha: 0.15),
                          label: Text('${result.alignmentPercentage}% Alignment', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
                        ),
                        const SizedBox(width: 8),
                        Chip(
                          backgroundColor: Colors.green.withValues(alpha: 0.15),
                          label: Text(result.alignmentLabel, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.green)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // 2. WHY THIS PATH?
              const Text('WHY THIS PATH?', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
              const SizedBox(height: 8),
              ...result.reasons.map((r) => Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: (r.isPositive ? Colors.green : Colors.orange).withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(AppRadius.card),
                    ),
                    child: Row(
                      children: [
                        Icon(r.isPositive ? Icons.check_circle_rounded : Icons.info_outline_rounded, size: 16, color: r.isPositive ? Colors.green : Colors.orange),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(r.title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                              Text(r.detail, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )),

              const SizedBox(height: AppSpacing.lg),

              // 3. WHAT YOU ALREADY HAVE
              const Text('WHAT YOU ALREADY HAVE', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
              const SizedBox(height: 8),
              if (result.matchingSkills.isEmpty)
                const Text('No matching core skills recorded yet.', style: TextStyle(fontSize: 11, color: Colors.grey))
              else
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: result.matchingSkills
                      .map((s) => Chip(
                            backgroundColor: Colors.green.withValues(alpha: 0.15),
                            label: Text('✓ $s', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.green)),
                          ))
                      .toList(),
                ),

              const SizedBox(height: AppSpacing.lg),

              // 4. WHAT YOU NEED NEXT
              const Text('WHAT YOU NEED NEXT', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
              const SizedBox(height: 8),
              if (result.missingSkills.isEmpty)
                const Text('All core required skills are completed!', style: TextStyle(fontSize: 11, color: Colors.green))
              else
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: result.missingSkills
                      .map((s) => Chip(
                            backgroundColor: Colors.orange.withValues(alpha: 0.15),
                            label: Text('⚠ $s', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.orange)),
                          ))
                      .toList(),
                ),

              const SizedBox(height: AppSpacing.xl),

              // 5. SET AS PRIMARY GOAL BUTTON
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(46),
                ),
                icon: const Icon(Icons.flag_rounded, size: 18),
                label: const Text('SET AS PRIMARY CAREER GOAL', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                onPressed: () {
                  _showConfirmationModal(context, careerOsProvider);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showConfirmationModal(BuildContext context, CareerOSProvider careerOsProvider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Set Primary Career Goal?'),
        content: const Text(
          'Your existing learning, projects, and evidence will remain intact. ENGIGUIDE will recalculate your career recommendations for this goal.',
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
              careerOsProvider.setPrimaryCareer(result.careerId);
              Navigator.pop(ctx);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Primary career set to ${result.careerName}')),
              );
            },
            child: const Text('CONFIRM'),
          ),
        ],
      ),
    );
  }
}
