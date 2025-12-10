

import 'package:depom_cepte/core/config/supabase_config.dart';
import 'package:depom_cepte/core/models/category_model.dart';
import 'package:depom_cepte/core/models/notification_model.dart';
import 'package:depom_cepte/core/models/product_model.dart';
import 'package:depom_cepte/core/models/requisition_model.dart';
import 'package:depom_cepte/core/models/transaction_model.dart';
import 'package:depom_cepte/core/models/user_model.dart';
import 'package:depom_cepte/core/models/warehouse_model.dart';
import 'package:depom_cepte/core/services/supabase_service.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

class DatabaseService {
  final SupabaseService _supabaseService = SupabaseService.instance;

  

  Stream<List<UserModel>> getUsersStream() {
    try {
      final stream = _supabaseService.client
          .from(SupabaseConfig.usersTable)
          .stream(primaryKey: ['uid']);

      return stream.map((listOfMaps) {
        final users = listOfMaps.map((item) {
          final userId = item['uid'] as String? ?? '';
          return UserModel.fromMap(item, userId);
        }).toList();

        users.sort((a, b) =>
            (a.name ?? a.email ?? '').compareTo(b.name ?? b.email ?? ''));

        return users;
      });
    } catch (e) {
      debugPrint('Users stream hatası: $e');
      return Stream.value([]);
    }
  }

  Stream<List<UserModel>> getUsersStreamByBranch(String branchId) {
    try {
      final stream = _supabaseService.client
          .from(SupabaseConfig.usersTable)
          .stream(primaryKey: ['uid']);

      return stream.map((listOfMaps) {
        final users = listOfMaps
            .where((item) => item['branch_id'] == branchId)
            .map((item) {
          final userId = item['uid'] as String? ?? '';
          return UserModel.fromMap(item, userId);
        }).toList();

        users.sort((a, b) =>
            (a.name ?? a.email ?? '').compareTo(b.name ?? b.email ?? ''));

        return users;
      });
    } catch (e) {
      debugPrint('Users by branch stream hatası: $e');
      return Stream.value([]);
    }
  }

  Stream<List<RequisitionModel>> getRequisitionsStreamByStatus(
      List<RequisitionStatus> statuses,
      {String? branchId}) {
    final statusNames = statuses.map((s) => s.name).toList();

    try {
      final stream = _supabaseService.client
          .from(SupabaseConfig.requisitionsTable)
          .stream(primaryKey: ['id']);

      return stream.map((listOfMaps) {
        var filteredList =
            listOfMaps.where((item) => statusNames.contains(item['status']));

        
        if (branchId != null && branchId.isNotEmpty) {
          filteredList =
              filteredList.where((item) => item['branch_id'] == branchId);
        }

        return filteredList
            .map((item) => RequisitionModel.fromMap(item, item['id']))
            .toList();
      });
    } catch (e) {
      debugPrint('Requisitions stream hatası: $e');
      return Stream.value([]);
    }
  }

  Stream<List<ProductModel>> getProductsStream({String? branchId}) {
    try {
      final stream = _supabaseService.client
          .from(SupabaseConfig.productsTable)
          .stream(primaryKey: ['id']);

      return stream.map((listOfMaps) {
        var filteredList = listOfMaps;

        
        if (branchId != null && branchId.isNotEmpty) {
          filteredList = filteredList
              .where((item) => item['branch_id'] == branchId)
              .toList();
        }

        return filteredList.map((item) {
          return ProductModel.fromMap(item, item['id']);
        }).toList();
      });
    } catch (e) {
      debugPrint('Products stream hatası: $e');
      return Stream.value([]);
    }
  }

  Stream<List<ProductModel>> getProductsStreamByBranch(String branchId) {
    try {
      final stream = _supabaseService.client
          .from(SupabaseConfig.productsTable)
          .stream(primaryKey: ['id']);

      return stream.map((listOfMaps) {
        final filteredList =
            listOfMaps.where((item) => item['branch_id'] == branchId).toList();

        return filteredList.map((item) {
          return ProductModel.fromMap(item, item['id']);
        }).toList();
      });
    } catch (e) {
      debugPrint('Products by branch stream hatası: $e');
      return Stream.value([]);
    }
  }

  Stream<List<CategoryModel>> getCategoriesStream({String? branchId}) {
    try {
      final stream = _supabaseService.client
          .from(SupabaseConfig.categoriesTable)
          .stream(primaryKey: ['id']);

      return stream.map((listOfMaps) {
        
        return listOfMaps.map((item) {
          return CategoryModel.fromMap(item, item['id']);
        }).toList();
      });
    } catch (e) {
      debugPrint('Categories stream hatası: $e');
      return Stream.value([]);
    }
  }

