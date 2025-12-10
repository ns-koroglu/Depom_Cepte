

part of 'transaction_model.dart';





class TransactionModelAdapter extends TypeAdapter<TransactionModel> {
  @override
  final int typeId = 3;

  @override
  TransactionModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TransactionModel(
      id: fields[0] as String,
      productId: fields[1] as String,
      quantityChange: fields[2] as double,
      newStockQuantity: fields[3] as double,
      timestamp: fields[4] as DateTime,
      userId: fields[5] as String,
      type: fields[6] as TransactionType,
      notes: fields[7] as String?,
      warehouseId: fields[8] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, TransactionModel obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.productId)
      ..writeByte(2)
      ..write(obj.quantityChange)
      ..writeByte(3)
      ..write(obj.newStockQuantity)
      ..writeByte(4)
      ..write(obj.timestamp)
      ..writeByte(5)
      ..write(obj.userId)
      ..writeByte(6)
      ..write(obj.type)
      ..writeByte(7)
      ..write(obj.notes)
      ..writeByte(8)
      ..write(obj.warehouseId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TransactionModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
