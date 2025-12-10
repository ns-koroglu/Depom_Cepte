

import 'package:depom_cepte/core/models/product_model.dart';
import 'package:depom_cepte/core/models/requisition_model.dart';
import 'package:depom_cepte/core/providers/user_provider.dart';
import 'package:depom_cepte/core/services/database_service.dart';

import 'package:depom_cepte/core/services/notification_service.dart';
import 'package:depom_cepte/features/dashboard/screens/counter_staff_dashboard.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

class RequisitionSummaryScreen extends StatefulWidget {
  final Map<ProductModel, double> requestCart;
  const RequisitionSummaryScreen({super.key, required this.requestCart});

  @override
  State<RequisitionSummaryScreen> createState() =>
      _RequisitionSummaryScreenState();
}

class _RequisitionSummaryScreenState extends State<RequisitionSummaryScreen> {
  bool _isLoading = false;

  Future<void> _sendRequisition() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final currentUser = userProvider.user;
      if (currentUser == null) throw Exception("Kullanıcı bilgisi bulunamadı.");

      final dbService = DatabaseService();
      final batchId = const Uuid().v4();
      final requesterName =
          currentUser.name ?? currentUser.email ?? 'Bilinmiyor';

      
      final branchId = currentUser.branchId ?? '';

      for (var entry in widget.requestCart.entries) {
        final product = entry.key;
        final quantity = entry.value;
        final requisition = RequisitionModel(
          id: const Uuid().v4(),
          batchId: batchId,
          productId: product.id,
          productName: product.name,
          requestedQuantity: quantity,
          requestedByUid: currentUser.uid,
          requestedByName: requesterName,
          createdAt: DateTime.now(),
          status: RequisitionStatus.pending,
          
          branchId: branchId,
        );
        
        await dbService.addRequisition(requisition);
      }

      
      
      final notificationBody =
          '${widget.requestCart.length} kalem yeni malzeme isteği alındı.';
      final notificationService = NotificationService();

      await notificationService.sendNotificationToRole(
        title: 'Yeni Malzeme İsteği',
        body: notificationBody,
        targetRole: 'depo', 
        type: 'requisition_request',
        data: {
          'requisitionCount': widget.requestCart.length,
          'requestedBy': requesterName,
          'batchId': batchId,
        },
      );
      

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('İstek başarıyla gönderildi.'),
              backgroundColor: Colors.green),
        );
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
              builder: (context) => const CounterStaffDashboard()),
          (Route<dynamic> route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.requestCart.entries.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('İstek Özeti'),
      ),
      body: ListView.builder(
        itemCount: items.length,
        itemBuilder: (context, index) {
          final product = items[index].key;
          final quantity = items[index].value;
          return ListTile(
            title: Text(product.name),
            trailing: Text('$quantity ${product.unit}',
                style: const TextStyle(fontWeight: FontWeight.bold)),
          );
        },
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ElevatedButton.icon(
          onPressed: _isLoading ? null : _sendRequisition,
          icon: _isLoading ? const SizedBox.shrink() : const Icon(Icons.send),
          label: _isLoading
              ? const CircularProgressIndicator(color: Colors.white)
              : Text('${items.length} Kalem İsteği Gönder'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
      ),
    );
  }
}
