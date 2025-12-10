


import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'transaction_model.g.dart';


enum TransactionType { giris, cikis, sayim, transfer }

@HiveType(typeId: 3)
class TransactionModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String productId;

  @HiveField(2)
  final double quantityChange;

  @HiveField(3)
  final double newStockQuantity;

  @HiveField(4)
  final DateTime timestamp;

  @HiveField(5)
  final String userId;

  @HiveField(6)
  final TransactionType type;

  @HiveField(7)
  final String? notes;

  @HiveField(8)
  final String? warehouseId;

  TransactionModel({
    required this.id,
    required this.productId,
    required this.quantityChange,
    required this.newStockQuantity,
    required this.timestamp,
    required this.userId,
    required this.type,
    this.notes,
    this.warehouseId,
  });

  factory TransactionModel.fromMap(
      Map<String, dynamic> data, String documentId) {
    String typeString = data['type'] ?? 'giris';

    
    TransactionType parsedType = TransactionType.values.firstWhere(
      (e) =>
          e.name == typeString || e.toString() == 'TransactionType.$typeString',
      orElse: () => TransactionType.giris,
    );

    return TransactionModel(
      id: documentId,
      productId: data['product_id'] ?? '',
      quantityChange: (data['quantity_change'] ?? 0.0).toDouble(),
      newStockQuantity: (data['new_stock_quantity'] ?? 0.0).toDouble(),
      timestamp:
          DateTime.parse(data['timestamp'] ?? DateTime.now().toIso8601String()),
      userId: data['user_id'] ?? '',
      type: parsedType,
      notes: data['notes'],
      warehouseId: data['warehouse_id'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id.isEmpty ? const Uuid().v4() : id,
      'product_id': productId,
      'quantity_change': quantityChange,
      'new_stock_quantity': newStockQuantity,
      'timestamp': timestamp.toIso8601String(),
      'user_id': userId,
      'type': type.name,
      'notes': notes,
      'warehouse_id': warehouseId,
    };
  }
}
