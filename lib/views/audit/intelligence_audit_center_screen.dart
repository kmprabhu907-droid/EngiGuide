import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/career_audit_model.dart';
import '../../services/career_intelligence_audit_service.dart';
import '../../providers/career_os_provider.dart';
import '../../providers/project_provider.dart';
import 'audit_finding_detail_screen.dart';

class IntelligenceAuditCenterScreen extends StatefulWidget {
  const IntelligenceAuditCenterScreen({super.key});

  @override
  State<IntelligenceAuditCenterScreen> createState() => _IntelligenceAuditCenterScreenState();
}

class _IntelligenceAuditCenterScreenState extends State<IntelligenceAuditCenterScreen> {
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

    Color statusColor;
    if (report.status == 'HEALTHY') {
      statusColor = Colors.green;
    } else if (report.status == 'WARNING') {
      statusColor = Colors.orange;
    } else {
      statusColor = Colors.red;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Intelligence Audit & Integrity Center'),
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
                          child: const Text('DATA INTEGRITY AUDIT', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(4)),
                          child: Text(report.status, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: statusColor)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    const Text('Detect Contradictions Before They Mislead', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),

                    Text(
                      'Checks internal consistency across Career OS, Skills, Prerequisites, Projects, Evidence, Progress, and Command Center. Last checked: ${report.timestamp}.',
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                    const SizedBox(height: 12),

                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(38),
                      ),
                      icon: const Icon(Icons.shield_outlined, size: 16),
                      label: const Text('RUN FULL AUDIT NOW', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
                      onPressed: () {
                        setState(() {});
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Full system data integrity audit completed.')),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // 2. AUDIT SUMMARY METRICS SNAPSHOT
              Row(
                children: [
                  _buildMetricCard('Checks Run', '${report.checksRunCount}', Colors.blue),
                  const SizedBox(width: 8),
                  _buildMetricCard('Healthy', '${report.healthyCount}', Colors.green),
                  const SizedBox(width: 8),
                  _buildMetricCard('Warnings', '${report.warningCount}', Colors.orange),
                  const SizedBox(width: 8),
                  _buildMetricCard('Errors', '${report.errorCount}', Colors.red),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // 3. AUDIT FINDINGS LIST
              const Text('AUDIT FINDINGS & CROSS-MODULE CONFLICTS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
              const SizedBox(height: 8),

              if (report.findings.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(AppSpacing.md),
                  child: Center(child: Text('No issues or conflicts detected in completed checks.', style: TextStyle(fontSize: 11, color: Colors.grey))),
                )
              else
                ...report.findings.map((f) => _buildFindingCard(context, f, isDark)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetricCard(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Text(label, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 2),
            Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildFindingCard(BuildContext context, AuditFinding f, bool isDark) {
    Color sevColor;
    switch (f.severity) {
      case 'CRITICAL':
      case 'HIGH':
        sevColor = Colors.red;
        break;
      case 'MEDIUM':
        sevColor = Colors.orange;
        break;
      default:
        sevColor = Colors.blue;
        break;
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
                  child: Text(f.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: sevColor.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(4)),
                  child: Text(f.severity, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: sevColor)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(f.description, style: const TextStyle(fontSize: 10, color: Colors.grey)),
            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: Text('Source A: ${f.sourceA}', style: const TextStyle(fontSize: 9, color: Colors.grey)),
                ),
                Expanded(
                  child: Text('Source B: ${f.sourceB}', style: const TextStyle(fontSize: 9, color: Colors.grey)),
                ),
              ],
            ),
            const SizedBox(height: 12),

            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(36),
              ),
              icon: const Icon(Icons.read_more_rounded, size: 16),
              label: const Text('INSPECT FINDING & SAFE ACTION', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => AuditFindingDetailScreen(finding: f)),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
