

import 'package:depom_cepte/core/providers/notification_provider.dart';
import 'package:depom_cepte/core/services/auth_service.dart';
import 'package:depom_cepte/core/services/fcm_service.dart';
import 'package:depom_cepte/core/theme/app_theme.dart';
import 'package:depom_cepte/features/products/screens/product_list_screen.dart';
import 'package:depom_cepte/features/reports/screens/reporting_screen.dart';
import 'package:depom_cepte/features/settings/screens/settings_screen.dart';
import 'package:depom_cepte/features/user_management/screens/user_list_screen.dart';
import 'package:depom_cepte/widgets/connectivity_banner.dart';
import 'package:depom_cepte/widgets/page_transitions.dart';
import 'package:depom_cepte/widgets/shared_notification_sheet.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final FcmService _fcmService = FcmService();
  @override
  void initState() {
    super.initState();
    _fcmService.initNotifications();
  }

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Yönetici Paneli'),
        actions: [
          
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const SettingsScreen())),
            tooltip: 'Ayarlar',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authService.signOut();
            },
            tooltip: 'Çıkış Yap',
          ),
        ],
      ),
      body: ListView(
        children: [
          const ConnectivityBanner(),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Yönetim Araçları',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Column(
                  children: [
                    _DashboardListItem(
                      icon: Icons.notifications,
                      label: 'Bildirimler',
                      color: AppTheme.accentAmber,
                      hasBadge: true,
                      onTap: () {
                        showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            builder: (context) {
                              
                              return const SharedNotificationSheet(
                                targetType: 'admin',
                                title: 'Yönetici Bildirimleri',
                              );
                            });
                      },
                    ),
                    const SizedBox(height: 16),
                    _DashboardListItem(
                      icon: Icons.inventory_2_rounded,
                      label: 'Ürün Yönetimi',
                      color: AppTheme.primaryIndigo,
                      onTap: () => Navigator.of(context)
                          .pushModern(const ProductListScreen()),
                    ),
                    const SizedBox(height: 16),
                    _DashboardListItem(
                      icon: Icons.people_rounded,
                      label: 'Kullanıcı Yönetimi',
                      color: AppTheme.accentViolet,
                      onTap: () => Navigator.of(context)
                          .pushModern(const UserListScreen()),
                    ),
                    const SizedBox(height: 16),
                    _DashboardListItem(
                      icon: Icons.analytics_rounded,
                      label: 'Raporlar',
                      color: AppTheme.accentEmerald,
                      onTap: () => Navigator.of(context)
                          .pushModern(const ReportingScreen()),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


class _DashboardListItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool hasBadge;

  const _DashboardListItem({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.hasBadge = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      icon,
                      size: 28,
                      color: color,
                    ),
                  ),
                  if (hasBadge)
                    Consumer<NotificationProvider>(
                      builder: (context, provider, child) {
                        final unreadCount = provider.getCountForRole('admin');
                        if (unreadCount == 0) return const SizedBox.shrink();
                        return Positioned(
                          right: 0,
                          top: 0,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: Theme.of(context).cardColor, width: 2),
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 16,
                              minHeight: 16,
                            ),
                            child: Text(
                              unreadCount > 9 ? '9+' : '$unreadCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).textTheme.titleLarge?.color,
                      ),
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: color,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
