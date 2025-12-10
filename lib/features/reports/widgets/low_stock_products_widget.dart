

import 'package:depom_cepte/core/models/product_model.dart';
import 'package:depom_cepte/core/services/database_service.dart';
import 'package:depom_cepte/widgets/empty_state_widget.dart';
import 'package:depom_cepte/widgets/loading_widget.dart';
import 'package:depom_cepte/widgets/report_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:depom_cepte/core/providers/user_provider.dart';

class LowStockProductsWidget extends StatefulWidget {
  final String? branchId; 

  const LowStockProductsWidget({super.key, this.branchId});

  @override
  State<LowStockProductsWidget> createState() => _LowStockProductsWidgetState();
}

class _LowStockProductsWidgetState extends State<LowStockProductsWidget> {
  @override
  Widget build(BuildContext context) {
    final dbService = DatabaseService();
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    
    final currentBranchId =
        widget.branchId ?? userProvider.user?.branchId ?? '';

    return ReportCard(
      
      title:
          'Kritik Stoktaki Ürünler${widget.branchId != null ? ' (Şube)' : ''}',
      child: SizedBox(
        height: 200, 
        child: StreamBuilder<List<ProductModel>>(
          
          stream: dbService.getProductsStream(
              branchId: currentBranchId.isNotEmpty ? currentBranchId : null),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const LoadingWidget();
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return EmptyStateWidget(
                message: widget.branchId != null
                    ? 'Bu şube için ürün bulunamadı.'
                    : 'Ürün bulunamadı.',
                icon: Icons.inventory_2_outlined,
              );
            }

            final products = snapshot.data!;

            
            final lowStockProducts = products
                .where((product) => product.isLowStock)
                .toList()
              ..sort((a, b) => a.warehouseStock.compareTo(b.warehouseStock));

            if (lowStockProducts.isEmpty) {
              return EmptyStateWidget(
                message: widget.branchId != null
                    ? 'Bu şube için kritik stokta ürün yok.'
                    : 'Kritik stokta ürün yok.',
                icon: Icons.check_circle_outline,
              );
            }

            return ListView.builder(
              itemCount: lowStockProducts.length,
              itemBuilder: (context, index) {
                final product = lowStockProducts[index];
                return _buildLowStockItem(context, product);
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildLowStockItem(BuildContext context, ProductModel product) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4.0),
      child: ListTile(
        leading: const Icon(Icons.warning_amber, color: Colors.orange),
        title: Text(
          product.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('Mevcut Stok: ${product.totalStock}'),
        trailing: Chip(
          label: Text(
            'Min: ${product.minStock}',
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.red,
        ),
      ),
    );
  }
}
