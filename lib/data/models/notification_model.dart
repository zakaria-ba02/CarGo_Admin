class NotificationModel {
  final String? id;
  final String userId;
  final String title;
  final String message;
  final String? orderId;
  final bool isRead;
  final Map<String, dynamic>? data;
  final String type;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  NotificationModel({
    this.id,
    required this.userId,
    required this.title,
    required this.message,
    this.orderId,
    this.isRead = false,
    this.data,
    this.type = 'system',
    this.createdAt,
    this.updatedAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['_id']?.toString() ?? json['id']?.toString(),
      userId: json['userId'] is Map
          ? json['userId']['_id']?.toString() ?? ''
          : json['userId']?.toString() ?? '',
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      orderId: json['orderId'] is Map
          ? json['orderId']['_id']?.toString()
          : json['orderId']?.toString(),
      isRead: json['isRead'] ?? false,
      data: json['data'] != null
          ? Map<String, dynamic>.from(json['data'])
          : null,
      type: json['type'] ?? 'system',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) '_id': id,
      'userId': userId,
      'title': title,
      'message': message,
      if (orderId != null) 'orderId': orderId,
      'isRead': isRead,
      if (data != null) 'data': data,
      'type': type,
    };
  }

  NotificationModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? message,
    String? orderId,
    bool? isRead,
    Map<String, dynamic>? data,
    String? type,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      message: message ?? this.message,
      orderId: orderId ?? this.orderId,
      isRead: isRead ?? this.isRead,
      data: data ?? this.data,
      type: type ?? this.type,
    );
  }

  bool get isOrderUpdate => type == 'order_update';
  bool get isDriverAssigned => type == 'driver_assigned';
  bool get isOrderCompleted => type == 'order_completed';
  bool get isPayment => type == 'payment';
  bool get isSystem => type == 'system';
}