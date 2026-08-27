class NotificationModel {
  final String id;
  final String title;
  final String body;
  final String? type;
  final String? method;
  final String? ownerId;
  final String? createdBy;
  final String? receiver;
  final List<String> receivers;
  final String createdAt;

  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    this.type,
    this.method,
    this.ownerId,
    this.createdBy,
    this.receiver,
    this.receivers = const [],
    this.createdAt = '',
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    List<String> recs = [];
    if (json['receivers'] is List) {
      recs = (json['receivers'] as List).map((e) => e.toString()).toList();
    }

    return NotificationModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Notification',
      body: json['body']?.toString() ?? '',
      type: json['type']?.toString(),
      method: json['method']?.toString(),
      ownerId: json['ownerId']?.toString(),
      createdBy: json['createdBy']?.toString(),
      receiver: json['receiver']?.toString(),
      receivers: recs,
      createdAt: json['createdAt']?.toString() ?? '',
    );
  }
}