  Stream<List<CategoryModel>> getCategoriesByBranchStream(String branchId) {
    try {
      final stream = _supabaseService.client
          .from(SupabaseConfig.categoriesTable)
          .stream(primaryKey: ['id']);

      return stream.map((listOfMaps) {
        final filteredList =
            listOfMaps.where((item) => item['branch_id'] == branchId).toList();

        return filteredList.map((item) {
          return CategoryModel.fromMap(item, item['id']);
        }).toList();
      });
    } catch (e) {
      debugPrint('Categories by branch stream hatası: $e');
      return Stream.value([]);
    }
  }

  Stream<ProductModel?> getProductStream(String productId) {
    try {
      final stream = _supabaseService.client
          .from(SupabaseConfig.productsTable)
          .stream(primaryKey: ['id']);

      return stream.map((listOfMaps) {
        final filteredList =
            listOfMaps.where((item) => item['id'] == productId).toList();

        if (filteredList.isEmpty) return null;
        return ProductModel.fromMap(
            filteredList.first, filteredList.first['id']);
      });
    } catch (e) {
      debugPrint('Product stream hatası: $e');
      return Stream.value(null);
    }
  }

  Stream<List<NotificationModel>> getUnreadNotificationsStream(
      {String? branchId}) {
    try {
      final stream = _supabaseService.client
          .from(SupabaseConfig.notificationsTable)
          .stream(primaryKey: ['id']);

      return stream.map((listOfMaps) {
        var filteredList = listOfMaps;

        
        if (branchId != null && branchId.isNotEmpty) {
          filteredList = filteredList
              .where((item) => item['branch_id'] == branchId)
              .toList();
        }

        final notifications = filteredList.map((item) {
          return NotificationModel.fromMap(item, item['id']);
        }).toList();

        return notifications.where((n) => !n.isRead).toList();
      });
    } catch (e) {
      debugPrint('Unread notifications stream hatası: $e');
      return Stream.value([]);
    }
  }

  Stream<List<NotificationModel>> getAllNotificationsStream(
      {String? branchId}) {
    try {
      final stream = _supabaseService.client
          .from(SupabaseConfig.notificationsTable)
          .stream(primaryKey: ['id']);

      return stream.map((listOfMaps) {
        var filteredList = listOfMaps;

        
        if (branchId != null && branchId.isNotEmpty) {
          filteredList = filteredList
              .where((item) => item['branch_id'] == branchId)
              .toList();
        }

        return filteredList.map((item) {
          return NotificationModel.fromMap(item, item['id']);
        }).toList();
      });
    } catch (e) {
      debugPrint('All notifications stream hatası: $e');
      return Stream.value([]);
    }
  }

  Stream<int> getUnreadNotificationsCountStream(String role,
      {String? branchId}) {
    try {
      final stream = _supabaseService.client
          .from(SupabaseConfig.notificationsTable)
          .stream(primaryKey: ['id']);

      return stream.map((listOfMaps) {
        var filteredList = listOfMaps;

        
        if (branchId != null && branchId.isNotEmpty) {
          filteredList = filteredList
              .where((item) => item['branch_id'] == branchId)
              .toList();
        }

        final notifications = filteredList.map((item) {
          return NotificationModel.fromMap(item, item['id']);
        }).toList();

        return notifications
            .where((n) => !n.isRead && n.targetRole == role)
            .length;
      });
    } catch (e) {
      debugPrint('Unread notifications count stream hatası: $e');
      return Stream.value(0);
    }
  }

  

  Future<UserModel?> getUser(String userId) async {
    try {
      final data = await _supabaseService.selectSingle(
        table: SupabaseConfig.usersTable,
        filter: 'uid',
        value: userId,
      );
      return data != null ? UserModel.fromMap(data, userId) : null;
    } catch (e) {
      debugPrint('Kullanıcı getirme hatası: $e');
      return null;
    }
  }

  Future<List<UserModel>> getUsers({String? branchId}) async {
    try {
      var query =
          _supabaseService.client.from(SupabaseConfig.usersTable).select();

      
      if (branchId != null && branchId.isNotEmpty) {
        query = query.eq('branch_id', branchId);
      }

      final data = await query;

      return data.map((item) {
        final userId = item['uid'] as String? ?? '';
        return UserModel.fromMap(item, userId);
      }).toList();
    } catch (e) {
      debugPrint('Kullanıcılar getirme hatası: $e');
      return [];
    }
  }

