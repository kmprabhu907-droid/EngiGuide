import 'package:flutter/material.dart';
import '../../app/app_theme.dart';
import '../../models/opportunity_match_model.dart';

class OpportunityMatchDetailScreen extends StatelessWidget {
  final OpportunityMatchResult result;

  const OpportunityMatchDetailScreen({
    super.key,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(result.opportunityTitle),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. HERO COVERAGE CARD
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
                        Text(result.opportunityTitle, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const Spacer(),
                        Chip(
                          backgroundColor: Colors.green.withValues(alpha: 0.15),
                          label: Text('${result.coveragePercentage}% Coverage', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.green)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),

                    Text('Organization: ${result.organization} • Verification: ${result.verificationState}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // 2. REQUIREMENT MATCH BREAKDOWN
              const Text('REQUIREMENT MATCH BREAKDOWN', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
              const SizedBox(height: 8),

              ...result.requirementMatches.map((m) => _buildRequirementCard(context, m, isDark)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRequirementCard(BuildContext context, RequirementMatchItem item, bool isDark) {
    Color badgeColor;
    if (item.status == 'MATCHED') {
      badgeColor = Colors.green;
    } else if (item.status == 'PARTIAL') {
      badgeColor = Colors.orange;
    } else {
      badgeColor = Colors.red;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
      child: ExpansionTile(
        title: Text(item.requirementName, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        subtitle: Text(item.explanation, style: const TextStyle(fontSize: 10, color: Colors.grey)),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(color: badgeColor.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(4)),
          child: Text(item.status, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: badgeColor)),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('EVIDENCE EXPLANATION CHAIN', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
                const SizedBox(height: 6),
                ...item.evidenceChain.map((step) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        children: [
                          const Icon(Icons.arrow_right_rounded, size: 14, color: AppColors.primaryBlue),
                          const SizedBox(width: 4),
                          Expanded(child: Text(step, style: const TextStyle(fontSize: 10))),
                        ],
                      ),
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
