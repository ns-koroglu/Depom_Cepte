

import 'package:hive/hive.dart';

part 'warehouse_model.g.dart';

@HiveType(typeId: 5) 
class WarehouseModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String? location;

  @HiveField(3)
  String? address;

  @HiveField(4)
  String? phone;

  WarehouseModel({
    required this.id,
    required this.name,
    this.location,
    this.address,
    this.phone,
  });

  factory WarehouseModel.fromMap(Map<String, dynamic> data, String documentId) {
    return WarehouseModel(
      id: documentId,
      name: data['name'] ?? '',
      location: data['location'],
      address: data['address'],
      phone: data['phone'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'location': location,
      'address': address,
      'phone': phone,
    };
  }
}
