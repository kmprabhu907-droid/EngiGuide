import 'package:flutter/material.dart';
import '../app/app_theme.dart';

class ProgressRing extends StatelessWidget {
  final double progress; // 0.0 to 1.0
  final double size;
  final double strokeWidth;
  final Color progressColor;
  final Color? backgroundColor;
  final Widget? centerWidget;

  const ProgressRing({
    super.key,
    required this.progress,
    this.size = 54.0,
    this.strokeWidth = 6.0,
    this.progressColor = AppColors.primaryBlue,
    this.backgroundColor,
    this.centerWidget,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final trackColor = backgroundColor ?? (isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.06));

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              strokeWidth: strokeWidth,
              backgroundColor: trackColor,
              valueColor: AlwaysStoppedAnimation<Color>(progressColor),
              strokeCap: StrokeCap.round,
            ),
          ),
          if (centerWidget != null) centerWidget!,
        ],
      ),
    );
  }
}
