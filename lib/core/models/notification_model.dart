

import 'package:hive/hive.dart';

part 'notification_model.g.dart';

@HiveType(typeId: 4)
class NotificationModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String body;

  
  @HiveField(3)
  final DateTime createdAt;

  @HiveField(4)
  final String? productId;

  @HiveField(5)
  bool isRead;

  @HiveField(6)
  final String? targetRole;

  @HiveField(7)
  final String? type;

  @HiveField(8)
  final Map<String, dynamic>? data;

  @HiveField(9)
  final String? userId;

  
  @HiveField(10)
  final String? branchId;

  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt, 
    this.productId,
    this.isRead = false,
    this.targetRole,
    this.type,
    this.data,
    this.userId,
    this.branchId, 
  });

  factory NotificationModel.fromMap(
      Map<String, dynamic> data, String documentId) {
    return NotificationModel(
      id: documentId,
      title: data['title'] ?? '',
      body: data['body'] ?? '',
      
      createdAt: DateTime.parse(data['created_at'] ??
          data['timestamp'] ??
          DateTime.now().toIso8601String()),
      productId: data['product_id'],
      isRead: data['is_read'] ?? false,
      targetRole: data['target_role'],
      type: data['type'],
      data: data['data'] as Map<String, dynamic>?,
      userId: data['user_id'],
      branchId: data['branch_id'], 
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'body': body,
      
      'created_at': createdAt.toIso8601String(),
      'product_id': productId,
      'is_read': isRead,
      'target_role': targetRole,
      'type': type,
      'data': data,
      'user_id': userId,
      'branch_id': branchId, 
    };
  }

  static fromJson(map) {}
}
