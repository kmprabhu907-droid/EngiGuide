import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/evidence_gap_closure_model.dart';
import '../../services/evidence_gap_closure_service.dart';
import '../../providers/career_os_provider.dart';
import '../../providers/project_provider.dart';
import 'gap_closure_detail_screen.dart';

class EvidenceGapClosureScreen extends StatelessWidget {
  const EvidenceGapClosureScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final careerOsProvider = context.watch<CareerOSProvider>();
    final projectProvider = context.watch<ProjectProvider>();

    final primaryCareer = careerOsProvider.primaryCareer;

    final gaps = EvidenceGapClosureService.getOpenGaps(
      targetCareerId: primaryCareer?.id ?? 'data_scientist',
      completedSkillIds: careerOsProvider.completedSkills.toSet(),
      portfolio: projectProvider.portfolio,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Evidence Gap Closure Workspace'),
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
                          child: const Text('EVIDENCE GAP CLOSURE', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                        const Spacer(),
                        const Text('Authoritative Evidence Engine', style: TextStyle(fontSize: 10, color: Colors.grey)),
                      ],
                    ),
                    const SizedBox(height: 12),

                    const Text('Turn Preparation Gaps into Verifiable Progress', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),

                    Text(
                      'Goal: ${primaryCareer?.name ?? "Data Scientist"}. A recommendation is NOT evidence. Gaps close only when authoritative learning, project, and repository validation records exist.',
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // 2. OPEN EVIDENCE GAPS CARDS STACK
              const Text('ACTIVE PREPARATION EVIDENCE GAPS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
              const SizedBox(height: 8),

              if (gaps.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(AppSpacing.md),
                  child: Center(child: Text('No evidence gaps detected. All requirements have verified evidence.', style: TextStyle(fontSize: 11, color: Colors.grey))),
                )
              else
                ...gaps.map((g) => _buildGapCard(context, g, isDark)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGapCard(BuildContext context, EvidenceGapClosure gap, bool isDark) {
    Color statusColor;
    if (gap.status == 'CLOSED') {
      statusColor = Colors.green;
    } else if (gap.status == 'PARTIALLY_CLOSED') {
      statusColor = Colors.orange;
    } else {
      statusColor = Colors.red;
    }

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
                  child: Text(gap.requirementName, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(4)),
                  child: Text(gap.status, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: statusColor)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(gap.reasonOpen, style: const TextStyle(fontSize: 10, color: Colors.grey)),
            const SizedBox(height: 10),

            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                _buildCheckBadge('Learning', gap.hasLearning),
                _buildCheckBadge('Project', gap.hasProject),
                _buildCheckBadge('Validation', gap.hasValidation),
                _buildCheckBadge('Evidence', gap.hasEvidence),
              ],
            ),
            const SizedBox(height: 12),

            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(38),
              ),
              icon: const Icon(Icons.build_circle_rounded, size: 16),
              label: const Text('CLOSE THIS GAP WORKFLOW', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => GapClosureDetailScreen(gap: gap)),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckBadge(String label, bool isDone) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: isDone ? Colors.green.withValues(alpha: 0.1) : Colors.grey.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(isDone ? Icons.check_circle_rounded : Icons.cancel_outlined, size: 10, color: isDone ? Colors.green : Colors.grey),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 9, color: isDone ? Colors.green : Colors.grey, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
