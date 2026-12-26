import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/career_audit_model.dart';
import '../../models/career_recovery_model.dart';
import '../../services/career_intelligence_audit_service.dart';
import '../../services/career_intelligence_recovery_service.dart';
import '../../providers/career_os_provider.dart';
import '../../providers/project_provider.dart';
import 'recovery_detail_screen.dart';

class IntelligenceRecoveryCenterScreen extends StatefulWidget {
  const IntelligenceRecoveryCenterScreen({super.key});

  @override
  State<IntelligenceRecoveryCenterScreen> createState() => _IntelligenceRecoveryCenterScreenState();
}

class _IntelligenceRecoveryCenterScreenState extends State<IntelligenceRecoveryCenterScreen> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final careerOsProvider = context.watch<CareerOSProvider>();
    final projectProvider = context.watch<ProjectProvider>();

    final primaryCareer = careerOsProvider.primaryCareer;

    final report = CareerIntelligenceAuditService.runFullAudit(
      primaryCareer: primaryCareer,
      completedSkillIds: careerOsProvider.completedSkills.toSet(),
      portfolio: projectProvider.portfolio,
    );

    final history = CareerIntelligenceRecoveryService.getRecoveryHistory();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Intelligence Recovery Center'),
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
                          child: const Text('SAFE SELF-HEALING', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                        const Spacer(),
                        const Text('Derived State Recovery', style: TextStyle(fontSize: 10, color: Colors.grey)),
                      ],
                    ),
                    const SizedBox(height: 12),

                    const Text('Detect -> Repair Safely -> Recalculate -> Verify', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),

                    const Text(
                      'Safely restores derived career intelligence summaries and caches. Source student data (projects, evidence, learning) is 100% untouched.',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // 2. REPAIRABLE FINDINGS LIST
              const Text('REPAIRABLE SYSTEM FINDINGS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
              const SizedBox(height: 8),

              if (report.findings.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(AppSpacing.md),
                  child: Center(child: Text('No repairable issues detected. System derived state is fully synchronized.', style: TextStyle(fontSize: 11, color: Colors.grey))),
                )
              else
                ...report.findings.map((f) => _buildRepairCard(context, f, primaryCareer, careerOsProvider, projectProvider, isDark)),

              const SizedBox(height: AppSpacing.lg),

              // 3. RECOVERY JOURNAL HISTORY
              if (history.isNotEmpty) ...[
                const Text('RECENT RECOVERY JOURNAL', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
                const SizedBox(height: 8),

                ...history.map((res) => _buildHistoryCard(context, res, isDark)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRepairCard(
    BuildContext context,
    AuditFinding f,
    dynamic primaryCareer,
    CareerOSProvider careerOsProvider,
    ProjectProvider projectProvider,
    bool isDark,
  ) {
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
                  child: Text(f.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: Colors.green.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(4)),
                  child: const Text('SAFE_AUTOMATIC', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.green)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(f.description, style: const TextStyle(fontSize: 10, color: Colors.grey)),
            const SizedBox(height: 10),

            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(36),
              ),
              icon: const Icon(Icons.build_rounded, size: 16),
              label: const Text('REPAIR DERIVED STATE NOW', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => RecoveryDetailScreen(finding: f)),
                ).then((_) => setState(() {}));
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryCard(BuildContext context, RecoveryResult res, bool isDark) {
    final isSuccess = res.verificationStatus == 'REPAIRED_AND_VERIFIED';

    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
      child: ListTile(
        dense: true,
        leading: Icon(isSuccess ? Icons.check_circle_rounded : Icons.warning_rounded, color: isSuccess ? Colors.green : Colors.orange, size: 18),
        title: Text(res.job.problemTitle, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
        subtitle: Text(res.verificationMessage, style: const TextStyle(fontSize: 9, color: Colors.grey)),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(color: (isSuccess ? Colors.green : Colors.orange).withValues(alpha: 0.15), borderRadius: BorderRadius.circular(4)),
          child: Text(res.job.status, style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: isSuccess ? Colors.green : Colors.orange)),
        ),
      ),
    );
  }
}
