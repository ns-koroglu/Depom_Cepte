

import 'package:hive/hive.dart';

part 'requisition_model.g.dart';


double _parseDouble(dynamic value) {
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

enum RequisitionStatus { pending, fulfilled, rejected }

@HiveType(typeId: 6)
class RequisitionModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String productId;

  @HiveField(2)
  final String productName;

  @HiveField(3)
  final double requestedQuantity;

  @HiveField(4)
  final String requestedByUid;

  @HiveField(5)
  final DateTime createdAt;

  @HiveField(6)
  RequisitionStatus status;

  @HiveField(7)
  String? fulfilledByUid;

  @HiveField(8)
  DateTime? fulfilledAt;

  
  @HiveField(9)
  String? batchId;

  
  @HiveField(10)
  String? requestedByName;

  
  @HiveField(11)
  final String branchId;

  RequisitionModel({
    required this.id,
    required this.productId,
    required this.productName,
    required this.requestedQuantity,
    required this.requestedByUid,
    required this.createdAt,
    required this.branchId,
    this.status = RequisitionStatus.pending,
    this.fulfilledByUid,
    this.fulfilledAt,
    this.batchId,
    this.requestedByName,
  });

  factory RequisitionModel.fromMap(
      Map<String, dynamic> data, String documentId) {
    String statusString = data['status'] ?? 'pending';

    return RequisitionModel(
      id: documentId,
      productId: data['product_id'] ?? '',
      productName: data['product_name'] ?? '',
      requestedQuantity: _parseDouble(data['requested_quantity']),
      requestedByUid: data['requested_by_uid'] ?? '',
      createdAt: DateTime.tryParse(data['created_at'] ?? '') ?? DateTime.now(),
      status: RequisitionStatus.values.firstWhere(
        (e) => e.name == statusString,
        orElse: () => RequisitionStatus.pending,
      ),
      fulfilledByUid: data['fulfilled_by_uid'],
      fulfilledAt: data['fulfilled_at'] != null
          ? DateTime.tryParse(data['fulfilled_at'])
          : null,
      batchId: data['batch_id'],
      requestedByName: data['requested_by_name'],
      branchId: data['branch_id'] ?? '', 
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'product_id': productId,
      'product_name': productName,
      'requested_quantity': requestedQuantity,
      'requested_by_uid': requestedByUid,
      'created_at': createdAt.toIso8601String(),
      'status': status.name,
      'fulfilled_by_uid': fulfilledByUid,
      'fulfilled_at': fulfilledAt?.toIso8601String(),
      'batch_id': batchId,
      'requested_by_name': requestedByName,
      'branch_id': branchId, 
    };
  }
}
