

import 'package:hive/hive.dart';

part 'product_model.g.dart';

double _parseDouble(dynamic value) {
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

@HiveType(typeId: 2)
class ProductModel extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  String name;
  @HiveField(2)
  String? barcode;
  @HiveField(3)
  String categoryId;
  @HiveField(4) 
  String branchId;
  @HiveField(5)
  String? imageUrl;
  @HiveField(6)
  DateTime lastUpdated;
  @HiveField(7)
  double criticalStockLevel;
  @HiveField(8)
  double warehouseStock;
  @HiveField(9)
  double counterStock;
  @HiveField(10)
  String? shelfInfo;
  @HiveField(11)
  String unit;
  @HiveField(12)
  DateTime? skt;
  @HiveField(13)
  String? supplier;
  @HiveField(14)
  double? maxStockLevel;
  @HiveField(15)
  DateTime? productionDate;
  @HiveField(16)
  double? purchasePrice;
  @HiveField(17)
  double? salePrice;

  ProductModel({
    required this.id,
    required this.name,
    this.barcode,
    required this.categoryId,
    required this.branchId, 
    this.imageUrl,
    required this.lastUpdated,
    this.criticalStockLevel = 0.0,
    this.warehouseStock = 0.0,
    this.counterStock = 0.0,
    this.shelfInfo,
    this.unit = 'Adet',
    this.skt,
    this.supplier,
    this.maxStockLevel,
    this.productionDate,
    this.purchasePrice,
    this.salePrice,
  });

  double get totalStock => warehouseStock + counterStock;
  double get stock => totalStock;

  
  bool get isLowStock => totalStock <= criticalStockLevel;

  
  double get minStock => criticalStockLevel;

  factory ProductModel.fromMap(Map<String, dynamic> data, String documentId) {
    double warehouseStock = _parseDouble(data['warehouse_stock']);
    double counterStock = _parseDouble(data['counter_stock']);

    if (warehouseStock == 0.0 && counterStock == 0.0) {
      if (data.containsKey('current_stock')) {
        warehouseStock = _parseDouble(data['current_stock']);
      }
    }

    return ProductModel(
      id: documentId,
      name: data['name'] ?? '',
      barcode: data['barcode'],
      categoryId: data['category_id'] ?? '',
      branchId: data['branch_id'] ?? '', 
      imageUrl: data['image_url'],
      lastUpdated:
          DateTime.tryParse(data['last_updated'] ?? '') ?? DateTime.now(),
      criticalStockLevel: _parseDouble(data['critical_stock_level']),
      warehouseStock: warehouseStock,
      counterStock: counterStock,
      shelfInfo: data['shelf_info'],
      unit: data['unit'] ?? 'Adet',
      skt: data['skt'] != null ? DateTime.tryParse(data['skt']) : null,
      supplier: data['supplier'],
      maxStockLevel: data['max_stock_level'] != null
          ? _parseDouble(data['max_stock_level'])
          : null,
      productionDate: data['production_date'] != null
          ? DateTime.tryParse(data['production_date'])
          : null,
      purchasePrice: data['purchase_price'] != null
          ? _parseDouble(data['purchase_price'])
          : null,
      salePrice:
          data['sale_price'] != null ? _parseDouble(data['sale_price']) : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'barcode': barcode,
      'category_id': categoryId,
      'branch_id': branchId, 
      'image_url': imageUrl,
      'last_updated': lastUpdated.toIso8601String(),
      'critical_stock_level': criticalStockLevel,
      'warehouse_stock': warehouseStock,
      'counter_stock': counterStock,
      'shelf_info': shelfInfo,
      'unit': unit,
      'skt': skt?.toIso8601String(),
      'supplier': supplier,
      'max_stock_level': maxStockLevel,
      'production_date': productionDate?.toIso8601String(),
      'purchase_price': purchasePrice,
      'sale_price': salePrice,
    };
  }
}
