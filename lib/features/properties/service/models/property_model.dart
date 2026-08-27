class UnitModel {
  final String id;
  final String propertyId;
  final String name;
  final String? floor;
  final String? type;
  final num? area;
  final num? price;
  final String status;
  final bool enabled;
  final String? description;

  UnitModel({
    required this.id,
    required this.propertyId,
    required this.name,
    this.floor,
    this.type,
    this.area,
    this.price,
    this.status = 'Vacant',
    this.enabled = true,
    this.description,
  });

  factory UnitModel.fromJson(Map<String, dynamic> json) {
    return UnitModel(
      id: json['id']?.toString() ?? '',
      propertyId: json['propertyId']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Unit',
      floor: json['floor']?.toString(),
      type: json['type']?.toString(),
      area: json['area'] is num ? json['area'] : null,
      price: json['price'] is num ? json['price'] : null,
      status: json['status']?.toString() ?? 'Vacant',
      enabled: json['enabled'] != false,
      description: json['description']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'propertyId': propertyId,
      'name': name,
      'floor': floor,
      'type': type,
      'area': area,
      'price': price,
      'status': status,
      'enabled': enabled,
      'description': description,
    };
  }
}

class PropertyModel {
  final String id;
  final String ownerId;
  final String name;
  final String? propertyType;
  final String? description;
  final String? address;
  final String? country;
  final String? city;
  final String? subCity;
  final String? woreda;
  final String? houseNumber;
  final int unitsCount;
  final String status;
  final bool enabled;
  final List<UnitModel> units;
  final String createdAt;

  PropertyModel({
    required this.id,
    required this.ownerId,
    required this.name,
    this.propertyType,
    this.description,
    this.address,
    this.country = 'Ethiopia',
    this.city,
    this.subCity,
    this.woreda,
    this.houseNumber,
    this.unitsCount = 0,
    this.status = 'Active',
    this.enabled = true,
    this.units = const [],
    this.createdAt = '',
  });

  factory PropertyModel.fromJson(Map<String, dynamic> json) {
    List<UnitModel> unitsList = [];
    if (json['units'] is List) {
      unitsList = (json['units'] as List)
          .map((u) => UnitModel.fromJson(u))
          .toList();
    }

    String countryStr = 'Ethiopia';
    String cityStr = '';
    String subCityStr = '';
    String woredaStr = '';
    String houseNumStr = '';
    String addressStr = '';

    if (json['address'] is Map<String, dynamic>) {
      countryStr = json['address']['country']?.toString() ?? 'Ethiopia';
      cityStr = json['address']['city']?.toString() ?? '';
      subCityStr = json['address']['subCity']?.toString() ??
          json['address']['commonName']?.toString() ??
          '';
      woredaStr = json['address']['woreda']?.toString() ?? '';
      houseNumStr = json['address']['houseNumber']?.toString() ?? '';
      addressStr = json['address']['houseNumber']?.toString() ?? '';
    } else if (json['address'] is String) {
      addressStr = json['address'];
    }

    final isEnabled = json['enabled'] != false;
    final stat = json['status']?.toString() ?? (isEnabled ? 'Active' : 'Inactive');

    return PropertyModel(
      id: json['id']?.toString() ?? '',
      ownerId: json['ownerId']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Property',
      propertyType: json['propertyType']?.toString() ?? json['type']?.toString(),
      description: json['description']?.toString(),
      address: addressStr,
      country: countryStr,
      city: cityStr,
      subCity: subCityStr,
      woreda: woredaStr,
      houseNumber: houseNumStr,
      unitsCount: json['unitsCount'] is int
          ? json['unitsCount']
          : (json['_count']?['units'] ?? unitsList.length),
      status: stat,
      enabled: isEnabled,
      units: unitsList,
      createdAt: json['createdAt']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ownerId': ownerId,
      'name': name,
      'type': propertyType,
      'description': description,
      'address': {
        'country': country,
        'city': city,
        'subCity': subCity,
        'woreda': woreda,
        'houseNumber': houseNumber,
        'commonName': subCity,
      },
      'enabled': enabled,
    };
  }
}

class PropertyStatsSummary {
  final int totalProperties;
  final int activeProperties;
  final int inactiveProperties;
  final int activeUnits;
  final int deactivatedUnits;

  const PropertyStatsSummary({
    this.totalProperties = 0,
    this.activeProperties = 0,
    this.inactiveProperties = 0,
    this.activeUnits = 0,
    this.deactivatedUnits = 0,
  });
}
