

import 'package:hive/hive.dart';

part 'user_model.g.dart';

enum UserRole { admin, depo, tezgah }

extension UserRoleExtension on UserRole {
  String get displayName {
    switch (this) {
      case UserRole.admin:
        return 'Admin';
      case UserRole.depo:
        return 'Depo';
      case UserRole.tezgah:
        return 'Tezgah';
    }
  }
}

@HiveType(typeId: 0)
class UserModel extends HiveObject {
  @HiveField(0)
  final String uid;

  @HiveField(1)
  String? email;

  @HiveField(2)
  String? name;

  @HiveField(3)
  UserRole role;

  @HiveField(4)
  List<String> fcmTokens;

  @HiveField(5)
  String? branchId;

  @HiveField(6)
  bool mustChangePassword;

  UserModel({
    required this.uid,
    this.email,
    this.name,
    this.role = UserRole.depo,
    this.fcmTokens = const [],
    this.branchId,
    this.mustChangePassword = false,
  });

  


  

  factory UserModel.fromMap(Map<String, dynamic> data, String documentId) {
    final tokensFromDb = data['fcm_tokens'];
    final List<String> fcmTokens =
        tokensFromDb is List ? List<String>.from(tokensFromDb) : [];

    
    String roleString =
        data['role'] as String? ?? 'depo'; 

    return UserModel(
      uid: documentId,
      email: data['email'],
      name: data['name'],
      branchId: data['branch_id'],
      
      
      role: UserRole.values.firstWhere(
        (e) => e.name == roleString,
        orElse: () =>
            UserRole.depo, 
      ),
      fcmTokens: fcmTokens,
      mustChangePassword: data['must_change_password'] as bool? ?? false,
    );
  }
  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'name': name,
      'role': role.name,
      'fcm_tokens': fcmTokens,
      'branch_id': branchId,
      'must_change_password': mustChangePassword,
    };
  }
}
