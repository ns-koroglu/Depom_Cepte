
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:depom_cepte/core/models/category_model.dart';
import 'package:depom_cepte/core/models/notification_model.dart';
import 'package:depom_cepte/core/models/product_model.dart';
import 'package:depom_cepte/core/models/requisition_model.dart';
import 'package:depom_cepte/core/models/transaction_model.dart';
import 'package:depom_cepte/core/models/user_model.dart';
import 'package:depom_cepte/core/models/warehouse_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<List<UserModel>> getUsersStream({String? branchId}) {
    Query query = _firestore.collection('users');
    if (branchId != null && branchId.isNotEmpty) {
      query = query.where('branch_id', isEqualTo: branchId);
    }

    return query.snapshots().map((snapshot) {
      final users = snapshot.docs.map((doc) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();

      users.sort((a, b) =>
          (a.name ?? a.email ?? '').compareTo(b.name ?? b.email ?? ''));

      return users;
    });
  }

  Stream<List<RequisitionModel>> getRequisitionsStreamByStatus(
      List<RequisitionStatus> statuses,
      {String? branchId}) {
    final statusNames = statuses.map((s) => s.name).toList();

    var query = _firestore
        .collection('requisitions')
        .where('status', whereIn: statusNames);
    
    if (branchId != null && branchId.isNotEmpty) {
      query = query.where('branch_id', isEqualTo: branchId);
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => RequisitionModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  Stream<List<ProductModel>> getProductsStream({String? branchId}) {
    Query query = _firestore.collection('products');
    
    if (branchId != null && branchId.isNotEmpty) {
      query = query.where('branch_id', isEqualTo: branchId);
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => ProductModel.fromMap(
              doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    });
  }



  Stream<List<CategoryModel>> getCategoriesStream({String? branchId}) {
    Query query = _firestore.collection('categories');
    
    if (branchId != null && branchId.isNotEmpty) {
      query = query.where('branch_id', isEqualTo: branchId);
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return CategoryModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  Stream<ProductModel?> getProductStream(String productId) {
    return _firestore
        .collection('products')
        .doc(productId)
        .snapshots()
        .map((doc) {
      if (!doc.exists) return null;
      return ProductModel.fromMap(doc.data()!, doc.id);
    });
  }

  Stream<List<NotificationModel>> getUnreadNotificationsStream(
      {String? branchId}) {
    Query query = _firestore.collection('notifications').where('is_read', isEqualTo: false);
    
    if (branchId != null && branchId.isNotEmpty) {
      query = query.where('branch_id', isEqualTo: branchId);
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => NotificationModel.fromMap(
              doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    });
  }

  Stream<List<NotificationModel>> getAllNotificationsStream(
      {String? branchId}) {
     Query query = _firestore.collection('notifications');
    
    if (branchId != null && branchId.isNotEmpty) {
      query = query.where('branch_id', isEqualTo: branchId);
    }
    
    return query.snapshots().map((snapshot) {
       return snapshot.docs
          .map((doc) => NotificationModel.fromMap(
              doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    });
  }

  Stream<int> getUnreadNotificationsCountStream(String role,
      {String? branchId}) {
    Query query = _firestore
        .collection('notifications')
        .where('is_read', isEqualTo: false)
        .where('target_role', isEqualTo: role);
    
    if (branchId != null && branchId.isNotEmpty) {
      query = query.where('branch_id', isEqualTo: branchId);
    }

    return query.snapshots().map((snapshot) => snapshot.docs.length);
  }

  Future<UserModel?> getUser(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      return doc.exists ? UserModel.fromMap(doc.data()!, doc.id) : null;
    } catch (e) {
      debugPrint('Kullanıcı getirme hatası: $e');
      return null;
    }
  }

  Future<List<UserModel>> getUsers({String? branchId}) async {
    try {
      Query query = _firestore.collection('users');
      if (branchId != null && branchId.isNotEmpty) {
        query = query.where('branch_id', isEqualTo: branchId);
      }
      final snapshot = await query.get();
      return snapshot.docs
          .map((doc) =>
              UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      debugPrint('Kullanıcılar getirme hatası: $e');
      return [];
    }
  }

  Future<List<UserModel>> getUsersByBranch(String branchId) async {
    return getUsers(branchId: branchId);
  }

  Future<List<ProductModel>> getProducts({String? branchId}) async {
    try {
      String? effectiveBranchId = branchId;
      if (effectiveBranchId == null || effectiveBranchId.isEmpty) {
        effectiveBranchId = await _getCurrentUserBranchId();
      }

      if (effectiveBranchId == null || effectiveBranchId.isEmpty) {
        debugPrint('❌ Branch ID bulunamadı, ürünler getirilmiyor');
        return [];
      }

      final snapshot = await _firestore
          .collection('products')
          .where('branch_id', isEqualTo: effectiveBranchId)
          .get();

      return snapshot.docs
          .map((doc) => ProductModel.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      debugPrint('❌ Ürünler getirme hatası: $e');
      return [];
    }
  }

  Future<String?> _getCurrentUserBranchId() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        debugPrint('❌ Kullanıcı oturumu bulunamadı');
        return null;
      }

      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (!doc.exists) return null;
      
      return doc.data()?['branch_id'] as String?;
    } catch (e) {
      debugPrint('❌ Branch ID alınırken hata: $e');
      return null;
    }
  }

  Future<List<ProductModel>> getProductsByBranch(String branchId) async {
    return getProducts(branchId: branchId);
  }

  Future<ProductModel?> getProduct(String productId) async {
    try {
      final doc = await _firestore.collection('products').doc(productId).get();
      return doc.exists ? ProductModel.fromMap(doc.data()!, doc.id) : null;
    } catch (e) {
      debugPrint('Ürün getirme hatası: $e');
      return null;
    }
  }

  Future<ProductModel?> getProductsByBarcode(String barcode,
      {String? branchId}) async {
    try {
      Query query = _firestore.collection('products').where('barcode', isEqualTo: barcode);
      if (branchId != null && branchId.isNotEmpty) {
        query = query.where('branch_id', isEqualTo: branchId);
      }
      
      final snapshot = await query.limit(1).get();
      if (snapshot.docs.isEmpty) return null;
      
      return ProductModel.fromMap(snapshot.docs.first.data() as Map<String, dynamic>, snapshot.docs.first.id);
    } catch (e) {
      debugPrint('Barkod ile ürün getirme hatası: $e');
      return null;
    }
  }

  Future<List<CategoryModel>> getCategories({String? branchId}) async {
    try {
      final snapshot = await _firestore.collection('categories').get();
      // Client side filtering to match generic fetch or if 'branchId' param used
      var categories = snapshot.docs
          .map((doc) => CategoryModel.fromMap(doc.data(), doc.id))
          .toList();
          
      if (branchId != null && branchId.isNotEmpty) {
        categories = categories.where((c) => c.branchId == branchId).toList();
      }
      return categories;
    } catch (e) {
      debugPrint('Kategoriler getirme hatası: $e');
      return [];
    }
  }

  Future<List<CategoryModel>> getCategoriesByBranch(String branchId) async {
    try {
      final snapshot = await _firestore
          .collection('categories')
          .where('branch_id', isEqualTo: branchId)
          .get();
          
      return snapshot.docs
          .map((doc) => CategoryModel.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      debugPrint('Şubeye göre kategoriler getirme hatası: $e');
      return [];
    }
  }

  Future<List<WarehouseModel>> getWarehouses({String? branchId}) async {
    try {
      Query query = _firestore.collection('warehouses'); // Assuming table name
      // Note: original code used SupabaseConfig.warehousesTable
      
      if (branchId != null && branchId.isNotEmpty) {
        query = query.where('branch_id', isEqualTo: branchId);
      }
      
      final snapshot = await query.get();
      return snapshot.docs
          .map((doc) => WarehouseModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      debugPrint('Depolar getirme hatası: $e');
      return [];
    }
  }

  Future<List<TransactionModel>> getTransactions({String? branchId}) async {
     try {
      Query query = _firestore.collection('transactions');
      
      if (branchId != null && branchId.isNotEmpty) {
        query = query.where('branch_id', isEqualTo: branchId);
      }
      
      final snapshot = await query.get();
      return snapshot.docs
          .map((doc) => TransactionModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      debugPrint('İşlemler getirme hatası: $e');
      return [];
    }
  }

  Future<List<TransactionModel>> getAllTransactions({String? branchId}) async {
    return getTransactions(branchId: branchId);
  }

  Future<Map<String, dynamic>> getDashboardSummary(String userId,
      {String? branchId}) async {
    try {
      final products = await getProducts(branchId: branchId);
      final requisitions = await getPendingRequisitions(branchId: branchId);
      return {
        'total_products': products.length,
        'pending_requisitions': requisitions.length
      };
    } catch (e) {
      debugPrint('Dashboard özeti getirme hatası: $e');
      return {'total_products': 0, 'pending_requisitions': 0};
    }
  }

  Future<List<RequisitionModel>> getPendingRequisitions(
      {String? branchId}) async {
    try {
      Query query = _firestore.collection('requisitions')
          .where('status', isEqualTo: RequisitionStatus.pending.name);
          
      if (branchId != null && branchId.isNotEmpty) {
        query = query.where('branch_id', isEqualTo: branchId);
      }
      
      final snapshot = await query.get();

      return snapshot.docs
          .map((doc) => RequisitionModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      debugPrint('Bekleyen talepler getirme hatası: $e');
      return [];
    }
  }

  Future<List<RequisitionModel>> getCompletedRequisitions(
      {String? branchId}) async {
    try {
       String? effectiveBranchId = branchId;
      if (effectiveBranchId == null || effectiveBranchId.isEmpty) {
        effectiveBranchId = await _getCurrentUserBranchId();
      }

      if (effectiveBranchId == null || effectiveBranchId.isEmpty) {
        debugPrint('❌ Branch ID bulunamadı, talepler getirilmiyor');
        return [];
      }
      
      final snapshot = await _firestore.collection('requisitions')
          .where('status', isEqualTo: RequisitionStatus.fulfilled.name)
          .where('branch_id', isEqualTo: effectiveBranchId)
          .get();

      return snapshot.docs
          .map((doc) => RequisitionModel.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      debugPrint('❌ Tamamlanan talepler getirme hatası: $e');
      return [];
    }
  }

  Future<RequisitionModel?> getRequisitionById(String requisitionId) async {
    try {
      final doc = await _firestore.collection('requisitions').doc(requisitionId).get();
      return doc.exists ? RequisitionModel.fromMap(doc.data()!, doc.id) : null;
    } catch (e) {
      debugPrint('Tekil talep getirme hatası: $e');
      return null;
    }
  }

  Future<List<TransactionModel>> getConsumptionTransactions(
      {String? branchId}) async {
    try {
      Query query = _firestore.collection('transactions')
          .where('type', isEqualTo: TransactionType.cikis.name);
          
      if (branchId != null && branchId.isNotEmpty) {
        query = query.where('branch_id', isEqualTo: branchId);
      }
      
      final snapshot = await query.get();

      return snapshot.docs
          .map((doc) => TransactionModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      debugPrint('Tüketim işlemleri getirme hatası: $e');
      return [];
    }
  }

  Future<List<TransactionModel>> getTransactionsForProduct(String productId,
      {String? branchId}) async {
    try {
      Query query = _firestore.collection('transactions')
          .where('product_id', isEqualTo: productId);
          
      if (branchId != null && branchId.isNotEmpty) {
        query = query.where('branch_id', isEqualTo: branchId);
      }
      
      final snapshot = await query.get();

      return snapshot.docs
          .map((doc) => TransactionModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      debugPrint('Ürün işlemleri getirme hatası: $e');
      return [];
    }
  }

  Future<List<WarehouseModel>> getBranches() async {
    try {
      final snapshot = await _firestore.collection('branches').get();
      return snapshot.docs
          .map((doc) => WarehouseModel.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      debugPrint('Şubeler getirme hatası: $e');
      return [];
    }
  }

  Future<void> updateUser(
      String userId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('users').doc(userId).update(data);
    } catch (e) {
      debugPrint('Kullanıcı güncelleme hatası: $e');
      rethrow;
    }
  }

  Future<void> createNotificationForRole(
      NotificationModel notification, String targetRole) async {
    final notificationData = notification.toMap();
    notificationData['target_role'] = targetRole;

    await _firestore.collection('notifications').add(notificationData);
  }

  Future<void> createNotification(NotificationModel notification) async {
    await _firestore.collection('notifications').add(notification.toMap());
  }

  Future<void> addProduct(ProductModel product) async {
    await _firestore.collection('products').add(product.toMap());
  }

  Future<void> updateProduct(
      String productId, Map<String, dynamic> data) async {
    await _firestore.collection('products').doc(productId).update(data);
  }

  Future<void> deleteProduct(String productId) async {
    await _firestore.collection('products').doc(productId).delete();
  }

  Future<void> deleteProductsInBatch(List<String> productIds) async {
    final batch = _firestore.batch();
    for (String id in productIds) {
      batch.delete(_firestore.collection('products').doc(id));
    }
    await batch.commit();
  }

  Future<CategoryModel> addCategory(CategoryModel category) async {
    if (category.branchId.isEmpty) {
      throw Exception('Kategori eklemek için branch_id zorunludur');
    }
    final docRef = await _firestore.collection('categories').add(category.toMap());
    final doc = await docRef.get();
    return CategoryModel.fromMap(doc.data()!, doc.id);
  }

  Future<void> updateCategory(
      String categoryId, Map<String, dynamic> data) async {
    await _firestore.collection('categories').doc(categoryId).update(data);
  }

  Future<void> fixNullBranchIds(String defaultBranchId) async {
    try {
      final categoriesSnapshot = await _firestore.collection('categories').get();
      
      final batch = _firestore.batch();
      int count = 0;
      
      for (var doc in categoriesSnapshot.docs) {
        if (!doc.data().containsKey('branch_id') || doc.data()['branch_id'] == null || doc.data()['branch_id'] == '') {
             batch.update(doc.reference, {'branch_id': defaultBranchId});
             count++;
        }
      }

      if (count > 0) {
        await batch.commit();
      }
      debugPrint('$count adet kategori güncellendi');
    } catch (e) {
      debugPrint('Null branch_id düzeltme hatası: $e');
      rethrow;
    }
  }

  Future<void> createNotificationWithAutoId({
    required String title,
    required String body,
    DateTime? timestamp,
    String? productId,
    String? targetRole,
    String? type,
    Map<String, dynamic>? data,
    String? userId,
    String? branchId, 
  }) async {
    final notification = NotificationModel(
      id: const Uuid().v4(),
      title: title,
      body: body,
      createdAt: timestamp ?? DateTime.now(),
      productId: productId,
      isRead: false,
      targetRole: targetRole,
      type: type,
      data: data,
      userId: userId,
      branchId: branchId, 
    );
    await createNotification(notification);
  }
  Future<void> markNotificationsAsRead(List<String> notificationIds) async {
    final batch = _firestore.batch();
    for (var id in notificationIds) {
      batch.update(_firestore.collection('notifications').doc(id), {'is_read': true});
    }
    await batch.commit();
  }

  Future<void> updateRequisition(
      String requisitionId, Map<String, dynamic> data) async {
    await _firestore.collection('requisitions').doc(requisitionId).update(data);
  }
}
