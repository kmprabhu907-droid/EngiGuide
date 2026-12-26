import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../app/app_theme.dart';

/// Subtle architectural compass/grid drafting texture used behind Forest hero panels.
class EditorialBlueprintPainter extends CustomPainter {
  final Color lineColor;
  final Color accentColor;

  const EditorialBlueprintPainter({
    required this.lineColor,
    required this.accentColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = lineColor
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;

    final accentPaint = Paint()
      ..color = accentColor
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    const step = 34.0;
    for (double x = size.width * 0.44; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), accentPaint);
    }
    for (double y = step; y < size.height; y += step) {
      canvas.drawLine(Offset(size.width * 0.44, y), Offset(size.width, y), accentPaint);
    }

    final origin = Offset(size.width * 0.88, size.height * 0.24);
    for (final r in [44.0, 82.0, 126.0, 174.0]) {
      canvas.drawCircle(origin, r, gridPaint);
    }

    canvas.drawLine(
      Offset(origin.dx - 110, origin.dy),
      Offset(origin.dx + 110, origin.dy),
      gridPaint,
    );
    canvas.drawLine(
      Offset(origin.dx, origin.dy - 110),
      Offset(origin.dx, origin.dy + 110),
      gridPaint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: origin, radius: 102),
      math.pi * 0.65,
      math.pi * 0.72,
      false,
      gridPaint..strokeWidth = 1.3,
    );
  }

  @override
  bool shouldRepaint(covariant EditorialBlueprintPainter oldDelegate) {
    return oldDelegate.lineColor != lineColor ||
        oldDelegate.accentColor != accentColor;
  }
}

/// Custom-painted circular progress gauge with optional threshold tick mark.
class EditorialArcPainter extends CustomPainter {
  final double fraction;
  final double? targetFraction;
  final Color activeColor;
  final Color trackColor;
  final Color targetTickColor;
  final double strokeWidth;

  const EditorialArcPainter({
    required this.fraction,
    required this.activeColor,
    required this.trackColor,
    required this.targetTickColor,
    this.targetFraction,
    this.strokeWidth = 6.5,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    if (fraction > 0) {
      final activePaint = Paint()
        ..color = activeColor
        ..strokeWidth = strokeWidth
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        rect,
        -math.pi / 2,
        2 * math.pi * fraction.clamp(0.0, 1.0),
        false,
        activePaint,
      );
    }

    if (targetFraction != null) {
      final targetAngle = -math.pi / 2 + 2 * math.pi * targetFraction!.clamp(0.0, 1.0);
      final tickStart = Offset(
        center.dx + (radius - strokeWidth * 0.65) * math.cos(targetAngle),
        center.dy + (radius - strokeWidth * 0.65) * math.sin(targetAngle),
      );
      final tickEnd = Offset(
        center.dx + (radius + strokeWidth * 0.65) * math.cos(targetAngle),
        center.dy + (radius + strokeWidth * 0.65) * math.sin(targetAngle),
      );
      final tickPaint = Paint()
        ..color = targetTickColor
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(tickStart, tickEnd, tickPaint);
    }
  }

  @override
  bool shouldRepaint(covariant EditorialArcPainter oldDelegate) {
    return oldDelegate.fraction != fraction ||
        oldDelegate.targetFraction != targetFraction ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.trackColor != trackColor;
  }
}

/// Reusable circular arc progress gauge with centered metric or icon.
class EditorialRingGauge extends StatelessWidget {
  final double size;
  final double fraction;
  final double? targetFraction;
  final Color activeColor;
  final Color trackColor;
  final Color? targetTickColor;
  final double strokeWidth;
  final Widget center;

  const EditorialRingGauge({
    super.key,
    required this.size,
    required this.fraction,
    required this.activeColor,
    required this.trackColor,
    required this.center,
    this.targetFraction,
    this.targetTickColor,
    this.strokeWidth = 6.5,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: EditorialArcPainter(
          fraction: fraction,
          targetFraction: targetFraction,
          activeColor: activeColor,
          trackColor: trackColor,
          targetTickColor: targetTickColor ?? activeColor.withValues(alpha: 0.45),
          strokeWidth: strokeWidth,
        ),
        child: Center(child: center),
      ),
    );
  }
}

/// Deep forest editorial hero container with architectural blueprint geometry.
class EditorialHeroShell extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;
  final bool highlightBorder;

  const EditorialHeroShell({
    super.key,
    required this.child,
    this.padding,
    this.borderRadius = 24,
    this.highlightBorder = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = EngiPalette.of(context);
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: [0.0, 0.55, 1.0],
          colors: [
            Color(0xFF13483D),
            Color(0xFF103C33),
            Color(0xFF09251F),
          ],
        ),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: highlightBorder
              ? palette.lime.withValues(alpha: 0.78)
              : palette.forestBorder,
          width: highlightBorder ? 1.6 : 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF103C33).withValues(alpha: palette.isDark ? 0.42 : 0.16),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: EditorialBlueprintPainter(
                  lineColor: palette.lime.withValues(alpha: 0.13),
                  accentColor: palette.onForest.withValues(alpha: 0.065),
                ),
              ),
            ),
          ),
          Padding(
            padding: padding ?? const EdgeInsets.all(20),
            child: child,
          ),
        ],
      ),
    );
  }
}

/// Pill badge styled for deep-forest hero panels.
class EditorialHeroBadge extends StatelessWidget {
  final Color dotColor;
  final Color textColor;
  final Color bgColor;
  final Color borderColor;
  final String label;
  final bool showDot;
  final IconData? icon;

  const EditorialHeroBadge({
    super.key,
    required this.dotColor,
    required this.textColor,
    required this.bgColor,
    required this.borderColor,
    required this.label,
    this.showDot = true,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: textColor),
            const SizedBox(width: 5),
          ] else if (showDot) ...[
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(shape: BoxShape.circle, color: dotColor),
            ),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// Translucent dark-glass cardlet designed for right-hand telemetry inside desktop heroes.
class EditorialGlassCardlet extends StatelessWidget {
  final String eyebrow;
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const EditorialGlassCardlet({
    super.key,
    required this.eyebrow,
    required this.child,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final palette = EngiPalette.of(context);
    return Container(
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF071D18).withValues(alpha: 0.62),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.lime.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            eyebrow,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.85,
              color: palette.lime,
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

/// Editorial top header used across Planner, Colleges, Learn, and Career inner hubs.
class EditorialTabHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? pillText;
  final Widget? trailing;
  final bool isWideDesktop;

  const EditorialTabHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.pillText,
    this.trailing,
    this.isWideDesktop = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = EngiPalette.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    title,
                    style: EGTypography.serif(
                      fontSize: isWideDesktop ? 34 : 27,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.6,
                      height: 1.06,
                      color: palette.ink,
                    ),
                  ),
                  if (pillText != null && pillText!.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: palette.emeraldSoft,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: palette.border),
                      ),
                      child: Text(
                        pillText!,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: palette.onEmeraldSoft,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: isWideDesktop ? 13.5 : 12.5,
                  color: palette.inkMuted,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 10),
          trailing!,
        ],
      ],
    );
  }
}

/// Compact pill chip with word+color pairing used inside light surface cards.
class EditorialStatusChip extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;
  final IconData? icon;

  const EditorialStatusChip({
    super.key,
    required this.label,
    required this.bg,
    required this.fg,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
