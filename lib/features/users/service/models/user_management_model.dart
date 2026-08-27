import 'package:akeray_owners/features/auth/service/models/auth_model.dart';

class UserAccountModel {
  final String id;
  final String name;
  final String email;
  final String phoneNumber;
  final String gender;
  final UserRole role;
  final bool enabled;
  final bool isArchived;
  final String createdAt;
  final UserAddress address;

  UserAccountModel({
    required this.id,
    required this.name,
    this.email = '',
    required this.phoneNumber,
    this.gender = 'male',
    required this.role,
    this.enabled = true,
    this.isArchived = false,
    this.createdAt = '',
    required this.address,
  });

  factory UserAccountModel.fromJson(Map<String, dynamic> json) {
    return UserAccountModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'User',
      email: json['email']?.toString() ?? '',
      phoneNumber: json['phoneNumber']?.toString() ?? '',
      gender: json['gender']?.toString() ?? 'male',
      role: UserRole.fromJson(json['role'] is Map<String, dynamic> ? json['role'] : null),
      enabled: json['enabled'] != false,
      isArchived: json['deletedAt'] != null || json['isArchived'] == true,
      createdAt: json['createdAt']?.toString() ?? '',
      address: UserAddress.fromJson(json['address'] is Map<String, dynamic> ? json['address'] : null),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phoneNumber': phoneNumber,
      'gender': gender,
      'role': role.toJson(),
      'enabled': enabled,
      'address': address.toJson(),
    };
  }
}

class UserStatsSummary {
  final int totalUsers;
  final int activeUsers;
  final int inactiveUsers;

  const UserStatsSummary({
    this.totalUsers = 0,
    this.activeUsers = 0,
    this.inactiveUsers = 0,
  });
}
