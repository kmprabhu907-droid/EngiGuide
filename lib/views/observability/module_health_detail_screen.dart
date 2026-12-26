import 'package:flutter/material.dart';
import '../../app/app_theme.dart';
import '../../models/career_observability_model.dart';

class ModuleHealthDetailScreen extends StatelessWidget {
  final ModuleHealthStatus status;

  const ModuleHealthDetailScreen({
    super.key,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Color statusColor;
    switch (status.status) {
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

    return Scaffold(
      appBar: AppBar(
        title: Text(status.moduleName),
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
                        Text(status.moduleName, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                        const Spacer(),
                        Chip(
                          visualDensity: VisualDensity.compact,
                          backgroundColor: statusColor.withValues(alpha: 0.15),
                          label: Text(status.status, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: statusColor)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    Text('Module ID: ${status.moduleId}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                    const SizedBox(height: 4),
                    Text('Version: ${status.version}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // 2. OBSERVABILITY METRICS
              const Text('OPERATIONAL TELEMETRY & DEPENDENCIES', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
              const SizedBox(height: 8),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Last Checked: ${status.lastChecked}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text('Last Successful Operation: ${status.lastSuccessfulOperation}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text('Dependency Status: ${status.dependencyStatus}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text('Data Freshness: ${status.dataFreshness}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      if (status.lastFailure != null) ...[
                        const SizedBox(height: 6),
                        Text('Last Failure: ${status.lastFailure}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.red)),
                      ],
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
                child: const Text('BACK TO SYSTEM HEALTH DASHBOARD', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
