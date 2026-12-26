import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/career_audit_model.dart';
import '../../services/career_intelligence_recovery_service.dart';
import '../../providers/career_os_provider.dart';
import '../../providers/project_provider.dart';

class RecoveryDetailScreen extends StatelessWidget {
  final AuditFinding finding;

  const RecoveryDetailScreen({
    super.key,
    required this.finding,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final careerOsProvider = context.watch<CareerOSProvider>();
    final projectProvider = context.watch<ProjectProvider>();

    final primaryCareer = careerOsProvider.primaryCareer;

    return Scaffold(
      appBar: AppBar(
        title: Text('Recovery: ${finding.title}'),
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
                    Row(
                      children: [
                        Text(finding.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                        const Spacer(),
                        Chip(
                          visualDensity: VisualDensity.compact,
                          backgroundColor: Colors.green.withValues(alpha: 0.15),
                          label: const Text('SAFE_AUTOMATIC', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.green)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    const Text('WHAT WILL CHANGE?', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
                    const SizedBox(height: 4),
                    const Text('Derived summary cache, gap closure read-models, and Command Center state snapshots will be recalculated.', style: TextStyle(fontSize: 11, color: Colors.grey)),
                    const SizedBox(height: 10),

                    const Text('WHAT WILL NOT CHANGE?', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.green)),
                    const SizedBox(height: 4),
                    const Text('Student learning records, portfolio projects, and verified evidence remain 100% untouched.', style: TextStyle(fontSize: 11, color: Colors.grey)),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // 2. RECOVERY WORKFLOW STAGES
              const Text('CONTROLLED RECOVERY & VERIFICATION WORKFLOW', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
              const SizedBox(height: 8),

              const Card(
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    children: [
                      ListTile(
                        dense: true,
                        leading: Icon(Icons.looks_one_rounded, color: AppColors.primaryBlue, size: 16),
                        title: Text('1. Clear stale derived state & summary cache', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                      ListTile(
                        dense: true,
                        leading: Icon(Icons.looks_two_rounded, color: AppColors.primaryBlue, size: 16),
                        title: Text('2. Recalculate derived gap & matching outputs', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                      ListTile(
                        dense: true,
                        leading: Icon(Icons.looks_3_rounded, color: AppColors.primaryBlue, size: 16),
                        title: Text('3. Execute post-repair data integrity audit verification', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.xl),

              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(44),
                ),
                icon: const Icon(Icons.check_circle_rounded, size: 16),
                label: const Text('CONFIRM REPAIR & RECALCULATE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                onPressed: () {
                  final res = CareerIntelligenceRecoveryService.repairFinding(
                    finding,
                    primaryCareer: primaryCareer,
                    completedSkillIds: careerOsProvider.completedSkills.toSet(),
                    portfolio: projectProvider.portfolio,
                  );

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(res.verificationMessage)),
                  );

                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
