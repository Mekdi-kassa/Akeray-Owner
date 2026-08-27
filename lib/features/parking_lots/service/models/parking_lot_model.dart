class ParkingLotModel {
  final String id;
  final String name;
  final String? propertyId;
  final String propertyName;
  final int totalSlots;
  final int availableSlots;
  final bool isActive;
  final bool isArchived;
  final String createdAt;

  ParkingLotModel({
    required this.id,
    required this.name,
    this.propertyId,
    this.propertyName = 'Property',
    this.totalSlots = 0,
    this.availableSlots = 0,
    this.isActive = true,
    this.isArchived = false,
    this.createdAt = '',
  });

  factory ParkingLotModel.fromJson(Map<String, dynamic> json) {
    String pName = 'Property';
    if (json['property'] is Map<String, dynamic> && json['property']['name'] != null) {
      pName = json['property']['name'].toString();
    }

    final total = json['totalSlots'] is int
        ? json['totalSlots']
        : (int.tryParse(json['totalSlots']?.toString() ?? '0') ?? 0);
    final available = json['availableSlots'] is int
        ? json['availableSlots']
        : (int.tryParse(json['availableSlots']?.toString() ?? '$total') ?? total);

    return ParkingLotModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Parking Lot',
      propertyId: json['propertyId']?.toString(),
      propertyName: pName,
      totalSlots: total,
      availableSlots: available,
      isActive: json['isActive'] != false,
      isArchived: json['deletedAt'] != null || json['isArchived'] == true,
      createdAt: json['createdAt']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'propertyId': propertyId,
      'totalSlots': totalSlots,
      'availableSlots': availableSlots,
      'isActive': isActive,
    };
  }
}

class ParkingLotStatsSummary {
  final int totalParkingLots;

  const ParkingLotStatsSummary({
    this.totalParkingLots = 0,
  });
}