  Future<List<UserModel>> getUsersByBranch(String branchId) async {
    try {
      final data = await _supabaseService.client
          .from(SupabaseConfig.usersTable)
          .select()
          .eq('branch_id', branchId);
      return data.map((item) {
        final userId = item['uid'] as String? ?? '';
        return UserModel.fromMap(item, userId);
      }).toList();
    } catch (e) {
      debugPrint('Şubeye göre kullanıcılar getirme hatası: $e');
      return [];
    }
  }

  Future<List<ProductModel>> getProducts({String? branchId}) async {
    try {
      
      String? effectiveBranchId = branchId;
      if (effectiveBranchId == null || effectiveBranchId.isEmpty) {
        effectiveBranchId = await _getCurrentUserBranchId();
      }

      debugPrint('🎯 getProducts branchId = $effectiveBranchId');

      if (effectiveBranchId == null || effectiveBranchId.isEmpty) {
        debugPrint('❌ Branch ID bulunamadı, ürünler getirilmiyor');
        return [];
      }

      final data = await _supabaseService.client
          .from(SupabaseConfig.productsTable)
          .select()
          .eq('branch_id', effectiveBranchId);

      debugPrint('✅ Filtrelenmiş ürün sayısı: ${data.length}');
      return data
          .map((item) => ProductModel.fromMap(item, item['id']))
          .toList();
    } catch (e) {
      debugPrint('❌ Ürünler getirme hatası: $e');
      return [];
    }
  }

  Future<String?> _getCurrentUserBranchId() async {
    try {
      final user = _supabaseService.client.auth.currentUser;
      if (user == null) {
        debugPrint('❌ Kullanıcı oturumu bulunamadı');
        return null;
      }

      debugPrint('🔍 Session user id: ${user.id}');

      final data = await _supabaseService.client
          .from(SupabaseConfig.usersTable)
          .select('branch_id')
          .eq('uid', user.id)
          .single();

      debugPrint('👤 Kullanıcı branch_id: ${data['branch_id']}');
      return data['branch_id'] as String?;
    } catch (e) {
      debugPrint('❌ Branch ID alınırken hata: $e');
      return null;
    }
  }

  Future<List<ProductModel>> getProductsByBranch(String branchId) async {
    try {
      final data = await _supabaseService.client
          .from(SupabaseConfig.productsTable)
          .select()
          .eq('branch_id', branchId);
      return data
          .map((item) => ProductModel.fromMap(item, item['id']))
          .toList();
    } catch (e) {
      debugPrint('Şubeye göre ürünler getirme hatası: $e');
      return [];
    }
  }

  Future<ProductModel?> getProduct(String productId) async {
    try {
      final data = await _supabaseService.selectSingle(
        table: SupabaseConfig.productsTable,
        filter: 'id',
        value: productId,
      );
      return data != null ? ProductModel.fromMap(data, productId) : null;
    } catch (e) {
      debugPrint('Ürün getirme hatası: $e');
      return null;
    }
  }

  Future<ProductModel?> getProductsByBarcode(String barcode,
      {String? branchId}) async {
    try {
      var query = _supabaseService.client
          .from(SupabaseConfig.productsTable)
          .select()
          .eq('barcode', barcode);

      
      if (branchId != null && branchId.isNotEmpty) {
        query = query.eq('branch_id', branchId);
      }

      final data = await query;

      if (data.isEmpty) return null;
      return ProductModel.fromMap(data.first, data.first['id']);
    } catch (e) {
      debugPrint('Barkod ile ürün getirme hatası: $e');
      return null;
    }
  }

  Future<List<CategoryModel>> getCategories({String? branchId}) async {
    try {
      
      final data = await _supabaseService.client
          .from(SupabaseConfig.categoriesTable)
          .select();

      return data
          .map((item) => CategoryModel.fromMap(item, item['id']))
          .toList();
    } catch (e) {
      debugPrint('Kategoriler getirme hatası: $e');
      return [];
    }
  }

  Future<List<CategoryModel>> getCategoriesByBranch(String branchId) async {
    try {
      final data = await _supabaseService.client
          .from(SupabaseConfig.categoriesTable)
          .select()
          .eq('branch_id', branchId);
      return data
          .map((item) => CategoryModel.fromMap(item, item['id']))
          .toList();
    } catch (e) {
      debugPrint('Şubeye göre kategoriler getirme hatası: $e');
      return [];
    }
  }

  Future<List<WarehouseModel>> getWarehouses({String? branchId}) async {
    try {
      var query =
          _supabaseService.client.from(SupabaseConfig.warehousesTable).select();

      
      if (branchId != null && branchId.isNotEmpty) {
        query = query.eq('branch_id', branchId);
      }

      final data = await query;

      return data
          .map((item) => WarehouseModel.fromMap(item, item['id']))
          .toList();
    } catch (e) {
      debugPrint('Depolar getirme hatası: $e');
      return [];
    }
  }

