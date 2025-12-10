

part of 'requisition_model.dart';





class RequisitionModelAdapter extends TypeAdapter<RequisitionModel> {
  @override
  final int typeId = 6;

  @override
  RequisitionModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return RequisitionModel(
      id: fields[0] as String,
      productId: fields[1] as String,
      productName: fields[2] as String,
      requestedQuantity: fields[3] as double,
      requestedByUid: fields[4] as String,
      createdAt: fields[5] as DateTime,
      branchId: fields[11] as String,
      status: fields[6] as RequisitionStatus,
      fulfilledByUid: fields[7] as String?,
      fulfilledAt: fields[8] as DateTime?,
      batchId: fields[9] as String?,
      requestedByName: fields[10] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, RequisitionModel obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.productId)
      ..writeByte(2)
      ..write(obj.productName)
      ..writeByte(3)
      ..write(obj.requestedQuantity)
      ..writeByte(4)
      ..write(obj.requestedByUid)
      ..writeByte(5)
      ..write(obj.createdAt)
      ..writeByte(6)
      ..write(obj.status)
      ..writeByte(7)
      ..write(obj.fulfilledByUid)
      ..writeByte(8)
      ..write(obj.fulfilledAt)
      ..writeByte(9)
      ..write(obj.batchId)
      ..writeByte(10)
      ..write(obj.requestedByName)
      ..writeByte(11)
      ..write(obj.branchId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RequisitionModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
