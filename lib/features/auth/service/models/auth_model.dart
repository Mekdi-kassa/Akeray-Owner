class AuthResponse {
  final String accessToken;
  final String? refreshToken;
  final String? message;

  AuthResponse({
    required this.accessToken,
    this.refreshToken,
    this.message,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      accessToken: json['accessToken'] ?? json['access_token'] ?? json['token'] ?? '',
      refreshToken: json['refreshToken'] ?? json['refresh_token'],
      message: json['message'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'message': message,
    };
  }
}

class UserRole {
  final String id;
  final String key;
  final String name;

  UserRole({
    required this.id,
    required this.key,
    required this.name,
  });

  factory UserRole.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return UserRole(id: '', key: 'owner', name: 'Owner');
    }
    return UserRole(
      id: json['id']?.toString() ?? '',
      key: json['key']?.toString() ?? 'owner',
      name: json['name']?.toString() ?? 'Owner',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'key': key,
      'name': name,
    };
  }
}

class UserAddress {
  final String city;
  final String subCity;
  final String woreda;
  final String country;
  final String houseNumber;

  UserAddress({
    this.city = '',
    this.subCity = '',
    this.woreda = '',
    this.country = '',
    this.houseNumber = '',
  });

  factory UserAddress.fromJson(Map<String, dynamic>? json) {
    if (json == null) return UserAddress();
    return UserAddress(
      city: json['city']?.toString() ?? '',
      subCity: json['subCity']?.toString() ?? '',
      woreda: json['woreda']?.toString() ?? '',
      country: json['country']?.toString() ?? '',
      houseNumber: json['houseNumber']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'city': city,
      'subCity': subCity,
      'woreda': woreda,
      'country': country,
      'houseNumber': houseNumber,
    };
  }
}

class UserProfile {
  final String id;
  final String name;
  final String email;
  final String phoneNumber;
  final String? gender;
  final String type;
  final UserRole role;
  final List<String> permissions;
  final UserAddress address;
  final String? profileImageFilename;

  UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.phoneNumber,
    this.gender,
    required this.type,
    required this.role,
    this.permissions = const [],
    required this.address,
    this.profileImageFilename,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    var rawPermissions = json['permissions'];
    List<String> perms = [];
    if (rawPermissions is List) {
      perms = rawPermissions.map((e) => e.toString()).toList();
    }

    return UserProfile(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phoneNumber: json['phoneNumber']?.toString() ?? '',
      gender: json['gender']?.toString(),
      type: json['type']?.toString() ?? 'owner',
      role: UserRole.fromJson(json['role'] is Map<String, dynamic> ? json['role'] : null),
      permissions: perms,
      address: UserAddress.fromJson(json['address'] is Map<String, dynamic> ? json['address'] : null),
      profileImageFilename: json['profileImageFilename']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phoneNumber': phoneNumber,
      'gender': gender,
      'type': type,
      'role': role.toJson(),
      'permissions': permissions,
      'address': address.toJson(),
      'profileImageFilename': profileImageFilename,
    };
  }
}

class OwnerDetails {
  final String id;
  final String parentOwnerId;
  final String name;
  final String email;
  final String phoneNumber;
  final num pricePerMonth;
  final String ownerStatus;
  final bool isParent;
  final String paymentFrequency;
  final UserAddress address;

  OwnerDetails({
    required this.id,
    required this.parentOwnerId,
    required this.name,
    required this.email,
    required this.phoneNumber,
    this.pricePerMonth = 0,
    this.ownerStatus = 'Active',
    this.isParent = true,
    this.paymentFrequency = 'Monthly',
    required this.address,
  });

  factory OwnerDetails.fromJson(Map<String, dynamic> json) {
    return OwnerDetails(
      id: json['id']?.toString() ?? '',
      parentOwnerId: json['parentOwnerId']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phoneNumber: json['phoneNumber']?.toString() ?? '',
      pricePerMonth: json['pricePerMonth'] is num ? json['pricePerMonth'] : 0,
      ownerStatus: json['ownerStatus']?.toString() ?? 'Active',
      isParent: json['isParent'] == true,
      paymentFrequency: json['paymentFrequency']?.toString() ?? 'Monthly',
      address: UserAddress.fromJson(json['address'] is Map<String, dynamic> ? json['address'] : null),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'parentOwnerId': parentOwnerId,
      'name': name,
      'email': email,
      'phoneNumber': phoneNumber,
      'pricePerMonth': pricePerMonth,
      'ownerStatus': ownerStatus,
      'isParent': isParent,
      'paymentFrequency': paymentFrequency,
      'address': address.toJson(),
    };
  }
}
