

import 'package:depom_cepte/core/models/category_model.dart';
import 'package:depom_cepte/core/models/product_model.dart';
import 'package:depom_cepte/core/services/database_service.dart';
import 'package:depom_cepte/widgets/loading_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

class CategoryPieChart extends StatefulWidget {
  final String? branchId; 

  const CategoryPieChart({super.key, this.branchId});

  @override
  State<CategoryPieChart> createState() => _CategoryPieChartState();
}

class _CategoryPieChartState extends State<CategoryPieChart> {
  @override
  Widget build(BuildContext context) {
    return kIsWeb ? _buildOnlineChart() : _buildOfflineFirstChart();
  }

  Widget _buildOnlineChart() {
    final dbService = DatabaseService();
    return FutureBuilder<List<dynamic>>(
      
      future: Future.wait([
        dbService.getProducts(branchId: widget.branchId),
        dbService.getCategories(branchId: widget.branchId),
      ]),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingWidget(message: 'Grafik verisi yükleniyor...');
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return const Center(child: Text('Veri yüklenemedi.'));
        }

        final products = snapshot.data![0] as List<ProductModel>;
        final categories = snapshot.data![1] as List<CategoryModel>;

        final categoryMap = {
          for (var category in categories) category.id: category.name
        };

        return _buildChart(products, categoryMap);
      },
    );
  }

  Widget _buildOfflineFirstChart() {
    final dbService = DatabaseService();
    return Column(
      children: [
        
        StreamBuilder<List<CategoryModel>>(
          
          stream: dbService.getCategoriesStream(branchId: widget.branchId),
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              final categoriesFromDb = snapshot.data!;
              final categoriesBox = Hive.box<CategoryModel>('categories');

              
              final filteredCategories = widget.branchId != null
                  ? categoriesFromDb
                      .where((c) => c.branchId == widget.branchId)
                      .toList()
                  : categoriesFromDb;

              final Map<String, CategoryModel> categoryMap = {
                for (var c in filteredCategories) c.id: c
              };
              
              categoriesBox.putAll(categoryMap);
            }
            return const SizedBox.shrink(); 
          },
        ),
        
        Expanded(
          child: ValueListenableBuilder(
            valueListenable: Hive.box<ProductModel>('products').listenable(),
            builder: (context, Box<ProductModel> productBox, _) {
              
              final products = widget.branchId != null
                  ? productBox.values
                      .where((p) => p.branchId == widget.branchId)
                      .toList()
                  : productBox.values.toList();

              final categoryBox = Hive.box<CategoryModel>('categories');

              
              final filteredCategories = widget.branchId != null
                  ? categoryBox.values
                      .where((c) => c.branchId == widget.branchId)
                      .toList()
                  : categoryBox.values.toList();

              final categoryMap = {
                for (var cat in filteredCategories) cat.id: cat.name
              };

              
              if (products.isEmpty) {
                return Center(
                    child: Text(widget.branchId != null
                        ? 'Bu şube için ürün verisi yok.'
                        : 'Grafik için ürün verisi yok.'));
              }

              return _buildChart(products, categoryMap);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildChart(
      List<ProductModel> products, Map<String, String> categoryMap) {
    if (products.isEmpty) {
      return Center(
          child: Text(widget.branchId != null
              ? 'Bu şube için ürün verisi yok.'
              : 'Grafik için ürün verisi yok.'));
    }

    final Map<String, int> categoryCounts = {};
    for (var product in products) {
      final categoryName =
          categoryMap[product.categoryId] ?? 'Bilinmeyen Kategori';
      categoryCounts[categoryName] = (categoryCounts[categoryName] ?? 0) + 1;
    }

    final chartData = categoryCounts.entries
        .map((entry) => _ChartData(entry.key, entry.value.toDouble()))
        .toList();

    
    if (chartData.isEmpty) {
      return Center(
          child: Text(widget.branchId != null
              ? 'Bu şube için kategori verisi yok.'
              : 'Kategori verisi yok.'));
    }

    return SfCircularChart(
      
      legend: const Legend(
          isVisible: true, overflowMode: LegendItemOverflowMode.wrap),
      series: <CircularSeries<_ChartData, String>>[
        PieSeries<_ChartData, String>(
          dataSource: chartData,
          xValueMapper: (_ChartData data, _) => data.category,
          yValueMapper: (_ChartData data, _) => data.count,
          dataLabelSettings: const DataLabelSettings(isVisible: true),
        ),
      ],
    );
  }
}

class _ChartData {
  _ChartData(this.category, this.count);
  final String category;
  final double count;
}
