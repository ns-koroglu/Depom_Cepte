

import 'package:depom_cepte/core/models/product_model.dart';
import 'package:depom_cepte/core/services/database_service.dart';
import 'package:depom_cepte/widgets/loading_widget.dart';
import 'package:depom_cepte/widgets/report_card.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:depom_cepte/core/providers/user_provider.dart';

class CostAnalysisWidget extends StatefulWidget {
  final String? branchId;

  const CostAnalysisWidget({super.key, this.branchId});

  @override
  State<CostAnalysisWidget> createState() => _CostAnalysisWidgetState();
}

class _CostAnalysisWidgetState extends State<CostAnalysisWidget> {
  @override
  Widget build(BuildContext context) {
    final dbService = DatabaseService();
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    final currentBranchId =
        widget.branchId ?? userProvider.user?.branchId ?? '';

    final currencyFormatter =
        NumberFormat.currency(locale: 'tr_TR', symbol: '₺');

    return ReportCard(
      title:
          'Depo Envanter Maliyeti${widget.branchId != null ? ' (Şube)' : ''}',
      child: FutureBuilder<List<ProductModel>>(
        future: dbService.getProducts(
            branchId: currentBranchId.isNotEmpty ? currentBranchId : null),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingWidget(message: 'Maliyet hesaplanıyor...');
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return const Text('Veri alınamadı.');
          }

          final products = snapshot.data!;

          double warehouseValue = 0;
          for (final product in products) {
            final price = product.purchasePrice ?? 0.0;
            warehouseValue += product.warehouseStock * price;
          }

          if (products.isEmpty) {
            return Center(
              child: Text(
                widget.branchId != null
                    ? 'Bu şube için ürün bulunamadı.'
                    : 'Ürün bulunamadı.',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            );
          }

          return _buildCostTile(
            context: context,
            title: 'Depo Toplam Değeri',
            value: currencyFormatter.format(warehouseValue),
            isTotal: true,
          );
        },
      ),
    );
  }

  Widget _buildCostTile({
    required BuildContext context,
    required String title,
    required String value,
    bool isTotal = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: isTotal
              ? Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold)
              : Theme.of(context).textTheme.bodyLarge,
        ),
        Text(
          value,
          style: isTotal
              ? Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColor)
              : Theme.of(context).textTheme.bodyLarge,
        ),
      ],
    );
  }
}
