import 'package:flutter/material.dart';
import '../app/app_theme.dart';

class AnimatedPressCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Border? border;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;

  const AnimatedPressCard({
    super.key,
    required this.child,
    this.onTap,
    this.backgroundColor,
    this.border,
    this.padding,
    this.borderRadius = AppRadius.lg,
  });

  @override
  State<AnimatedPressCard> createState() => _AnimatedPressCardState();
}

class _AnimatedPressCardState extends State<AnimatedPressCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppAnimations.fast,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.98).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    if (widget.onTap != null) _controller.forward();
  }

  void _onTapUp(TapUpDetails details) {
    if (widget.onTap != null) _controller.reverse();
  }

  void _onTapCancel() {
    if (widget.onTap != null) _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultBg = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final defaultBorderColor = isDark ? AppColors.darkSurfaceBorder : AppColors.lightSurfaceBorder;

    return MouseRegion(
      cursor: widget.onTap != null ? SystemMouseCursors.click : MouseCursor.defer,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        onTapCancel: _onTapCancel,
        onTap: widget.onTap,
        child: AnimatedBuilder(
          animation: _scaleAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: Container(
                padding: widget.padding ?? const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: widget.backgroundColor ?? defaultBg,
                  borderRadius: BorderRadius.circular(widget.borderRadius),
                  border: widget.border ?? Border.all(color: defaultBorderColor, width: 1),
                  boxShadow: AppShadows.subtle(context),
                ),
                child: widget.child,
              ),
            );
          },
        ),
      ),
    );
  }
}
