import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/career_impact_model.dart';
import '../../services/career_evidence_recalculation_service.dart';
import '../../providers/career_os_provider.dart';
import '../../providers/project_provider.dart';
import 'change_impact_detail_screen.dart';

class ChangeImpactCenterScreen extends StatefulWidget {
  const ChangeImpactCenterScreen({super.key});

  @override
  State<ChangeImpactCenterScreen> createState() => _ChangeImpactCenterScreenState();
}

class _ChangeImpactCenterScreenState extends State<ChangeImpactCenterScreen> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final careerOsProvider = context.watch<CareerOSProvider>();
    final projectProvider = context.watch<ProjectProvider>();

    final primaryCareer = careerOsProvider.primaryCareer;
    final events = CareerEvidenceRecalculationService.getRecentImpactEvents();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Change Impact Center'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. HERO BANNER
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
                          child: const Text('CONTINUOUS VERIFICATION', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                        const Spacer(),
                        const Text('Deterministic Event Engine', style: TextStyle(fontSize: 10, color: Colors.grey)),
                      ],
                    ),
                    const SizedBox(height: 12),

                    Text('Goal: ${primaryCareer?.name ?? "Data Scientist"}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),

                    const Text(
                      'ENGIGUIDE automatically detects activity changes and recalculates affected career, gap, and opportunity requirement states without AI predictions.',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                    const SizedBox(height: 14),

                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(38),
                      ),
                      icon: const Icon(Icons.sync_rounded, size: 16),
                      label: const Text('RUN DETERMINISTIC RECHECK NOW', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
                      onPressed: () {
                        final testEvt = CareerEvidenceChangeEvent(
                          id: 'evt_${DateTime.now().millisecondsSinceEpoch}',
                          eventType: 'SKILL_PROGRESS_CHANGED',
                          entityType: 'SKILL',
                          entityId: 'Statistics & Probability',
                          affectedSkillIds: ['statistics & probability'],
                          affectedProjectIds: [],
                          affectedCareerIds: [primaryCareer?.id ?? 'data_scientist'],
                          affectedOpportunityIds: ['opp_1'],
                          timestamp: DateTime.now().toIso8601String().substring(0, 10),
                          userId: 'u1',
                        );

                        CareerEvidenceRecalculationService.processChangeEvent(
                          testEvt,
                          completedSkillIds: careerOsProvider.completedSkills.toSet(),
                          portfolio: projectProvider.portfolio,
                        );

                        setState(() {});

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Deterministic recheck completed. State synchronized.')),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // 2. RECENT CHANGE IMPACT EVENTS
              const Text('RECENT DETECTED ACTIVITY CHANGES', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
              const SizedBox(height: 8),

              ...events.map((res) => _buildImpactCard(context, res, isDark)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImpactCard(BuildContext context, CareerImpactResult res, bool isDark) {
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
                  child: Text(res.event.eventType, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
                ),
                Text(res.event.timestamp, style: const TextStyle(fontSize: 9, color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 6),
            Text(res.summary, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
            const SizedBox(height: 10),

            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                Chip(
                  visualDensity: VisualDensity.compact,
                  backgroundColor: AppColors.primaryBlue.withValues(alpha: 0.1),
                  label: Text('Reqs: ${res.affectedRequirementsCount}', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
                ),
                Chip(
                  visualDensity: VisualDensity.compact,
                  backgroundColor: Colors.orange.withValues(alpha: 0.15),
                  label: Text('Gaps: ${res.affectedGapsCount}', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.orange)),
                ),
                Chip(
                  visualDensity: VisualDensity.compact,
                  backgroundColor: Colors.green.withValues(alpha: 0.15),
                  label: Text('Matches: ${res.affectedOpportunitiesCount}', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.green)),
                ),
              ],
            ),
            const SizedBox(height: 10),

            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(36),
              ),
              icon: const Icon(Icons.read_more_rounded, size: 16),
              label: const Text('VIEW CHANGE IMPACT DETAILS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ChangeImpactDetailScreen(result: res)),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
