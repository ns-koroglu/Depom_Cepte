

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:depom_cepte/core/theme/app_theme.dart';

class ReportCard extends StatelessWidget {
  final Widget child;
  final String? title;
  final EdgeInsetsGeometry? padding;
  final Color? borderColor;
  final double? elevation;

  const ReportCard({
    super.key,
    required this.child,
    this.title,
    this.padding,
    this.borderColor,
    this.elevation,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final effectiveBorderColor = borderColor ??
        (isDark
            ? (kIsWeb ? Colors.grey[700] : Colors.grey[600])
            : (kIsWeb ? Colors.grey[200] : Colors.grey[300]));
    final effectiveElevation =
        elevation ?? (isDark ? (kIsWeb ? 2 : 3) : (kIsWeb ? 1 : 2));

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: effectiveBorderColor!,
          width: kIsWeb ? 0.8 : 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.1),
            blurRadius: effectiveElevation * 2,
            offset: Offset(0, effectiveElevation),
          ),
          BoxShadow(
            color: effectiveBorderColor.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primaryBlue.withOpacity(0.05),
                    AppTheme.primaryBlue.withOpacity(0.02),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBlue.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.analytics_rounded,
                      color: AppTheme.primaryBlue,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    
                    child: Text(
                      title!,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppTheme.primaryBlue,
                          ),
                    ),
                  ),
                ],
              ),
            ),
            Divider(
              height: 1,
              color: effectiveBorderColor.withOpacity(0.3),
            ),
          ],
          Padding(
            padding: padding ?? const EdgeInsets.all(16.0),
            child: child,
          ),
        ],
      ),
    );
  }
}