  Future<List<TransactionModel>> getTransactions({String? branchId}) async {
    try {
      var query = _supabaseService.client
          .from(SupabaseConfig.transactionsTable)
          .select();

      
      if (branchId != null && branchId.isNotEmpty) {
        query = query.eq('branch_id', branchId);
      }

      final data = await query;

      return data
          .map((item) => TransactionModel.fromMap(item, item['id']))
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
      var query = _supabaseService.client
          .from(SupabaseConfig.requisitionsTable)
          .select()
          .eq('status', RequisitionStatus.pending.name);

      
      if (branchId != null && branchId.isNotEmpty) {
        query = query.eq('branch_id', branchId);
      }

      final data = await query;

      return data
          .map((item) => RequisitionModel.fromMap(item, item['id']))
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

      debugPrint('🎯 getCompletedRequisitions branchId = $effectiveBranchId');

      if (effectiveBranchId == null || effectiveBranchId.isEmpty) {
        debugPrint('❌ Branch ID bulunamadı, talepler getirilmiyor');
        return [];
      }

      final data = await _supabaseService.client
          .from(SupabaseConfig.requisitionsTable)
          .select()
          .eq('status', RequisitionStatus.fulfilled.name)
          .eq('branch_id', effectiveBranchId);

      debugPrint('✅ Filtrelenmiş talep sayısı: ${data.length}');
      return data
          .map((item) => RequisitionModel.fromMap(item, item['id']))
          .toList();
    } catch (e) {
      debugPrint('❌ Tamamlanan talepler getirme hatası: $e');
      return [];
    }
  }

  Future<RequisitionModel?> getRequisitionById(String requisitionId) async {
    try {
      final data = await _supabaseService.selectSingle(
        table: SupabaseConfig.requisitionsTable,
        filter: 'id',
        value: requisitionId,
      );
      return data != null
          ? RequisitionModel.fromMap(data, requisitionId)
          : null;
    } catch (e) {
      debugPrint('Tekil talep getirme hatası: $e');
      return null;
    }
  }

  Future<List<TransactionModel>> getConsumptionTransactions(
      {String? branchId}) async {
    try {
      var query = _supabaseService.client
          .from(SupabaseConfig.transactionsTable)
          .select()
          .eq('type', TransactionType.cikis.name);

      
      if (branchId != null && branchId.isNotEmpty) {
        query = query.eq('branch_id', branchId);
      }

      final data = await query;

      return data
          .map((item) => TransactionModel.fromMap(item, item['id']))
          .toList();
    } catch (e) {
      debugPrint('Tüketim işlemleri getirme hatası: $e');
      return [];
    }
  }

  Future<List<TransactionModel>> getTransactionsForProduct(String productId,
      {String? branchId}) async {
    try {
      var query = _supabaseService.client
          .from(SupabaseConfig.transactionsTable)
          .select()
          .eq('product_id', productId);

      
      if (branchId != null && branchId.isNotEmpty) {
        query = query.eq('branch_id', branchId);
      }

      final data = await query;

      return data
          .map((item) => TransactionModel.fromMap(item, item['id']))
          .toList();
    } catch (e) {
      debugPrint('Ürün işlemleri getirme hatası: $e');
      return [];
    }
  }

  Future<List<WarehouseModel>> getBranches() async {
    try {
      final data =
          await _supabaseService.select(table: SupabaseConfig.branchesTable);
      return data
          .map((item) => WarehouseModel.fromMap(item, item['id']))
          .toList();
    } catch (e) {
      debugPrint('Şubeler getirme hatası: $e');
      return [];
    }
  }

  

  Future<Map<String, dynamic>?> updateUser(
      String userId, Map<String, dynamic> data) async {
    try {
      return await _supabaseService.update(
        table: SupabaseConfig.usersTable,
        data: data,
        filter: 'uid',
        value: userId,
      );
    } catch (e) {
      debugPrint('Kullanıcı güncelleme hatası: $e');
      rethrow;
    }
  }

  Future<void> createNotificationForRole(
      NotificationModel notification, String targetRole) async {
    final notificationData = notification.toMap();
    notificationData['target_role'] = targetRole;

    await _supabaseService.insert(
        table: SupabaseConfig.notificationsTable, data: notificationData);
  }

  Future<void> createNotification(NotificationModel notification) async {
    await _supabaseService.insert(
        table: SupabaseConfig.notificationsTable, data: notification.toMap());
  }

