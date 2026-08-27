class ParkingActivityModel {
  final String id;
  final String licensePlate;
  final String phoneNumber;
  final String? parkingLotId;
  final String parkingLotName;
  final String entryTime;
  final String? exitTime;
  final num price;
  final String status;
  final bool isArchived;
  final String createdAt;

  ParkingActivityModel({
    required this.id,
    required this.licensePlate,
    required this.phoneNumber,
    this.parkingLotId,
    this.parkingLotName = 'Parking Lot',
    required this.entryTime,
    this.exitTime,
    this.price = 0,
    this.status = 'Active',
    this.isArchived = false,
    this.createdAt = '',
  });

  factory ParkingActivityModel.fromJson(Map<String, dynamic> json) {
    String pName = 'Parking Lot';
    if (json['parkingLot'] is Map<String, dynamic> && json['parkingLot']['name'] != null) {
      pName = json['parkingLot']['name'].toString();
    }

    final p = json['price'] is num ? json['price'] : (num.tryParse(json['price']?.toString() ?? '0') ?? 0);
    final stat = json['status']?.toString() ?? (json['exitTime'] != null ? 'Completed' : 'Active');

    return ParkingActivityModel(
      id: json['id']?.toString() ?? '',
      licensePlate: json['licensePlate']?.toString() ?? json['plateNumber']?.toString() ?? '',
      phoneNumber: json['phoneNumber']?.toString() ?? '',
      parkingLotId: json['parkingLotId']?.toString(),
      parkingLotName: pName,
      entryTime: json['entryTime']?.toString() ?? json['createdAt']?.toString() ?? '',
      exitTime: json['exitTime']?.toString(),
      price: p,
      status: stat,
      isArchived: json['deletedAt'] != null || json['isArchived'] == true,
      createdAt: json['createdAt']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'licensePlate': licensePlate,
      'phoneNumber': phoneNumber,
      'parkingLotId': parkingLotId,
      'entryTime': entryTime,
      'exitTime': exitTime,
      'price': price,
      'status': status,
    };
  }
}

class ParkingActivityStatsSummary {
  final int totalParkingActivities;

  const ParkingActivityStatsSummary({
    this.totalParkingActivities = 0,
  });
}
