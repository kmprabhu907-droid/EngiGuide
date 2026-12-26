import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/opportunity_match_model.dart';
import '../../services/opportunity_evidence_matching_service.dart';
import '../../providers/career_os_provider.dart';
import '../../providers/project_provider.dart';
import 'opportunity_match_detail_screen.dart';

class OpportunityMatchingScreen extends StatelessWidget {
  const OpportunityMatchingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final careerOsProvider = context.watch<CareerOSProvider>();
    final projectProvider = context.watch<ProjectProvider>();

    final results = OpportunityEvidenceMatchingService.matchAllOpportunities(
      completedSkillIds: careerOsProvider.completedSkills.toSet(),
      portfolio: projectProvider.portfolio,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Evidence → Opportunity Matching'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. HERO HEADER BANNER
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
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('OPPORTUNITY EVIDENCE MATCHING', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
                    SizedBox(height: 8),
                    Text('See How Your Recorded Preparation Maps to Verified Opportunities', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    SizedBox(height: 4),
                    Text(
                      'Factual requirement coverage analyzer. Transparently checks whether your recorded learning, project validation, and evidence support listed opportunity requirements.',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // 2. OPPORTUNITY MATCH CARDS STACK
              const Text('VERIFIED OPPORTUNITY MATCHING RESULTS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
              const SizedBox(height: 8),

              if (results.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(AppSpacing.md),
                  child: Center(child: Text('No verified opportunities available for matching.', style: TextStyle(fontSize: 11, color: Colors.grey))),
                )
              else
                ...results.map((r) => _buildOpportunityCard(context, r, isDark)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOpportunityCard(BuildContext context, OpportunityMatchResult result, bool isDark) {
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
                Expanded(
                  child: Text(result.opportunityTitle, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: Colors.green.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(4)),
                  child: Text('${result.coveragePercentage}% Coverage', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.green)),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text('Organization: ${result.organization}', style: const TextStyle(fontSize: 10, color: Colors.grey)),
            const SizedBox(height: 10),

            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                Chip(
                  visualDensity: VisualDensity.compact,
                  backgroundColor: Colors.green.withValues(alpha: 0.15),
                  label: Text('Matched: ${result.matchedCount}', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.green)),
                ),
                Chip(
                  visualDensity: VisualDensity.compact,
                  backgroundColor: Colors.orange.withValues(alpha: 0.15),
                  label: Text('Partial: ${result.partialCount}', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.orange)),
                ),
                Chip(
                  visualDensity: VisualDensity.compact,
                  backgroundColor: Colors.red.withValues(alpha: 0.15),
                  label: Text('Missing: ${result.missingCount}', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.red)),
                ),
              ],
            ),
            const SizedBox(height: 10),

            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(38),
              ),
              icon: const Icon(Icons.saved_search_rounded, size: 16),
              label: const Text('VIEW MATCH DETAILS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => OpportunityMatchDetailScreen(result: result)),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
