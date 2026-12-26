import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/career_security_model.dart';
import '../../services/career_intelligence_security_service.dart';
import '../../providers/user_provider.dart';
import 'security_check_detail_screen.dart';

class PrivacyTrustCenterScreen extends StatefulWidget {
  const PrivacyTrustCenterScreen({super.key});

  @override
  State<PrivacyTrustCenterScreen> createState() => _PrivacyTrustCenterScreenState();
}

class _PrivacyTrustCenterScreenState extends State<PrivacyTrustCenterScreen> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = context.watch<UserProvider>().userProfile;
    final userId = user.uid.isNotEmpty ? user.uid : 'u1';

    final report = CareerIntelligenceSecurityService.runSecurityAudit(currentUserId: userId);

    Color statusColor;
    if (report.overallStatus == 'VERIFIED') {
      statusColor = Colors.green;
    } else if (report.overallStatus == 'REQUIRES_CONFIGURATION') {
      statusColor = Colors.orange;
    } else {
      statusColor = Colors.red;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy, Security & Trust Center'),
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
                          child: const Text('PRIVACY & SECURITY HARDENING', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(4)),
                          child: Text(report.overallStatus, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: statusColor)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    const Text('Protect the Student. Verify the System. Never Fake Trust.', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),

                    Text(
                      'Audits authentication state, multi-tenant user isolation, sync queue scope, telemetry privacy, and server-side security rules. Last checked: ${report.timestamp}.',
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
                      label: const Text('RUN SECURITY AUDIT NOW', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
                      onPressed: () {
                        setState(() {});
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Security & privacy audit completed successfully.')),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // 2. SUMMARY METRICS SNAPSHOT
              Row(
                children: [
                  _buildMetricCard('Verified', '${report.verifiedCount}', Colors.green),
                  const SizedBox(width: 8),
                  _buildMetricCard('Failed', '${report.failedCount}', Colors.red),
                  const SizedBox(width: 8),
                  _buildMetricCard('Unavailable', '${report.unavailableCount}', Colors.blueGrey),
                  const SizedBox(width: 8),
                  _buildMetricCard('Not Checked', '${report.notCheckedCount}', Colors.grey),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // 3. SECURITY CHECKLIST LIST
              const Text('SECURITY & PRIVACY VERIFICATION CHECKLIST (10)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
              const SizedBox(height: 8),

              ...report.checks.map((c) => _buildCheckCard(context, c, isDark)),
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

  Widget _buildCheckCard(BuildContext context, SecurityCheckResult c, bool isDark) {
    Color statusColor;
    if (c.status == 'VERIFIED') {
      statusColor = Colors.green;
    } else if (c.status == 'REQUIRES_CONFIGURATION') {
      statusColor = Colors.orange;
    } else {
      statusColor = Colors.red;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
      child: ListTile(
        dense: true,
        leading: Icon(c.status == 'VERIFIED' ? Icons.check_circle_rounded : Icons.warning_rounded, size: 18, color: statusColor),
        title: Text(c.name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        subtitle: Text(c.message, style: const TextStyle(fontSize: 9, color: Colors.grey)),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(4)),
          child: Text(c.status, style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: statusColor)),
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => SecurityCheckDetailScreen(check: c)),
          );
        },
      ),
    );
  }
}
