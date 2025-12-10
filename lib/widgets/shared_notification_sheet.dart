

import 'package:depom_cepte/core/models/notification_model.dart';
import 'package:depom_cepte/core/providers/notification_provider.dart';
import 'package:depom_cepte/core/services/database_service.dart';
import 'package:depom_cepte/core/services/notification_navigation_service.dart';
import 'package:depom_cepte/core/theme/app_theme.dart';
import 'package:depom_cepte/widgets/empty_state_widget.dart';
import 'package:depom_cepte/widgets/loading_widget.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SharedNotificationSheet extends StatefulWidget {
  final String targetType;
  final String title;

  const SharedNotificationSheet({
    super.key,
    required this.targetType,
    required this.title,
  });

  @override
  State<SharedNotificationSheet> createState() =>
      _SharedNotificationSheetState();
}

class _SharedNotificationSheetState extends State<SharedNotificationSheet> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<NotificationProvider>(context, listen: false)
          .markNotificationsAsRead(widget.targetType);
    });
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      maxChildSize: 0.9,
      minChildSize: 0.5,
      expand: false,
      builder: (context, scrollController) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 12, 16),
              child: Row(
                children: [
                  Icon(Icons.notifications_active_outlined,
                      color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 12),
                  Text(
                    widget.title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            
            Expanded(
              child: FutureBuilder<List<NotificationModel>>(
                future: DatabaseService()
                    .getAllNotificationsStream()
                    .first, 
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const LoadingWidget(message: "Yükleniyor...");
                  }

                  final allNotifications = (snapshot.data ?? []);

                  
                  
                  final notifications = allNotifications
                      .where((n) =>
                          n.targetRole == widget.targetType &&
                          (n.type == 'critical_stock' ||
                              n.type == 'report_generated'))
                      .toList()
                    ..sort((a, b) => b.createdAt.compareTo(
                        a.createdAt)); 
                  

                  if (notifications.isEmpty) {
                    return const EmptyStateWidget(
                      icon: Icons.notifications_off_outlined,
                      message: 'Gösterilecek bildirim yok.',
                    );
                  }

                  return ListView.separated(
                    controller: scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: notifications.length,
                    separatorBuilder: (context, index) =>
                        const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final notification = notifications[index];
                      final iconColor =
                          _getNotificationColor(notification.type);
                      return Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () =>
                              _handleNotificationTap(context, notification),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: iconColor.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    _getNotificationIcon(notification.type),
                                    color: iconColor,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        notification.title,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        notification.body,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              color: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall
                                                  ?.color,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 16),
                                
                                Text(
                                  _formatDate(notification.createdAt),
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: Colors.grey.shade600,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getNotificationIcon(String? type) {
    switch (type) {
      case 'requisition_request':
        return Icons.shopping_cart_checkout_rounded;
      case 'delivery_ready':
        return Icons.local_shipping_outlined;
      case 'delivery_received':
        return Icons.check_circle_outline_rounded;
      case 'critical_stock':
        return Icons.warning_amber_rounded;
      case 'report_generated': 
        return Icons.analytics_outlined;
      case 'test':
        return Icons.bug_report_outlined;
      default:
        return Icons.info_outline_rounded;
    }
  }

  Color _getNotificationColor(String? type) {
    
    switch (type) {
      case 'requisition_request':
        return AppTheme.primaryIndigo;
      case 'delivery_ready':
      case 'delivery_received':
        return AppTheme.accentEmerald;
      case 'critical_stock':
        return AppTheme.accentRose;
      case 'report_generated': 
        return AppTheme.accentCyan;
      case 'test':
        return AppTheme.accentViolet;
      default:
        return AppTheme.neutral500;
    }
  }

  String _formatDate(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);
    if (difference.inDays > 0) {
      return '${difference.inDays}g';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}s';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}d';
    } else {
      return 'Şimdi';
    }
  }

  void _handleNotificationTap(
      BuildContext context, NotificationModel notification) {
    final navigationService =
        Provider.of<NotificationNavigationService>(context, listen: false);
    Navigator.pop(context);
    navigationService.handleNotificationTap(notification.toMap());
  }
}
