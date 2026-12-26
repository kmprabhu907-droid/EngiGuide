import 'package:flutter/material.dart';
import '../app/app_theme.dart';
import '../models/roadmap_model.dart';
import 'animated_press_card.dart';

class ConnectedRoadmapNode extends StatelessWidget {
  final MilestoneItemModel milestone;
  final int index;
  final bool isLast;
  final VoidCallback onTap;

  const ConnectedRoadmapNode({
    super.key,
    required this.milestone,
    required this.index,
    required this.isLast,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bool isDone = milestone.isCompleted;

    Color nodeColor = AppColors.primaryBlue;
    IconData nodeIcon = Icons.radio_button_checked_rounded;
    if (isDone) {
      nodeColor = AppColors.successGreen;
      nodeIcon = Icons.check_circle_rounded;
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Node Indicator & Timeline Connecting Line
          Column(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: nodeColor.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: nodeColor, width: 2),
                ),
                child: Icon(nodeIcon, size: 20, color: nodeColor),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 3,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                      color: isDone ? AppColors.successGreen : (isDark ? AppColors.darkSurfaceBorder : AppColors.lightSurfaceBorder),
                      borderRadius: BorderRadius.circular(EGSpacing.xs),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: EGSpacing.md),

          // Milestone Detail Content Card
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: EGSpacing.lg),
              child: AnimatedPressCard(
                onTap: onTap,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Step ${index + 1}',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.0,
                            color: nodeColor,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: nodeColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(EGRadius.pill),
                          ),
                          child: Text(
                            isDone ? 'Completed' : 'In Progress',
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: nodeColor),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      milestone.title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        decoration: isDone ? TextDecoration.lineThrough : null,
                        color: isDone ? Colors.grey : null,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      milestone.description,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.4,
                        color: isDark ? EGColors.darkTextSecondary : EGColors.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
