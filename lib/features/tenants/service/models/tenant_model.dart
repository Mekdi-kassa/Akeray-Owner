import 'package:akeray_owners/features/auth/service/models/auth_model.dart';

class TenantModel {
  final String id;
  final String ownerId;
  final String? propertyId;
  final String? unitId;
  final String name;
  final String email;
  final String phoneNumber;
  final String gender;
  final String? tinNumber;
  final String? identificationFilename;
  final String? documentFilename;
  final String status;
  final bool enabled;
  final bool isArchived;
  final String? propertyName;
  final String? unitName;
  final UserAddress address;
  final String createdAt;

  TenantModel({
    required this.id,
    required this.ownerId,
    this.propertyId,
    this.unitId,
    required this.name,
    this.email = '',
    required this.phoneNumber,
    this.gender = 'male',
    this.tinNumber,
    this.identificationFilename,
    this.documentFilename,
    this.status = 'Active',
    this.enabled = true,
    this.isArchived = false,
    this.propertyName,
    this.unitName,
    required this.address,
    this.createdAt = '',
  });

  factory TenantModel.fromJson(Map<String, dynamic> json) {
    String pName = '';
    String uName = '';
    if (json['unit'] is Map<String, dynamic>) {
      uName = json['unit']['name']?.toString() ?? '';
      if (json['unit']['property'] is Map<String, dynamic>) {
        pName = json['unit']['property']['name']?.toString() ?? '';
      }
    }

    final isEnabled = json['enabled'] != false;
    final stat = json['status']?.toString() ?? (isEnabled ? 'Active' : 'Inactive');

    return TenantModel(
      id: json['id']?.toString() ?? '',
      ownerId: json['ownerId']?.toString() ?? '',
      propertyId: json['propertyId']?.toString(),
      unitId: json['unitId']?.toString(),
      name: json['name']?.toString() ?? 'Tenant',
      email: json['email']?.toString() ?? '',
      phoneNumber: json['phoneNumber']?.toString() ?? '',
      gender: json['gender']?.toString() ?? 'male',
      tinNumber: json['tinNumber']?.toString(),
      identificationFilename: json['identificationFilename']?.toString(),
      documentFilename: json['documentFilename']?.toString(),
      status: stat,
      enabled: isEnabled,
      isArchived: json['deletedAt'] != null || json['isArchived'] == true,
      propertyName: pName.isNotEmpty ? pName : null,
      unitName: uName.isNotEmpty ? uName : null,
      address: UserAddress.fromJson(json['address'] is Map<String, dynamic> ? json['address'] : null),
      createdAt: json['createdAt']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ownerId': ownerId,
      'propertyId': propertyId,
      'unitId': unitId,
      'name': name,
      'email': email,
      'phoneNumber': phoneNumber,
      'gender': gender,
      'tinNumber': tinNumber,
      'status': status,
      'enabled': enabled,
      'address': address.toJson(),
    };
  }
}

class TenantStatsSummary {
  final int totalTenants;
  final int activeTenants;
  final int inactiveTenants;

  const TenantStatsSummary({
    this.totalTenants = 0,
    this.activeTenants = 0,
    this.inactiveTenants = 0,
  });
}
