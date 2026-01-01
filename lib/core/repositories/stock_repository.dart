import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:depom_cepte/core/models/product_model.dart';
import 'package:depom_cepte/core/models/requisition_model.dart';
import 'package:depom_cepte/core/models/transaction_model.dart';

class StockRepository {
  StockRepository();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFunctions _functions = FirebaseFunctions.instance;

  Future<void> createRequisition({
    required ProductModel product,
    required int quantity,
    required BuildContext context,
  }) async {
    final currentUser = _auth.currentUser;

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
      final userDoc = await _firestore.collection('users').doc(currentUser.uid).get();
      
      if (!userDoc.exists) {
        throw Exception('Kullanıcı profili bulunamadı');
      }

      final userData = userDoc.data()!;
      final userName = userData['full_name'] as String? ?? 'Bilinmeyen Kullanıcı';
      final branchId = userData['branch_id'] as String? ?? '';

      if (branchId.isEmpty) {
        throw Exception('Kullanıcının şube bilgisi bulunamadı');
      }

      final requisitionId = const Uuid().v4();
      final requisitionData = RequisitionModel(
        id: requisitionId,
        productId: product.id,
        productName: product.name,
        requestedQuantity: quantity.toDouble(),
        requestedByUid: currentUser.uid,
        createdAt: DateTime.now(),
        status: RequisitionStatus.pending,
        requestedByName: userName,
        branchId: branchId, 
      );

      // Using camelCase for Firestore keys to match Flutter standard mostly, 
      // but keeping snake_case if existing data structure requires it.
      // Assuming new data structure since "Migrate" covers new data.
      // Let's stick to snake_case to match previous Supabase structure for consistency in logic if any other code reads it via map.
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

      await _firestore.collection('requisitions').doc(requisitionId).set(requisitionMap);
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
          'requested_by': currentUser.uid,
          'requisition_id': requisitionId,
          'requested_quantity': quantity,
          'branch_id': branchId,
        },
      };

      try {
        final result = await _functions.httpsCallable('sendNotification').call(notificationData);
        debugPrint('Push notification sent successfully: ${result.data}');
      } catch (funcError) {
        debugPrint('Failed to send push notification via Functions: $funcError');
        // Don't throw here, requisition is already created.
      }

    } catch (e) {
      debugPrint('❌ İstek oluşturma hatası: $e');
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
    final currentUser = _auth.currentUser;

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
      await _firestore.runTransaction((transaction) async {
        final productRef = _firestore.collection('products').doc(product.id);
        final productDoc = await transaction.get(productRef);

        if (!productDoc.exists) {
            throw Exception("Ürün bulunamadı!");
        }

        final productData = productDoc.data()!;
        final currentWarehouseStock = (productData['warehouse_stock'] as num?)?.toDouble() ?? 0.0;
        final currentCounterStock = (productData['counter_stock'] as num?)?.toDouble() ?? 0.0;

        double newStockQuantity;
        Map<String, dynamic> stockUpdate = {};

        if (warehouseId == 'warehouse') {
          newStockQuantity = currentWarehouseStock + quantityChange;
          stockUpdate['warehouse_stock'] = newStockQuantity;
        } else if (warehouseId == 'counter') {
          newStockQuantity = currentCounterStock + quantityChange;
          stockUpdate['counter_stock'] = newStockQuantity;
        } else {
          throw Exception("Geçersiz depo ID: $warehouseId");
        }
        
        // Update product stock
        transaction.update(productRef, stockUpdate);

        // Record transaction
        final transactionId = const Uuid().v4();
        final transactionModel = TransactionModel(
            id: transactionId,
            productId: product.id,
            quantityChange: quantityChange,
            newStockQuantity: newStockQuantity,
            timestamp: DateTime.now(),
            userId: currentUser.uid,
            type: type,
            notes: notes,
            warehouseId: warehouseId,
        );

        final transactionRef = _firestore.collection('transactions').doc(transactionId);
        transaction.set(transactionRef, transactionModel.toMap());
      });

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
