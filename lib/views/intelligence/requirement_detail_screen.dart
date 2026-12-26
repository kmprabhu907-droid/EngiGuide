import 'package:flutter/material.dart';
import '../../app/app_theme.dart';
import '../../services/career_progress_intelligence_service.dart';

class RequirementDetailScreen extends StatelessWidget {
  final SkillRequirementStatus status;

  const RequirementDetailScreen({
    super.key,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(status.skillName),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(status.skillName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),

                    _buildStatusRow('Learning Completion', status.hasLearning),
                    _buildStatusRow('Project Evidence', status.hasProject),
                    _buildStatusRow('GitHub Validation', status.hasValidation),
                    _buildStatusRow('Portfolio Engine Integration', status.hasPortfolio),
                    _buildStatusRow('Resume Master Skill Profile', status.hasResume),
                  ],
                ),
              ),
              const Spacer(),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(44),
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text('BACK TO INTELLIGENCE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusRow(String label, bool isDone) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(isDone ? Icons.check_circle_rounded : Icons.cancel_outlined, size: 16, color: isDone ? Colors.green : Colors.grey),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
          const Spacer(),
          Text(isDone ? 'RECORDED' : 'MISSING', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: isDone ? Colors.green : Colors.grey)),
        ],
      ),
    );
  }
}
