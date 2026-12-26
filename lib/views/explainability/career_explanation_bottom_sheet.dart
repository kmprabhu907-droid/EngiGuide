import 'package:flutter/material.dart';
import '../../app/app_theme.dart';
import '../../models/career_explanation_model.dart';

class CareerExplanationBottomSheet extends StatelessWidget {
  final CareerExplanation explanation;

  const CareerExplanationBottomSheet({
    super.key,
    required this.explanation,
  });

  static void show(BuildContext context, CareerExplanation explanation) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CareerExplanationBottomSheet(explanation: explanation),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Color trustColor;
    switch (explanation.trustLabel) {
      case 'VERIFIED':
        trustColor = Colors.green;
        break;
      case 'CALCULATED':
        trustColor = AppColors.primaryBlue;
        break;
      case 'USER-RECORDED':
        trustColor = Colors.purple;
        break;
      case 'EXTERNAL':
        trustColor = Colors.orange;
        break;
      default:
        trustColor = Colors.grey;
        break;
    }

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
        top: AppSpacing.md,
        bottom: MediaQuery.of(context).padding.bottom + AppSpacing.md,
      ),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // HANDLE BAR
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: Colors.grey.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 12),

            // HEADER & TRUST BADGE
            Row(
              children: [
                Expanded(
                  child: Text(explanation.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: trustColor.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(4)),
                  child: Text(explanation.trustLabel, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: trustColor)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text('Source: ${explanation.sourceLabel}', style: const TextStyle(fontSize: 10, color: Colors.grey)),
            const Divider(height: 20),

            // WHY SECTION
            const Text('WHY IS THIS RESULT SHOWN?', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
            const SizedBox(height: 4),
            Text(explanation.reason, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
            const SizedBox(height: 14),

            // DATA LINEAGE / FACTS
            const Text('STRUCTURED DATA LINEAGE / FACTS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey)),
            const SizedBox(height: 6),
            ...explanation.facts.map((f) => Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('• ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      Expanded(child: Text(f, style: const TextStyle(fontSize: 11))),
                    ],
                  ),
                )),
            const SizedBox(height: 14),

            // WHAT WOULD CHANGE THIS RESULT
            const Text('WHAT WOULD CHANGE THIS RESULT?', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey)),
            const SizedBox(height: 6),
            ...explanation.changeConditions.map((c) => Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text(c, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                )),

            const SizedBox(height: AppSpacing.lg),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(42),
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text('CLOSE EXPLANATION', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
            ),
          ],
        ),
      ),
    );
  }
}
