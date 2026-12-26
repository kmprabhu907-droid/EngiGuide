import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../models/career_observability_model.dart';
import '../../services/career_intelligence_observability_service.dart';
import '../../providers/career_os_provider.dart';
import '../../providers/project_provider.dart';
import 'module_health_detail_screen.dart';

class SystemHealthCenterScreen extends StatefulWidget {
  const SystemHealthCenterScreen({super.key});

  @override
  State<SystemHealthCenterScreen> createState() => _SystemHealthCenterScreenState();
}

class _SystemHealthCenterScreenState extends State<SystemHealthCenterScreen> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final careerOsProvider = context.watch<CareerOSProvider>();
    final projectProvider = context.watch<ProjectProvider>();

    final primaryCareer = careerOsProvider.primaryCareer;

    final snapshot = CareerIntelligenceObservabilityService.getSystemHealthSnapshot(
      primaryCareer: primaryCareer,
      completedSkillIds: careerOsProvider.completedSkills.toSet(),
      portfolio: projectProvider.portfolio,
    );

    Color statusColor;
    if (snapshot.overallStatus == 'HEALTHY') {
      statusColor = Colors.green;
    } else if (snapshot.overallStatus == 'DEGRADED') {
      statusColor = Colors.orange;
    } else {
      statusColor = Colors.red;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('System Health & Observability'),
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
                          child: const Text('REAL-TIME OBSERVABILITY', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(4)),
                          child: Text(snapshot.overallStatus, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: statusColor)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    const Text('Transparent Status of ENGIGUIDE Career Intelligence', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),

                    Text(
                      'Monitors 20 interconnected career modules. Measured at: ${snapshot.timestamp}. Zero fake uptime scores.',
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                    const SizedBox(height: 12),

                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(38),
                      ),
                      icon: const Icon(Icons.refresh_rounded, size: 16),
                      label: const Text('REFRESH SYSTEM HEALTH NOW', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
                      onPressed: () {
                        setState(() {});
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('System health telemetry snapshot refreshed.')),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // 2. HEALTH SUMMARY METRICS
              Row(
                children: [
                  _buildMetricCard('Healthy', '${snapshot.healthyCount}', Colors.green),
                  const SizedBox(width: 6),
                  _buildMetricCard('Degraded', '${snapshot.degradedCount}', Colors.orange),
                  const SizedBox(width: 6),
                  _buildMetricCard('Errors', '${snapshot.errorCount}', Colors.red),
                  const SizedBox(width: 6),
                  _buildMetricCard('Unavailable', '${snapshot.unavailableCount}', Colors.blueGrey),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // 3. MONITORED MODULES LIST
              const Text('MONITORED CAREER INTELLIGENCE MODULES (20)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
              const SizedBox(height: 8),

              ...snapshot.moduleStatuses.map((m) => _buildModuleCard(context, m, isDark)),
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

  Widget _buildModuleCard(BuildContext context, ModuleHealthStatus m, bool isDark) {
    Color statusColor;
    switch (m.status) {
      case 'HEALTHY':
        statusColor = Colors.green;
        break;
      case 'DEGRADED':
        statusColor = Colors.orange;
        break;
      case 'UNAVAILABLE':
        statusColor = Colors.blueGrey;
        break;
      default:
        statusColor = Colors.red;
        break;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
      child: ListTile(
        dense: true,
        leading: Icon(Icons.circle, size: 10, color: statusColor),
        title: Text(m.moduleName, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        subtitle: Text('Last Checked: ${m.lastChecked} | Data: ${m.dataFreshness}', style: const TextStyle(fontSize: 9, color: Colors.grey)),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(4)),
          child: Text(m.status, style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: statusColor)),
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ModuleHealthDetailScreen(status: m)),
          );
        },
      ),
    );
  }
}
