

import 'package:depom_cepte/core/services/analytics_service.dart';
import 'package:depom_cepte/core/services/platform_pdf_service.dart';
import 'package:depom_cepte/features/reports/widgets/consumption_chart_widget.dart';
import 'package:depom_cepte/features/reports/widgets/cost_analysis_widget.dart';
import 'package:depom_cepte/features/reports/widgets/fulfillment_stats_widget.dart';
import 'package:depom_cepte/features/reports/widgets/low_stock_products_widget.dart';
import 'package:depom_cepte/widgets/category_pie_chart.dart';
import 'package:depom_cepte/widgets/report_card.dart';
import 'package:flutter/material.dart';

class ReportingScreen extends StatefulWidget {
  final String? branchId;

  const ReportingScreen({super.key, this.branchId});

  @override
  State<ReportingScreen> createState() => _ReportingScreenState();
}

class _ReportingScreenState extends State<ReportingScreen> {
  final AnalyticsService _analyticsService = AnalyticsService();
  bool _isPdfLoading = false;

  void _generatePdfReport() async {
    setState(() {
      _isPdfLoading = true;
    });
    try {
      await PlatformPdfService.generateAndShareStockPdf(
          branchId: widget.branchId);
      await _analyticsService.logReportGenerated(
          reportType: 'stock_status_pdf');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('PDF başarıyla oluşturuldu ve indirildi!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('PDF oluşturulurken hata: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isPdfLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isWideScreen = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      appBar: AppBar(
        title: Text(
            'Raporlar ve Analizler${widget.branchId != null ? ' (Şube)' : ''}'),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              CostAnalysisWidget(branchId: widget.branchId),
              const SizedBox(height: 24),
              isWideScreen
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            child: LowStockProductsWidget(
                                branchId: widget.branchId),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: SingleChildScrollView(
                            child: FulfillmentStatsWidget(
                                branchId: widget.branchId),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        LowStockProductsWidget(branchId: widget.branchId),
                        const SizedBox(height: 16),
                        FulfillmentStatsWidget(branchId: widget.branchId),
                      ],
                    ),
              const SizedBox(height: 24),
              ConsumptionChartWidget(branchId: widget.branchId),
              const SizedBox(height: 24),
              ReportCard(
                title:
                    'Kategori Dağılımı ve Rapor${widget.branchId != null ? ' (Şube)' : ''}',
                child: Column(
                  children: [
                    SizedBox(
                      height: 300,
                      child: CategoryPieChart(branchId: widget.branchId),
                    ),
                    const Divider(height: 32),
                    _isPdfLoading
                        ? const Center(child: CircularProgressIndicator())
                        : ElevatedButton.icon(
                            onPressed: _generatePdfReport,
                            icon: const Icon(Icons.picture_as_pdf),
                            label: Text(
                                'Stok Durum Raporunu Dışa Aktar${widget.branchId != null ? ' (Şube)' : ''}'),
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 40),
                            ),
                          ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
