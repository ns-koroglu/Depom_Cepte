

import 'dart:async';
import 'package:depom_cepte/core/models/transaction_model.dart';
import 'package:depom_cepte/core/services/connectivity_service.dart'; 
import 'package:depom_cepte/core/services/database_service.dart';
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';

class SyncService {
  final DatabaseService _dbService;
  final ConnectivityService _connectivityService;
  StreamSubscription? _connectivitySubscription;
  bool _isSyncing = false;

  SyncService(this._dbService, this._connectivityService);

  void startSyncing() {
    _connectivitySubscription = _connectivityService.status.listen((status) {
      if (status == ConnectivityStatus.online) {
        debugPrint("Bağlantı kuruldu. Senkronizasyon kontrol ediliyor...");
        _syncOfflineTransactions();
      } else {
        debugPrint("Bağlantı kesildi. Çevrimdışı mod aktif.");
      }
    });
  }

  Future<void> _syncOfflineTransactions() async {
    if (_isSyncing) {
      debugPrint("Zaten devam eden bir senkronizasyon var.");
      return;
    }
    _isSyncing = true;

    final queueBox = Hive.box<TransactionModel>('transaction_sync_queue');
    if (queueBox.isEmpty) {
      debugPrint("Senkronize edilecek işlem yok.");
      _isSyncing = false;
      return;
    }

    debugPrint(
        "${queueBox.length} adet işlem senkronizasyon için kuyrukta bekliyor.");
    final transactionsToSync = List<MapEntry<dynamic, TransactionModel>>.from(
        queueBox.toMap().entries);

    for (final entry in transactionsToSync) {
      final key = entry.key;
      final transaction = entry.value;
      try {
        debugPrint("İşlem senkronize ediliyor: ${transaction.productId}");
        await _dbService.addStockTransaction(transaction);
        await queueBox.delete(key);
        debugPrint("İşlem başarıyla senkronize edildi ve kuyruktan silindi.");
      } catch (e) {
        debugPrint(
            "Senkronizasyon sırasında hata: $e. Diğer işlemler daha sonra denenecek.");
        break;
      }
    }
    _isSyncing = false;
  }

  void dispose() {
    _connectivitySubscription?.cancel();
  }
}
