import 'package:flutter/material.dart';
import '../../app/app_theme.dart';
import '../../models/career_audit_model.dart';

class AuditFindingDetailScreen extends StatelessWidget {
  final AuditFinding finding;

  const AuditFindingDetailScreen({
    super.key,
    required this.finding,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(finding.title),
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
                          backgroundColor: Colors.orange.withValues(alpha: 0.15),
                          label: Text(finding.severity, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.orange)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    const Text('WHAT IS WRONG?', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
                    const SizedBox(height: 4),
                    Text(finding.description, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // 2. CONFLICT SOURCES
              const Text('CROSS-MODULE CONFLICTING SOURCES', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
              const SizedBox(height: 8),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Source A: ${finding.sourceA}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text('Source B: ${finding.sourceB}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      const Divider(height: 20),

                      const Text('RECOMMENDED SAFE NEXT ACTION', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
                      const SizedBox(height: 4),
                      Text(finding.resolutionAction, style: const TextStyle(fontSize: 11)),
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
                child: const Text('BACK TO AUDIT CENTER', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
