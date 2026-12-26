import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../services/career_strategy_service.dart';
import '../../providers/career_os_provider.dart';

class OpportunityReadinessDetailScreen extends StatelessWidget {
  final String opportunityId;

  const OpportunityReadinessDetailScreen({
    super.key,
    required this.opportunityId,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final careerOsProvider = context.watch<CareerOSProvider>();

    final checklist = CareerStrategyService.getOpportunityChecklist(
      opportunityId: opportunityId,
      completedSkillIds: careerOsProvider.completedSkills.toSet(),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Opportunity Requirement Checklist'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Verified Opportunity Checklist', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    SizedBox(height: 4),
                    Text(
                      'Requirement coverage status derived from your recorded ENGIGUIDE skills. Displays factual match counts only.',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              const Text('REQUIREMENT MATCH STATUS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
              const SizedBox(height: 8),

              ...checklist.map((item) {
                final bool isDone = item['isRecorded'] ?? false;
                return Card(
                  margin: const EdgeInsets.only(bottom: 6),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
                  child: ListTile(
                    dense: true,
                    leading: Icon(isDone ? Icons.check_circle_rounded : Icons.cancel_outlined, color: isDone ? Colors.green : Colors.grey),
                    title: Text(item['requirement'], style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    trailing: Text(item['statusLabel'], style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: isDone ? Colors.green : Colors.grey)),
                  ),
                );
              }),

              const Spacer(),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(44),
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text('BACK TO STRATEGY', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
