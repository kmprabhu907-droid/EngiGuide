import 'package:flutter/material.dart';
import '../../app/app_theme.dart';
import '../../models/evidence_gap_closure_model.dart';

class GapClosureDetailScreen extends StatelessWidget {
  final EvidenceGapClosure gap;

  const GapClosureDetailScreen({
    super.key,
    required this.gap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text('Closure: ${gap.requirementName}'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. HERO HEADER CARD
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
                        Text(gap.requirementName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const Spacer(),
                        Chip(
                          backgroundColor: Colors.orange.withValues(alpha: 0.15),
                          label: Text(gap.status, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.orange)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    const Text('WHY IS THIS OPEN?', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
                    const SizedBox(height: 4),
                    Text(gap.reasonOpen, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // 2. PREREQUISITES PANEL
              const Text('REQUIRED PREREQUISITES', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: gap.prerequisites
                    .map((p) => Chip(
                          backgroundColor: AppColors.primaryBlue.withValues(alpha: 0.1),
                          label: Text('• $p', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
                        ))
                    .toList(),
              ),

              const SizedBox(height: AppSpacing.lg),

              // 3. STRUCTURED CLOSURE PATH WORKFLOW
              const Text('STRUCTURED EVIDENCE CLOSURE PATH', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
              const SizedBox(height: 8),

              ...gap.closurePathSteps.map((step) => Card(
                    margin: const EdgeInsets.only(bottom: 6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
                    child: ListTile(
                      dense: true,
                      leading: const Icon(Icons.arrow_circle_right_rounded, size: 16, color: AppColors.primaryBlue),
                      title: Text(step, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                  )),

              const SizedBox(height: AppSpacing.xl),

              // 4. ACTION BUTTONS
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(44),
                ),
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: const Text('RECHECK GAP CLOSURE STATUS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Rechecked status: ${gap.status}')),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
