

import 'package:flutter/material.dart';

import 'package:depom_cepte/core/theme/app_theme.dart';

enum ButtonVariant {
  primary,
  secondary,
  outline,
  ghost,
  destructive,
}

enum ButtonSize {
  small,
  medium,
  large,
}

class GradientButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final IconData? trailingIcon;
  final Gradient? gradient;
  final Color? backgroundColor;
  final Color? textColor;
  final double? width;
  final double? height;
  final ButtonVariant variant;
  final ButtonSize size;
  final bool useHapticFeedback;
  final bool showShimmer;
  final double? borderRadius;
  final EdgeInsetsGeometry? padding;

  const GradientButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.icon,
    this.trailingIcon,
    this.gradient,
    this.backgroundColor,
    this.textColor,
    this.width,
    this.height,
    this.variant = ButtonVariant.primary,
    this.size = ButtonSize.medium,
    this.useHapticFeedback = true,
    this.showShimmer = false,
    this.borderRadius,
    this.padding,
  });

  @override
  State<GradientButton> createState() => _GradientButtonState();
}

class _GradientButtonState extends State<GradientButton>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late AnimationController _shimmerController;
  late AnimationController _rippleController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _shimmerAnimation;
  late Animation<double> _rippleAnimation;
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();

    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _shimmerController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _rippleController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.96,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.easeInOutCubic,
    ));

    _shimmerAnimation = Tween<double>(
      begin: -2.0,
      end: 2.0,
    ).animate(CurvedAnimation(
      parent: _shimmerController,
      curve: Curves.easeInOutSine,
    ));

    _rippleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _rippleController,
      curve: Curves.easeOutCubic,
    ));

    if (widget.showShimmer) {
      _shimmerController.repeat();
    }
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _shimmerController.dispose();
    _rippleController.dispose();
    super.dispose();
  }

  Color _getBackgroundColor() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (widget.backgroundColor != null) return widget.backgroundColor!;

    switch (widget.variant) {
      case ButtonVariant.primary:
        return AppTheme.primaryIndigo;
      case ButtonVariant.secondary:
        return isDark ? AppTheme.neutral800 : AppTheme.neutral100;
      case ButtonVariant.outline:
      case ButtonVariant.ghost:
        return Colors.transparent;
      case ButtonVariant.destructive:
        return AppTheme.accentRose;
    }
  }

  Color _getForegroundColor() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (widget.textColor != null) return widget.textColor!;

    switch (widget.variant) {
      case ButtonVariant.primary:
      case ButtonVariant.destructive:
        return Colors.white;
      case ButtonVariant.secondary:
        return isDark ? AppTheme.neutral100 : AppTheme.neutral800;
      case ButtonVariant.outline:
      case ButtonVariant.ghost:
        return AppTheme.primaryIndigo;
    }
  }

  EdgeInsets _getPadding() {
    if (widget.padding != null) return widget.padding as EdgeInsets;

    switch (widget.size) {
      case ButtonSize.small:
        return const EdgeInsets.symmetric(
          horizontal: AppTheme.spacingLg,
          vertical: AppTheme.spacingSm,
        );
      case ButtonSize.medium:
        return const EdgeInsets.symmetric(
          horizontal: AppTheme.spacing2xl,
          vertical: AppTheme.spacingLg,
        );
      case ButtonSize.large:
        return const EdgeInsets.symmetric(
          horizontal: AppTheme.spacing3xl,
          vertical: AppTheme.spacingXl,
        );
    }
  }

  double _getHeight() {
    if (widget.height != null) return widget.height!;

    switch (widget.size) {
      case ButtonSize.small:
        return 36;
      case ButtonSize.medium:
        return 48;
      case ButtonSize.large:
        return 56;
    }
  }

  double _getBorderRadius() {
    if (widget.borderRadius != null) return widget.borderRadius!;
    return AppTheme.radiusLg;
  }

  TextStyle _getTextStyle() {
    final baseStyle = switch (widget.size) {
      ButtonSize.small => AppTheme.labelMedium,
      ButtonSize.medium => AppTheme.titleMedium,
      ButtonSize.large => AppTheme.titleLarge,
    };

    return baseStyle.copyWith(
      fontWeight: FontWeight.w600,
      color: _getForegroundColor(),
    );
  }

  List<BoxShadow> _getBoxShadow() {
    final isEnabled = widget.onPressed != null && !widget.isLoading;

    if (!isEnabled ||
        widget.variant == ButtonVariant.ghost ||
        widget.variant == ButtonVariant.outline) {
      return [];
    }

    final shadowColor = _getBackgroundColor().withOpacity(0.3);

    if (_isHovered) {
      return [
        BoxShadow(
          color: shadowColor,
          blurRadius: 20,
          offset: const Offset(0, 8),
          spreadRadius: 0,
        ),
        ...AppTheme.shadowLg,
      ];
    }

    return [
      BoxShadow(
        color: shadowColor,
        blurRadius: 12,
        offset: const Offset(0, 4),
      ),
      ...AppTheme.shadowMd,
    ];
  }

  Border? _getBorder() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (widget.variant == ButtonVariant.outline) {
      return Border.all(
        color: _isHovered
            ? AppTheme.primaryIndigo
            : (isDark ? AppTheme.neutral600 : AppTheme.neutral300),
        width: _isHovered ? 2 : 1.5,
      );
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final isEnabled = widget.onPressed != null && !widget.isLoading;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedBuilder(
        animation: Listenable.merge([
          _scaleAnimation,
          _shimmerAnimation,
          _rippleAnimation,
        ]),
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOutCubic,
              width: widget.width,
              height: _getHeight(),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(_getBorderRadius()),
                gradient: widget.variant == ButtonVariant.primary &&
                        widget.gradient != null &&
                        isEnabled
                    ? widget.gradient
                    : (widget.variant == ButtonVariant.primary && isEnabled
                        ? AppTheme.primaryGradient
                        : null),
                color: widget.gradient == null ? _getBackgroundColor() : null,
                border: _getBorder(),
                boxShadow: _getBoxShadow(),
              ),
              child: Stack(
                children: [
                  
                  if (widget.showShimmer &&
                      widget.variant == ButtonVariant.primary &&
                      isEnabled)
                    Positioned.fill(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(_getBorderRadius()),
                        child: OverflowBox(
                          maxWidth: double.infinity,
                          child: Transform.translate(
                            offset: Offset(_shimmerAnimation.value * 200, 0),
                            child: Container(
                              width: 100,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.transparent,
                                    Colors.white.withOpacity(0.2),
                                    Colors.transparent,
                                  ],
                                  stops: const [0.0, 0.5, 1.0],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                  
                  if (_isPressed)
                    Positioned.fill(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(_getBorderRadius()),
                        child: AnimatedBuilder(
                          animation: _rippleAnimation,
                          builder: (context, child) {
                            return Container(
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(
                                  0.2 * (1 - _rippleAnimation.value),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                  
                  if (_isHovered &&
                      (widget.variant == ButtonVariant.secondary ||
                          widget.variant == ButtonVariant.outline ||
                          widget.variant == ButtonVariant.ghost))
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius:
                              BorderRadius.circular(_getBorderRadius()),
                          color: AppTheme.primaryIndigo.withOpacity(0.05),
                        ),
                      ),
                    ),

                  
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: isEnabled
                          ? () {
                              if (widget.useHapticFeedback) {
                                
                              }
                              setState(() => _isPressed = true);
                              _rippleController.forward().then((_) {
                                _rippleController.reset();
                                setState(() => _isPressed = false);
                              });
                              widget.onPressed?.call();
                            }
                          : null,
                      onTapDown:
                          isEnabled ? (_) => _scaleController.forward() : null,
                      onTapUp:
                          isEnabled ? (_) => _scaleController.reverse() : null,
                      onTapCancel:
                          isEnabled ? () => _scaleController.reverse() : null,
                      borderRadius: BorderRadius.circular(_getBorderRadius()),
                      child: Container(
                        padding: _getPadding(),
                        child: Center(
                          child: widget.isLoading
                              ? SizedBox(
                                  width:
                                      widget.size == ButtonSize.small ? 16 : 20,
                                  height:
                                      widget.size == ButtonSize.small ? 16 : 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      _getForegroundColor(),
                                    ),
                                  ),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (widget.icon != null) ...[
                                      Icon(
                                        widget.icon,
                                        size: widget.size == ButtonSize.small
                                            ? 16
                                            : 20,
                                        color: _getForegroundColor(),
                                      ),
                                      const SizedBox(width: AppTheme.spacingSm),
                                    ],
                                    Flexible(
                                      
                                      child: Text(
                                        widget.text,
                                        style: _getTextStyle(),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    if (widget.trailingIcon != null) ...[
                                      const SizedBox(width: AppTheme.spacingSm),
                                      Icon(
                                        widget.trailingIcon,
                                        size: widget.size == ButtonSize.small
                                            ? 16
                                            : 20,
                                        color: _getForegroundColor(),
                                      ),
                                    ],
                                  ],
                                ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
