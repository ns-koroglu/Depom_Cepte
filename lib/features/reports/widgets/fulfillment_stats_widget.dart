

import 'package:depom_cepte/core/services/database_service.dart';
import 'package:depom_cepte/widgets/report_card.dart';
import 'package:flutter/material.dart';

class FulfillmentStatsWidget extends StatefulWidget {
  final String? branchId; 

  const FulfillmentStatsWidget({super.key, this.branchId});

  @override
  State<FulfillmentStatsWidget> createState() => _FulfillmentStatsWidgetState();
}

class _FulfillmentStatsWidgetState extends State<FulfillmentStatsWidget> {
  final DatabaseService _dbService = DatabaseService();
  
  Future<Map<String, double>>? _averageTimesFuture;

  @override
  void initState() {
    super.initState();
    _calculateAverageTimes();
  }

  @override
  void didUpdateWidget(FulfillmentStatsWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.branchId != widget.branchId) {
      _calculateAverageTimes();
    }
  }

  void _calculateAverageTimes() {
    setState(() {
      _averageTimesFuture = _getAverageFulfillmentTimesByUser();
    });
  }

  
  Future<Map<String, double>> _getAverageFulfillmentTimesByUser() async {
    try {
      
      final requisitions =
          await _dbService.getCompletedRequisitions(branchId: widget.branchId);

      
      final users = await _dbService.getUsers(branchId: widget.branchId);

      final userMap = {
        for (var user in users)
          user.uid: user.name ?? user.email ?? 'Bilinmeyen'
      };

      final Map<String, List<int>> durationsByUser = {};

      for (final req in requisitions) {
        if (req.fulfilledAt != null && req.fulfilledByUid != null) {
          final difference =
              req.fulfilledAt!.difference(req.createdAt).inMinutes;
          final userName =
              userMap[req.fulfilledByUid!] ?? 'Bilinmeyen Kullanıcı';

          if (durationsByUser.containsKey(userName)) {
            durationsByUser[userName]!.add(difference);
          } else {
            durationsByUser[userName] = [difference];
          }
        }
      }

      final Map<String, double> averageTimes = {};
      durationsByUser.forEach((userName, durations) {
        final totalMinutes = durations.reduce((a, b) => a + b);
        averageTimes[userName] = totalMinutes / durations.length;
      });

      return averageTimes;
    } catch (e) {
      debugPrint("Operasyon hızı hesaplanırken hata: $e");
      return {};
    }
  }

  @override
  Widget build(BuildContext context) {
    return ReportCard(
      title:
          'Personele Göre Operasyon Hızı${widget.branchId != null ? ' (Şube)' : ''}',
      child: FutureBuilder<Map<String, double>>(
        future: _averageTimesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError ||
              !snapshot.hasData ||
              snapshot.data!.isEmpty) {
            return const Center(
                child: Text("Rapor için yeterli veri bulunamadı."));
          }

          final averageTimes = snapshot.data!;
          final sortedEntries = averageTimes.entries.toList()
            ..sort((a, b) => a.value.compareTo(b.value));

          
          return Column(
            children: sortedEntries.map((entry) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(entry.key,
                          style: Theme.of(context).textTheme.bodyLarge,
                          overflow: TextOverflow.ellipsis),
                    ),
                    Text(
                      '${entry.value.toStringAsFixed(1)} dk',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                    ),
                  ],
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
