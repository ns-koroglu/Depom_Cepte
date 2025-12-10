

import 'package:flutter/material.dart';

class LoadingWidget extends StatefulWidget {
  final String? message;
  final bool showBackground;
  final Color? color;

  const LoadingWidget({
    super.key,
    this.message,
    this.showBackground = false,
    this.color,
  });

  @override
  State<LoadingWidget> createState() => _LoadingWidgetState();
}

class _LoadingWidgetState extends State<LoadingWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();

    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.linear,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final effectiveColor =
        widget.color ?? Theme.of(context).colorScheme.primary;

    Widget content = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AnimatedBuilder(
          animation: _rotationAnimation,
          builder: (context, child) {
            return Transform.rotate(
              angle: _rotationAnimation.value * 2 * 3.14159,
              child: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      effectiveColor.withValues(alpha: 0.3),
                      effectiveColor,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                    child: Center(
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: effectiveColor,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 24),
        Text(
          widget.message ?? 'Yükleniyor...',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: effectiveColor,
                fontWeight: FontWeight.w500,
              ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: 200,
          child: LinearProgressIndicator(
            backgroundColor: effectiveColor.withValues(alpha: 0.2),
            valueColor: AlwaysStoppedAnimation<Color>(effectiveColor),
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ],
    );

    if (widget.showBackground) {
      return Container(
        color: Theme.of(context).scaffoldBackgroundColor.withValues(alpha: 0.8),
        child: content,
      );
    }

    return Center(child: content);
  }
}
