import 'package:flutter/material.dart';
import '../../app/app_theme.dart';
import '../../models/career_impact_model.dart';

class ChangeImpactDetailScreen extends StatelessWidget {
  final CareerImpactResult result;

  const ChangeImpactDetailScreen({
    super.key,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(result.event.eventType),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. HERO CARD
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
                        Text(result.event.eventType, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
                        const Spacer(),
                        Text(result.event.timestamp, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                      ],
                    ),
                    const SizedBox(height: 10),

                    Text(result.summary, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // 2. AFFECTED ENTITIES
              const Text('AFFECTED ENTITY RESOLUTION', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
              const SizedBox(height: 8),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Entity Type: ${result.event.entityType}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      Text('Entity ID: ${result.event.entityId}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                      const Divider(height: 20),

                      Text('Affected Skills (${result.event.affectedSkillIds.length}): ${result.event.affectedSkillIds.join(", ")}', style: const TextStyle(fontSize: 11)),
                      const SizedBox(height: 4),
                      Text('Affected Careers (${result.event.affectedCareerIds.length}): ${result.event.affectedCareerIds.join(", ")}', style: const TextStyle(fontSize: 11)),
                      const SizedBox(height: 4),
                      Text('Affected Opportunities (${result.event.affectedOpportunityIds.length}): ${result.event.affectedOpportunityIds.join(", ")}', style: const TextStyle(fontSize: 11)),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.xl),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(44),
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text('BACK TO IMPACT CENTER', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
