

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:depom_cepte/core/models/product_model.dart';
import 'package:depom_cepte/core/models/requisition_model.dart';
import 'package:depom_cepte/core/models/transaction_model.dart';

class StockRepository {
  StockRepository();

  Future<void> createRequisition({
    required ProductModel product,
    required int quantity,
    required BuildContext context,
  }) async {
    final supabase = Supabase.instance.client;
    final currentUser = supabase.auth.currentUser;

    if (currentUser == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('İstek oluşturmak için giriş yapmalısınız.')),
        );
      }
      return;
    }

    try {
      final userProfileResponse = await supabase
          .from('users')
          .select('full_name, branch_id')
          .eq('id', currentUser.id)
          .single();

      final userName =
          userProfileResponse['full_name'] as String? ?? 'Bilinmeyen Kullanıcı';
      final branchId = userProfileResponse['branch_id'] as String? ?? '';

      if (branchId.isEmpty) {
        throw Exception('Kullanıcının şube bilgisi bulunamadı');
      }

      final requisitionId = const Uuid().v4();
      final requisitionData = RequisitionModel(
        id: requisitionId,
        productId: product.id,
        productName: product.name,
        requestedQuantity: quantity.toDouble(),
        requestedByUid: currentUser.id,
        createdAt: DateTime.now(),
        status: RequisitionStatus.pending,
        requestedByName: userName,
        branchId: branchId, 
      );

      final requisitionMap = {
        'id': requisitionData.id,
        'product_id': requisitionData.productId,
        'product_name': requisitionData.productName,
        'requested_quantity': requisitionData.requestedQuantity,
        'requested_by_uid': requisitionData.requestedByUid,
        'created_at': requisitionData.createdAt.toIso8601String(),
        'status': requisitionData.status.name,
        'requested_by_name': requisitionData.requestedByName,
        'branch_id': requisitionData.branchId, 
      };

      await supabase.from('requisitions').insert(requisitionMap);
      debugPrint('Requisition inserted: ${jsonEncode(requisitionMap)}');

      final notificationData = {
        'title': 'Yeni Malzeme İsteği',
        'body': '${product.name} için $quantity adet istek geldi',
        'type': 'requisition',
        'target_role': 'depo',
        'is_read': false,
        'data': {
          'product_id': product.id,
          'product_name': product.name,
          'requested_by': currentUser.id,
          'requisition_id': requisitionId,
          'requested_quantity': quantity,
          'branch_id': branchId,
        },
      };

      final response = await supabase.functions.invoke(
        'send-notification',
        body: notificationData,
      );

      if (response.status == 200) {
        debugPrint(
            'Push notification sent successfully: ${jsonEncode(response.data)}');
      } else {
        
        final errorBody = response.data;
        debugPrint(
            'Failed to send push notification. Status: ${response.status}, Body: $errorBody');
        throw Exception('Failed to send push notification: $errorBody');
      }
    } catch (e) {
      debugPrint('❌ İstek oluşturma ve bildirim hatası: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> performStockTransaction({
    required ProductModel product,
    required double quantityChange,
    required TransactionType type,
    required String warehouseId,
    String? notes,
    required BuildContext context,
  }) async {
    final supabase = Supabase.instance.client;
    final currentUser = supabase.auth.currentUser;

    if (currentUser == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('İşlem yapmak için giriş yapmalısınız.')),
        );
      }
      return;
    }

    try {
      final productResponse = await supabase
          .from('products')
          .select('warehouse_stock, counter_stock')
          .eq('id', product.id)
          .single();

      final currentWarehouseStock =
          (productResponse['warehouse_stock'] as num).toDouble();
      final currentCounterStock =
          (productResponse['counter_stock'] as num).toDouble();

      double newStockQuantity;
      Map<String, dynamic> stockUpdate;

      if (warehouseId == 'warehouse') {
        newStockQuantity = currentWarehouseStock + quantityChange;
        stockUpdate = {'warehouse_stock': newStockQuantity};
      } else if (warehouseId == 'counter') {
        newStockQuantity = currentCounterStock + quantityChange;
        stockUpdate = {'counter_stock': newStockQuantity};
      } else {
        throw Exception("Geçersiz depo ID: $warehouseId");
      }

      final transaction = TransactionModel(
        id: const Uuid().v4(),
        productId: product.id,
        quantityChange: quantityChange,
        newStockQuantity: newStockQuantity,
        timestamp: DateTime.now(),
        userId: currentUser.id,
        type: type,
        notes: notes,
        warehouseId: warehouseId,
      );

      await supabase.from('transactions').insert(transaction.toMap());

      await supabase.from('products').update(stockUpdate).eq('id', product.id);

      debugPrint(
          'Stok işlemi başarılı: ${type.name}, Miktar: $quantityChange, Depo: $warehouseId');

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Stok başarıyla güncellendi.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint('❌ Stok işlemi hatası: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Stok güncelleme hatası: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
