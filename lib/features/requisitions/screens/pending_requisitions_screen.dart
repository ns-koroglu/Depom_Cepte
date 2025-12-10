

import 'package:depom_cepte/core/models/requisition_model.dart';
import 'package:depom_cepte/core/models/user_model.dart'; 
import 'package:depom_cepte/core/services/database_service.dart';
import 'package:depom_cepte/features/requisitions/screens/fulfill_requisition_screen.dart';
import 'package:depom_cepte/widgets/empty_state_widget.dart';
import 'package:depom_cepte/widgets/loading_widget.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';


class PendingRequisitionsScreen extends StatefulWidget {
  const PendingRequisitionsScreen({super.key});

  @override
  State<PendingRequisitionsScreen> createState() =>
      _PendingRequisitionsScreenState();
}

class _PendingRequisitionsScreenState extends State<PendingRequisitionsScreen> {
  final dbService = DatabaseService();
  late Future<Map<String, UserModel>> _usersMapFuture;

  @override
  void initState() {
    super.initState();
    _usersMapFuture = _getUsersMap();
  }

  
  Future<Map<String, UserModel>> _getUsersMap() async {
    final users = await dbService.getUsers();
    return {for (var user in users) user.uid: user};
  }

  

  
  String _getRequesterName(
      RequisitionModel requisition, Map<String, UserModel> usersMap) {
    
    if (requisition.requestedByName != null &&
        requisition.requestedByName!.isNotEmpty) {
      return 'İsteyen: ${requisition.requestedByName!}';
    }
    
    final user = usersMap[requisition.requestedByUid];
    if (user != null) {
      return 'İsteyen: ${user.name ?? user.email}';
    }
    
    return 'İsteyen: Bilinmiyor';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bekleyen Malzeme İstekleri'),
      ),
      
      body: FutureBuilder<Map<String, UserModel>>(
        future: _usersMapFuture,
        builder: (context, usersSnapshot) {
          if (usersSnapshot.connectionState == ConnectionState.waiting) {
            return const LoadingWidget(message: 'Kullanıcılar yükleniyor...');
          }
          if (usersSnapshot.hasError) {
            return Center(child: Text('Hata: ${usersSnapshot.error}'));
          }

          final usersMap = usersSnapshot.data ?? {};

          return StreamBuilder<List<RequisitionModel>>(
            stream: Stream.periodic(const Duration(seconds: 2))
                .asyncMap((_) => dbService.getPendingRequisitions()),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const LoadingWidget();
              }
              if (snapshot.hasError) {
                return Center(child: Text('Hata: ${snapshot.error}'));
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const EmptyStateWidget(
                    message: 'Bekleyen malzeme isteği bulunmuyor.');
              }

              final requisitions = snapshot.data!;
              final groupedRequisitions = _groupByTime(requisitions);
              final timeGroups = groupedRequisitions.entries.toList()
                ..sort((a, b) => b.key.compareTo(a.key));

              return ListView.builder(
                padding: const EdgeInsets.all(8.0),
                itemCount: timeGroups.length,
                itemBuilder: (context, index) {
                  final timeGroup = timeGroups[index];
                  final firstReqInGroup = timeGroup.value.first;
                  final totalItems = timeGroup.value.length;

                  
                  final requesterName =
                      _getRequesterName(firstReqInGroup, usersMap);

                  return Card(
                    elevation: 2,
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    child: ExpansionTile(
                      title: Text(
                        'İstek Grubu ($totalItems Kalem)',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(requesterName), 
                          Text('Tarih: ${_formatTimeGroup(timeGroup.key)}'),
                        ],
                      ),
                      leading: const Icon(Icons.inventory, color: Colors.blue),
                      children: [
                        ...timeGroup.value.map((req) {
                          final itemRequesterName =
                              _getRequesterName(req, usersMap);
                          return ListTile(
                            title: Text(req.productName),
                            subtitle: Text(
                              itemRequesterName,
                              style: const TextStyle(fontSize: 12),
                            ),
                            trailing: Text(
                              '${req.requestedQuantity} Adet',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w500),
                            ),
                          );
                        }),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.shopping_cart),
                            label: const Text('Malzemeleri Tedarik Et'),
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 40),
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      FulfillRequisitionScreen(
                                    requisitions: timeGroup.value,
                                  ),
                                ),
                              );
                            },
                          ),
                        )
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  
  
  Map<String, List<RequisitionModel>> _groupByTime(
      List<RequisitionModel> requisitions) {
    final Map<String, List<RequisitionModel>> groupedRequisitions = {};

    for (var req in requisitions) {
      final timeKey = _getTimeGroupKey(req.createdAt);

      if (!groupedRequisitions.containsKey(timeKey)) {
        groupedRequisitions[timeKey] = [];
      }

      groupedRequisitions[timeKey]!.add(req);
    }

    return groupedRequisitions;
  }

  String _getTimeGroupKey(DateTime dateTime) {
    final minutes = dateTime.minute;
    final fiveMinuteBlock = (minutes / 5).floor() * 5;

    return DateFormat('yyyyMMddHH').format(dateTime) +
        fiveMinuteBlock.toString().padLeft(2, '0');
  }

  String _formatTimeGroup(String timeKey) {
    try {
      final year = int.parse(timeKey.substring(0, 4));
      final month = int.parse(timeKey.substring(4, 6));
      final day = int.parse(timeKey.substring(6, 8));
      final hour = int.parse(timeKey.substring(8, 10));
      final minute = int.parse(timeKey.substring(10, 12));

      final groupTime = DateTime(year, month, day, hour, minute);
      return DateFormat('dd/MM/yyyy HH:mm').format(groupTime);
    } catch (e) {
      return timeKey;
    }
  }
}
