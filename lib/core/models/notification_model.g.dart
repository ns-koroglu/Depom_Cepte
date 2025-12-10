

part of 'notification_model.dart';





class NotificationModelAdapter extends TypeAdapter<NotificationModel> {
  @override
  final int typeId = 4;

  @override
  NotificationModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return NotificationModel(
      id: fields[0] as String,
      title: fields[1] as String,
      body: fields[2] as String,
      createdAt: fields[3] as DateTime,
      productId: fields[4] as String?,
      isRead: fields[5] as bool,
      targetRole: fields[6] as String?,
      type: fields[7] as String?,
      data: (fields[8] as Map?)?.cast<String, dynamic>(),
      userId: fields[9] as String?,
      branchId: fields[10] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, NotificationModel obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.body)
      ..writeByte(3)
      ..write(obj.createdAt)
      ..writeByte(4)
      ..write(obj.productId)
      ..writeByte(5)
      ..write(obj.isRead)
      ..writeByte(6)
      ..write(obj.targetRole)
      ..writeByte(7)
      ..write(obj.type)
      ..writeByte(8)
      ..write(obj.data)
      ..writeByte(9)
      ..write(obj.userId)
      ..writeByte(10)
      ..write(obj.branchId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NotificationModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
