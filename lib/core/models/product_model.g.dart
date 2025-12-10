

part of 'product_model.dart';





class ProductModelAdapter extends TypeAdapter<ProductModel> {
  @override
  final int typeId = 2;

  @override
  ProductModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ProductModel(
      id: fields[0] as String,
      name: fields[1] as String,
      barcode: fields[2] as String?,
      categoryId: fields[3] as String,
      branchId: fields[4] as String,
      imageUrl: fields[5] as String?,
      lastUpdated: fields[6] as DateTime,
      criticalStockLevel: fields[7] as double,
      warehouseStock: fields[8] as double,
      counterStock: fields[9] as double,
      shelfInfo: fields[10] as String?,
      unit: fields[11] as String,
      skt: fields[12] as DateTime?,
      supplier: fields[13] as String?,
      maxStockLevel: fields[14] as double?,
      productionDate: fields[15] as DateTime?,
      purchasePrice: fields[16] as double?,
      salePrice: fields[17] as double?,
    );
  }

  @override
  void write(BinaryWriter writer, ProductModel obj) {
    writer
      ..writeByte(18)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.barcode)
      ..writeByte(3)
      ..write(obj.categoryId)
      ..writeByte(4)
      ..write(obj.branchId)
      ..writeByte(5)
      ..write(obj.imageUrl)
      ..writeByte(6)
      ..write(obj.lastUpdated)
      ..writeByte(7)
      ..write(obj.criticalStockLevel)
      ..writeByte(8)
      ..write(obj.warehouseStock)
      ..writeByte(9)
      ..write(obj.counterStock)
      ..writeByte(10)
      ..write(obj.shelfInfo)
      ..writeByte(11)
      ..write(obj.unit)
      ..writeByte(12)
      ..write(obj.skt)
      ..writeByte(13)
      ..write(obj.supplier)
      ..writeByte(14)
      ..write(obj.maxStockLevel)
      ..writeByte(15)
      ..write(obj.productionDate)
      ..writeByte(16)
      ..write(obj.purchasePrice)
      ..writeByte(17)
      ..write(obj.salePrice);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProductModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
