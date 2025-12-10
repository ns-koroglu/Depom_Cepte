

import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';

import 'package:depom_cepte/core/theme/app_theme.dart';

class SummaryCard extends StatefulWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
  final bool showGradient;
  final bool useGlassmorphism;
  final String? subtitle;

  const SummaryCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.onTap,
    this.showGradient = true,
    this.useGlassmorphism = false,
    this.subtitle,
  });

  @override
  State<SummaryCard> createState() => _SummaryCardState();
}

class _SummaryCardState extends State<SummaryCard>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late AnimationController _shimmerController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _shimmerAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();

    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _shimmerController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.98,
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

    if (widget.showGradient) {
      _shimmerController.repeat();
    }
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedBuilder(
        animation: Listenable.merge([_scaleAnimation, _shimmerAnimation]),
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOutCubic,
              decoration: widget.useGlassmorphism
                  ? AppTheme.glassmorphism(
                      color: widget.color,
                      opacity: isDark ? 0.15 : 0.08,
                      borderRadius: BorderRadius.circular(AppTheme.radius3xl),
                    )
                  : BoxDecoration(
                      borderRadius: BorderRadius.circular(AppTheme.radius3xl),
                      gradient: widget.showGradient
                          ? LinearGradient(
                              colors: [
                                widget.color.withOpacity(isDark ? 0.15 : 0.08),
                                widget.color.withOpacity(isDark ? 0.08 : 0.03),
                                widget.color.withOpacity(isDark ? 0.05 : 0.01),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              stops: const [0.0, 0.5, 1.0],
                            )
                          : null,
                      color: widget.showGradient
                          ? null
                          : Theme.of(context).cardColor,
                      border: Border.all(
                        color: _isHovered
                            ? widget.color.withOpacity(0.3)
                            : widget.color.withOpacity(isDark ? 0.2 : 0.1),
                        width: _isHovered ? 1.5 : 1.0,
                      ),
                      boxShadow: _isHovered
                          ? [
                              BoxShadow(
                                color: widget.color.withOpacity(0.15),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                                spreadRadius: 0,
                              ),
                              BoxShadow(
                                color: Colors.black
                                    .withOpacity(isDark ? 0.3 : 0.08),
                                blurRadius: 15,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : AppTheme.shadowMd,
                    ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: widget.onTap,
                  onTapDown: (_) => _scaleController.forward(),
                  onTapUp: (_) => _scaleController.reverse(),
                  onTapCancel: () => _scaleController.reverse(),
                  borderRadius: BorderRadius.circular(AppTheme.radius3xl),
                  child: Stack(
                    children: [
                      
                      if (widget.showGradient && _isHovered)
                        Positioned.fill(
                          child: ClipRRect(
                            borderRadius:
                                BorderRadius.circular(AppTheme.radius3xl),
                            child: OverflowBox(
                              maxWidth: double.infinity,
                              child: Transform.translate(
                                offset:
                                    Offset(_shimmerAnimation.value * 100, 0),
                                child: Container(
                                  width: 100,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.transparent,
                                        widget.color.withOpacity(0.1),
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

                      
                      Padding(
                        padding: const EdgeInsets.all(AppTheme.spacing2xl),
                        child: Row(
                          children: [
                            
                            Container(
                              padding: const EdgeInsets.all(AppTheme.spacingLg),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    widget.color.withOpacity(0.15),
                                    widget.color.withOpacity(0.08),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius:
                                    BorderRadius.circular(AppTheme.radiusXl),
                                border: Border.all(
                                  color: widget.color.withOpacity(0.2),
                                  width: 1.0,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: widget.color.withOpacity(0.1),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Icon(
                                widget.icon,
                                color: widget.color,
                                size: 32,
                              ),
                            ),

                            const SizedBox(width: AppTheme.spacingXl),

                            
                            Expanded(
                              
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  
                                  AutoSizeText(
                                    widget.value,
                                    maxLines: 1,
                                    style: AppTheme.headlineMedium.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: widget.color,
                                      letterSpacing: -0.5,
                                    ),
                                  ),

                                  const SizedBox(height: AppTheme.spacingXs),

                                  
                                  AutoSizeText(
                                    widget.title,
                                    maxLines: 2,
                                    minFontSize: 12,
                                    style: AppTheme.bodyMedium.copyWith(
                                      color: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.color
                                          ?.withOpacity(0.8),
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.2,
                                    ),
                                  ),

                                  
                                  if (widget.subtitle != null) ...[
                                    const SizedBox(height: AppTheme.spacing2xs),
                                    AutoSizeText(
                                      widget.subtitle!,
                                      maxLines: 1,
                                      minFontSize: 10,
                                      style: AppTheme.bodySmall.copyWith(
                                        color: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.color
                                            ?.withOpacity(0.6),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),

                            
                            if (widget.onTap != null)
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding:
                                    const EdgeInsets.all(AppTheme.spacingSm),
                                decoration: BoxDecoration(
                                  color: widget.color
                                      .withOpacity(_isHovered ? 0.15 : 0.08),
                                  borderRadius:
                                      BorderRadius.circular(AppTheme.radiusSm),
                                ),
                                child: Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  color: widget.color
                                      .withOpacity(_isHovered ? 0.8 : 0.6),
                                  size: 16,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
