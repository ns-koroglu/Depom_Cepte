

import 'package:depom_cepte/core/providers/notification_provider.dart';
import 'package:depom_cepte/core/services/auth_service.dart';
import 'package:depom_cepte/core/services/database_service.dart';
import 'package:depom_cepte/features/products/screens/product_list_screen.dart';
import 'package:depom_cepte/features/requisitions/screens/pending_requisitions_screen.dart';
import 'package:depom_cepte/widgets/category_pie_chart.dart';
import 'package:depom_cepte/widgets/report_card.dart';
import 'package:depom_cepte/widgets/summary_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class WarehouseStaffDashboard extends StatefulWidget {
  const WarehouseStaffDashboard({super.key});

  @override
  State<WarehouseStaffDashboard> createState() =>
      _WarehouseStaffDashboardState();
}

class _WarehouseStaffDashboardState extends State<WarehouseStaffDashboard> {
  final AuthService _authService = AuthService();
  final DatabaseService _dbService = DatabaseService();

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    
    

    return Scaffold(
      appBar: AppBar(
        title: const Text('Depo Paneli'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _authService.signOut(),
            tooltip: 'Çıkış Yap',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          FutureBuilder<Map<String, dynamic>>(
            future: _dbService.getDashboardSummary('current_user_id'),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting ||
                  !snapshot.hasData) {
                return Column(
                  children: [
                    const SummaryCard(
                        title: 'Toplam Ürün',
                        value: '-',
                        icon: Icons.inventory_2_outlined,
                        color: Colors.grey),
                    const SizedBox(height: 16),
                    Consumer<NotificationProvider>(
                      builder: (context, provider, child) {
                        final count = provider.getCountForRole('depo');
                        return _buildSummaryCardWithBadge(
                          title: 'Bekleyen İstekler',
                          value: '-',
                          icon: Icons.pending_actions,
                          color: Colors.grey,
                          badgeCount: count,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const PendingRequisitionsScreen(),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ],
                );
              }
              final summary = snapshot.data!;
              return Column(
                children: [
                  SummaryCard(
                    title: 'Toplam Ürün',
                    value: summary['total_products'].toString(),
                    icon: Icons.inventory_2_outlined,
                    color: Colors.blue,
                  ),
                  const SizedBox(height: 16),
                  
                  
                  _buildSummaryCardWithBadge(
                    title: 'Bekleyen İstekler',
                    value: summary['pending_requisitions'].toString(),
                    icon: Icons.pending_actions,
                    color: Colors.orange,
                    
                    badgeCount: (summary['pending_requisitions'] as int?) ?? 0,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              const PendingRequisitionsScreen(),
                        ),
                      );
                    },
                  ),
                  
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            icon: const Icon(Icons.list_alt),
            label: const Text('Tüm Envanteri Yönet'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              textStyle: const TextStyle(fontSize: 18),
              minimumSize: const Size(double.infinity, 50),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const ProductListScreen()),
              );
            },
          ),
          const SizedBox(height: 24),
          const ReportCard(
            title: 'Ürünlerin Kategorilere Göre Dağılımı',
            child: SizedBox(
              height: 300,
              child: CategoryPieChart(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCardWithBadge({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required int badgeCount,
    required VoidCallback onTap,
  }) {
    return Stack(
      children: [
        SummaryCard(
          title: title,
          value: value,
          icon: icon,
          color: color,
          onTap: onTap,
        ),
        if (badgeCount > 0)
          Positioned(
            right: 8,
            top: 8,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(12),
              ),
              constraints: const BoxConstraints(
                minWidth: 24,
                minHeight: 24,
              ),
              child: Text(
                badgeCount > 99 ? '99+' : '$badgeCount',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }
}
