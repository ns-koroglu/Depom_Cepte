

import 'package:depom_cepte/core/models/category_model.dart';
import 'package:depom_cepte/core/models/product_model.dart';
import 'package:depom_cepte/core/services/database_service.dart';
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';

class CacheService {
  final DatabaseService _dbService;

  CacheService(this._dbService);

  Future<void> syncAllDataToHive() async {
    debugPrint("Başlangıç senkronizasyonu başlatılıyor...");
    await _syncProducts();
    await _syncCategories();
    debugPrint("Başlangıç senkronizasyonu tamamlandı.");
  }

  Future<void> _syncProducts() async {
    try {
      
      final productsFromDb = await _dbService.getProducts();

      final productsBox = Hive.box<ProductModel>('products');
      await productsBox.clear();
      final Map<String, ProductModel> productMap = {
        for (var p in productsFromDb) p.id: p
      };
      await productsBox.putAll(productMap);
      debugPrint("${productsBox.length} adet ürün yerel veritabanına yazıldı.");
    } catch (e) {
      debugPrint("Ürünler senkronize edilirken hata: $e");
    }
  }

  Future<void> _syncCategories() async {
    try {
      
      final categoriesFromDb = await _dbService.getCategories();

      final categoriesBox = Hive.box<CategoryModel>('categories');
      await categoriesBox.clear();
      final Map<String, CategoryModel> categoryMap = {
        for (var c in categoriesFromDb) c.id: c
      };
      await categoriesBox.putAll(categoryMap);
      debugPrint(
          "${categoriesBox.length} adet kategori yerel veritabanına yazıldı.");
    } catch (e) {
      debugPrint("Kategoriler senkronize edilirken hata: $e");
    }
  }
}