  Future<void> addProduct(ProductModel product) async {
    await _supabaseService.insert(
        table: SupabaseConfig.productsTable, data: product.toMap());
  }

  Future<void> updateProduct(
      String productId, Map<String, dynamic> data) async {
    await _supabaseService.update(
        table: SupabaseConfig.productsTable,
        data: data,
        filter: 'id',
        value: productId);
  }

  Future<void> deleteProduct(String productId) async {
    await _supabaseService.delete(
        table: SupabaseConfig.productsTable, filter: 'id', value: productId);
  }

  Future<void> deleteProductsInBatch(List<String> productIds) async {
    for (String id in productIds) {
      await deleteProduct(id);
    }
  }

  Future<CategoryModel> addCategory(CategoryModel category) async {
    
    if (category.branchId.isEmpty) {
      throw Exception('Kategori eklemek için branch_id zorunludur');
    }

    final insertedData = await _supabaseService.insert(
        table: SupabaseConfig.categoriesTable, data: category.toMap());
    return CategoryModel.fromMap(insertedData, insertedData['id']);
  }

  Future<void> updateCategory(
      String categoryId, Map<String, dynamic> data) async {
    await _supabaseService.update(
        table: SupabaseConfig.categoriesTable,
        data: data,
        filter: 'id',
        value: categoryId);
  }

  Future<void> fixNullBranchIds(String defaultBranchId) async {
    try {
      
      final categories = await getCategories();

      
      final categoriesToUpdate =
          categories.where((category) => category.branchId.isEmpty).toList();

      
      for (final category in categoriesToUpdate) {
        await _supabaseService.update(
          table: SupabaseConfig.categoriesTable,
          data: {'branch_id': defaultBranchId},
          filter: 'id',
          value: category.id,
        );
      }

      debugPrint('${categoriesToUpdate.length} adet kategori güncellendi');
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
    for (String id in notificationIds) {
      await _supabaseService.update(
          table: SupabaseConfig.notificationsTable,
          data: {'is_read': true},
          filter: 'id',
          value: id);
    }
  }

  Future<void> updateRequisition(
      String requisitionId, Map<String, dynamic> data) async {
    await _supabaseService.update(
        table: SupabaseConfig.requisitionsTable,
        data: data,
        filter: 'id',
        value: requisitionId);
  }

  Future<void> addRequisition(RequisitionModel requisition) async {
    try {
      
      final insertData = {
        'product_id': requisition.productId,
        'product_name': requisition.productName,
        'requested_quantity': requisition.requestedQuantity,
        'requested_by_uid': requisition.requestedByUid,
        'created_at': requisition.createdAt.toIso8601String(),
        'status': requisition.status.name,
        'branch_id': requisition.branchId, 
      };

      final response = await _supabaseService.client
          .from(SupabaseConfig.requisitionsTable)
          .insert(insertData)
          .select()
          .single();

      debugPrint('Requisition inserted: $response');

      
      await _createRequisitionNotification(requisition);
    } catch (e) {
      debugPrint('Requisition insert error: $e');
      rethrow;
    }
  }

  Future<void> _createRequisitionNotification(
      RequisitionModel requisition) async {
    try {
      final notification = NotificationModel(
        id: const Uuid().v4(),
        title: 'Yeni Malzeme İsteği',
        body:
            '${requisition.productName} için ${requisition.requestedQuantity} adet istek geldi',
        type: 'requisition',
        targetRole: 'depo',
        isRead: false,
        branchId: requisition.branchId, 
        data: {
          'requisition_id': requisition.id,
          'product_id': requisition.productId,
          'product_name': requisition.productName,
          'requested_quantity': requisition.requestedQuantity,
          'requested_by': requisition.requestedByUid,
        },
        createdAt: DateTime.now(),
      );

      await createNotification(notification);

      
      await _sendPushNotification(notification.toMap());
    } catch (e) {
      debugPrint('Notification error: $e');
    }
  }

  Future<void> _sendPushNotification(
      Map<String, dynamic> notificationData) async {
    try {
      final response = await _supabaseService.client.functions.invoke(
        'send-notification',
        body: notificationData,
      );
      debugPrint('Push notification sent: ${response.data}');
    } catch (e) {
      debugPrint('Push notification error: $e');
    }
  }

  Future<void> addStockTransaction(TransactionModel transaction) async {
    await _supabaseService.insert(
        table: SupabaseConfig.transactionsTable, data: transaction.toMap());
  }

  Future<void> createBranch(WarehouseModel branch) async {
    await _supabaseService.insert(
        table: SupabaseConfig.branchesTable, data: branch.toMap());
  }
}
