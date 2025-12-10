import 'package:depom_cepte/core/services/database_service.dart';
import 'package:depom_cepte/widgets/loading_widget.dart';
import 'package:depom_cepte/widgets/report_card.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

enum TimeRange { last7Days, last30Days, last90Days }

class ConsumptionChartWidget extends StatefulWidget {
  final String? branchId; 

  const ConsumptionChartWidget({super.key, this.branchId});

  @override
  State<ConsumptionChartWidget> createState() => _ConsumptionChartWidgetState();
}

class _ConsumptionChartWidgetState extends State<ConsumptionChartWidget> {
  final DatabaseService _dbService = DatabaseService();
  TimeRange _selectedRange = TimeRange.last7Days;
  Future<List<_ConsumptionData>>? _chartDataFuture;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  @override
  void didUpdateWidget(ConsumptionChartWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.branchId != widget.branchId) {
      _fetchData();
    }
  }

  void _fetchData() {
    setState(() {
      _chartDataFuture = _getConsumptionData();
    });
  }

  Future<List<_ConsumptionData>> _getConsumptionData() async {
    
    final snapshot =
        await _dbService.getConsumptionTransactions(branchId: widget.branchId);

    final Map<String, double> consumptionByDay = {};

    for (final transaction in snapshot) {
      final day = DateFormat('dd/MM').format(transaction.timestamp);
      consumptionByDay[day] =
          (consumptionByDay[day] ?? 0) + transaction.quantityChange.abs();
    }

    return consumptionByDay.entries
        .map((entry) => _ConsumptionData(entry.key, entry.value))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return ReportCard(
      title: 'Tüketim Grafiği${widget.branchId != null ? ' (Şube)' : ''}',
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text('Zaman Aralığı',
                    style: Theme.of(context).textTheme.titleMedium),
              ),
              const SizedBox(width: 8),
              DropdownButton<TimeRange>(
                value: _selectedRange,
                items: const [
                  DropdownMenuItem(
                      value: TimeRange.last7Days, child: Text('Son 7 Gün')),
                  DropdownMenuItem(
                      value: TimeRange.last30Days, child: Text('Son 30 Gün')),
                  DropdownMenuItem(
                      value: TimeRange.last90Days, child: Text('Son 90 Gün')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedRange = value;
                      _fetchData();
                    });
                  }
                },
              ),
            ],
          ),
          SizedBox(
            height: 250,
            child: FutureBuilder<List<_ConsumptionData>>(
              future: _chartDataFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LoadingWidget();
                }
                if (snapshot.hasError ||
                    !snapshot.hasData ||
                    snapshot.data!.isEmpty) {
                  return const Center(
                      child: Text('Bu periyot için veri bulunamadı.'));
                }

                return SfCartesianChart(
                  primaryXAxis: const CategoryAxis(),
                  series: <CartesianSeries<_ConsumptionData, String>>[
                    ColumnSeries<_ConsumptionData, String>(
                      dataSource: snapshot.data!,
                      xValueMapper: (_ConsumptionData data, _) => data.day,
                      yValueMapper: (_ConsumptionData data, _) => data.quantity,
                      dataLabelSettings:
                          const DataLabelSettings(isVisible: true),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ConsumptionData {
  _ConsumptionData(this.day, this.quantity);
  final String day;
  final double quantity;
}
