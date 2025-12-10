

import 'package:depom_cepte/core/models/product_model.dart';
import 'package:depom_cepte/core/models/transaction_model.dart';
import 'package:depom_cepte/core/services/database_service.dart';
import 'package:flutter/foundation.dart';

class ConsumptionPredictorService {
  final DatabaseService _dbService = DatabaseService();

  
  static const Map<String, double> _averageConsumption = {
    'süt': 0.5, 
    'ekmek': 2.0, 
    'yumurta': 4.0, 
    'domates': 1.0, 
    'peynir': 0.2, 
    'et': 0.3, 
    'sebze': 0.5, 
  };

  
  static const List<double> _hourlyDistribution = [
    0.01, 0.01, 0.01, 0.01, 0.01, 0.02, 
    0.05, 0.08, 0.10, 0.12, 0.15, 0.18, 
    0.20, 0.18, 0.15, 0.12, 0.10, 0.08, 
    0.06, 0.04, 0.03, 0.02, 0.01, 0.01, 
  ];

  
  Future<double> getPredictedConsumption(ProductModel product) async {
    final currentHour = DateTime.now().hour;
    final productType = _getProductType(product.name);
    final baseConsumption = _averageConsumption[productType] ?? 1.0;
    final hourlyFactor = _hourlyDistribution[currentHour];
    
    return baseConsumption * hourlyFactor;
  }

  
  Future<double> getSmartPrediction(ProductModel product) async {
    try {
      
      final transactions = await _getRecentConsumption(product.id, 7);
      
      if (transactions.isEmpty) {
        
        return await getPredictedConsumption(product);
      }

      
      final dailyConsumption = _calculateDailyAverage(transactions);
      
      
      final currentHour = DateTime.now().hour;
      final hourlyFactor = _hourlyDistribution[currentHour];
      
      return dailyConsumption * hourlyFactor;
    } catch (e) {
      debugPrint('Akıllı tahmin hatası: $e');
      return await getPredictedConsumption(product);
    }
  }

  
  List<double> getRecommendedAmounts(ProductModel product) {
    final productType = _getProductType(product.name);
    final baseAmount = _averageConsumption[productType] ?? 1.0;
    
    return [
      baseAmount * 0.25, 
      baseAmount * 0.5,  
      baseAmount * 1.0,  
      baseAmount * 1.5,  
    ];
  }

  
  String getStockWarning(ProductModel product) {
    final currentStock = product.counterStock;
    final dailyConsumption = _averageConsumption[_getProductType(product.name)] ?? 1.0;
    final daysRemaining = currentStock / dailyConsumption;

    if (daysRemaining <= 0.5) {
      return '🚨 Kritik: Stok tükenmek üzere!';
    } else if (daysRemaining <= 1.0) {
      return '⚠️ Dikkat: Stok azalıyor';
    } else if (daysRemaining <= 2.0) {
      return '💡 Bilgi: Stok kontrol edilmeli';
    } else {
      return '✅ Stok yeterli';
    }
  }

  
  String _getProductType(String productName) {
    final name = productName.toLowerCase();
    
    for (final type in _averageConsumption.keys) {
      if (name.contains(type)) {
        return type;
      }
    }
    
    return 'genel'; 
  }

  
  Future<List<TransactionModel>> _getRecentConsumption(String productId, int days) async {
    try {
      final transactions = await _dbService.getTransactions();
      final cutoffDate = DateTime.now().subtract(Duration(days: days));
      
      return transactions.where((transaction) {
        return transaction.productId == productId &&
               transaction.type == TransactionType.cikis &&
               transaction.timestamp.isAfter(cutoffDate) &&
               transaction.warehouseId == 'counter';
      }).toList();
    } catch (e) {
      debugPrint('Tüketim verisi alınamadı: $e');
      return [];
    }
  }

  
  double _calculateDailyAverage(List<TransactionModel> transactions) {
    if (transactions.isEmpty) return 0.0;
    
    final totalConsumption = transactions
        .map((t) => t.quantityChange.abs()) 
        .reduce((a, b) => a + b);
    
    
    final firstDate = transactions.first.timestamp;
    final lastDate = transactions.last.timestamp;
    final daysDiff = lastDate.difference(firstDate).inDays + 1;
    
    return totalConsumption / daysDiff;
  }

  
  ConsumptionTrend analyzeTrend(List<TransactionModel> transactions) {
    if (transactions.length < 3) {
      return ConsumptionTrend.stable;
    }

    
    final recent = transactions.take(3).map((t) => t.quantityChange.abs()).reduce((a, b) => a + b) / 3;
    final older = transactions.skip(3).take(3).map((t) => t.quantityChange.abs()).reduce((a, b) => a + b) / 3;

    final changePercent = ((recent - older) / older) * 100;

    if (changePercent > 20) {
      return ConsumptionTrend.increasing;
    } else if (changePercent < -20) {
      return ConsumptionTrend.decreasing;
    } else {
      return ConsumptionTrend.stable;
    }
  }
}

enum ConsumptionTrend {
  increasing, 
  decreasing, 
  stable,     
}
