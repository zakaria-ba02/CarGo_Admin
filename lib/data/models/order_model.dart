import 'user_model.dart';
import 'service_model.dart';
import 'vehicle_model.dart';

class OrderModel {
  final String? id;
  final String userId;
  final UserModel? user;
  final String? vehicleId;
  final VehicleModel? vehicle;
  final String serviceId;
  final ServiceModel? service;
  final String? driverId;
  final UserModel? driver;
  final String status;
  final String orderType;
  final double totalPrice;
  final DateTime? scheduledAt;
  final DateTime? acceptedAt;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final int? estimatedDuration;
  final int? actualDuration;
  final DateTime? estimatedDeliveryTime;
  final LocationModel location;
  final List<DriverLocationRecord>? driverLocationHistory;
  final bool isLocationTrackingActive;
  final String? notes;

  // ✅ تقييم الخدمة
  final bool isRated;
  final double? rating;
  final String? ratingComment;

  // ✅ إضافة: تقييم السائق
  final bool isDriverRated;
  final double? driverRating;
  final String? driverRatingComment;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  OrderModel({
    this.id,
    required this.userId,
    this.user,
    this.vehicleId,
    this.vehicle,
    required this.serviceId,
    this.service,
    this.driverId,
    this.driver,
    this.status = 'pending',
    this.orderType = 'immediate',
    this.totalPrice = 0,
    this.scheduledAt,
    this.acceptedAt,
    this.startedAt,
    this.completedAt,
    this.estimatedDuration,
    this.actualDuration,
    this.estimatedDeliveryTime,
    required this.location,
    this.driverLocationHistory,
    this.isLocationTrackingActive = false,
    this.notes,
    this.isRated = false,
    this.rating,
    this.ratingComment,
    this.isDriverRated = false,
    this.driverRating,
    this.driverRatingComment,
    this.createdAt,
    this.updatedAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['_id']?.toString() ?? json['id']?.toString(),
      userId: json['userId'] is Map
          ? json['userId']['_id']?.toString() ?? ''
          : json['userId']?.toString() ?? '',
      user: json['userId'] is Map ? UserModel.fromJson(json['userId']) : null,
      vehicleId: json['vehicleId'] is Map
          ? json['vehicleId']['_id']?.toString()
          : json['vehicleId']?.toString(),
      vehicle: json['vehicleId'] is Map
          ? VehicleModel.fromJson(json['vehicleId'])
          : null,
      serviceId: json['serviceId'] is Map
          ? json['serviceId']['_id']?.toString() ?? ''
          : json['serviceId']?.toString() ?? '',
      service: json['serviceId'] is Map
          ? ServiceModel.fromJson(json['serviceId'])
          : null,
      driverId: json['driverId'] is Map
          ? json['driverId']['_id']?.toString()
          : json['driverId']?.toString(),
      driver:
      json['driverId'] is Map ? UserModel.fromJson(json['driverId']) : null,
      status: json['status'] ?? 'pending',
      orderType: json['orderType'] ?? 'immediate',
      totalPrice: (json['totalPrice'] ?? 0).toDouble(),
      scheduledAt: json['scheduledAt'] != null
          ? DateTime.tryParse(json['scheduledAt'])
          : null,
      acceptedAt: json['acceptedAt'] != null
          ? DateTime.tryParse(json['acceptedAt'])
          : null,
      startedAt: json['startedAt'] != null
          ? DateTime.tryParse(json['startedAt'])
          : null,
      completedAt: json['completedAt'] != null
          ? DateTime.tryParse(json['completedAt'])
          : null,
      estimatedDuration: json['estimatedDuration'],
      actualDuration: json['actualDuration'],
      estimatedDeliveryTime: json['estimatedDeliveryTime'] != null
          ? DateTime.tryParse(json['estimatedDeliveryTime'])
          : null,
      location: json['location'] != null
          ? LocationModel.fromJson(json['location'])
          : LocationModel(latitude: 0, longitude: 0, address: ''),
      driverLocationHistory: json['driverLocationHistory'] != null
          ? (json['driverLocationHistory'] as List)
          .map((e) => DriverLocationRecord.fromJson(e))
          .toList()
          : null,
      isLocationTrackingActive: json['isLocationTrackingActive'] ?? false,
      notes: json['notes'],
      // تقييم الخدمة
      isRated: json['isRated'] ?? false,
      rating: json['rating']?.toDouble(),
      ratingComment: json['ratingComment'],
      // ✅ تقييم السائق
      isDriverRated: json['isDriverRated'] ?? false,
      driverRating: json['driverRating']?.toDouble(),
      driverRatingComment: json['driverRatingComment'],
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
      if (vehicleId != null) 'vehicleId': vehicleId,
      'serviceId': serviceId,
      if (driverId != null) 'driverId': driverId,
      'status': status,
      'orderType': orderType,
      'totalPrice': totalPrice,
      if (scheduledAt != null) 'scheduledAt': scheduledAt!.toIso8601String(),
      'location': location.toJson(),
      if (notes != null) 'notes': notes,
    };
  }

  OrderModel copyWith({
    String? id,
    String? userId,
    UserModel? user,
    String? vehicleId,
    VehicleModel? vehicle,
    String? serviceId,
    ServiceModel? service,
    String? driverId,
    UserModel? driver,
    String? status,
    String? orderType,
    double? totalPrice,
    DateTime? scheduledAt,
    DateTime? acceptedAt,
    DateTime? startedAt,
    DateTime? completedAt,
    int? estimatedDuration,
    int? actualDuration,
    DateTime? estimatedDeliveryTime,
    LocationModel? location,
    List<DriverLocationRecord>? driverLocationHistory,
    bool? isLocationTrackingActive,
    String? notes,
    bool? isRated,
    double? rating,
    String? ratingComment,
    bool? isDriverRated,
    double? driverRating,
    String? driverRatingComment,
  }) {
    return OrderModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      user: user ?? this.user,
      vehicleId: vehicleId ?? this.vehicleId,
      vehicle: vehicle ?? this.vehicle,
      serviceId: serviceId ?? this.serviceId,
      service: service ?? this.service,
      driverId: driverId ?? this.driverId,
      driver: driver ?? this.driver,
      status: status ?? this.status,
      orderType: orderType ?? this.orderType,
      totalPrice: totalPrice ?? this.totalPrice,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      estimatedDuration: estimatedDuration ?? this.estimatedDuration,
      actualDuration: actualDuration ?? this.actualDuration,
      estimatedDeliveryTime:
      estimatedDeliveryTime ?? this.estimatedDeliveryTime,
      location: location ?? this.location,
      driverLocationHistory:
      driverLocationHistory ?? this.driverLocationHistory,
      isLocationTrackingActive:
      isLocationTrackingActive ?? this.isLocationTrackingActive,
      notes: notes ?? this.notes,
      isRated: isRated ?? this.isRated,
      rating: rating ?? this.rating,
      ratingComment: ratingComment ?? this.ratingComment,
      isDriverRated: isDriverRated ?? this.isDriverRated,
      driverRating: driverRating ?? this.driverRating,
      driverRatingComment: driverRatingComment ?? this.driverRatingComment,
    );
  }

  // ✅ Getters للحالة
  bool get isPending => status == 'pending';
  bool get isAccepted => status == 'accepted';
  bool get isOnTheWay => status == 'on_the_way';
  bool get isInProgress => status == 'in_progress';
  bool get isCompleted => status == 'completed';
  bool get isCancelled => status == 'cancelled';
  bool get isFailed => status == 'failed';
  bool get isImmediate => orderType == 'immediate';
  bool get isScheduled => orderType == 'scheduled';
  bool get canCancel => isPending || isAccepted;
  bool get hasDriver => driverId != null && driverId!.isNotEmpty;

  // ✅ Getters للتقييم
  /// هل يمكن تقييم الخدمة؟
  bool get canRate => isCompleted && !isRated;

  /// هل يمكن تقييم السائق؟
  bool get canRateDriver => isCompleted && !isDriverRated && hasDriver;

  /// هل يمكن تقييم أي شيء (الخدمة أو السائق)؟
  bool get canRateAny => canRate || canRateDriver;

  /// هل يوجد أي تقييم (للخدمة أو السائق)؟
  bool get hasAnyRating => isRated || isDriverRated;

  /// هل تم التقييم الكامل؟
  bool get isFullyRated {
    if (hasDriver) {
      return isRated && isDriverRated;
    }
    return isRated;
  }

  // ✅ Getters للمعلومات
  String get customerName => user?.name ?? 'عميل غير معروف';
  String get customerPhone => user?.phone ?? '-';
  String get driverName => driver?.name ?? 'لم يتم التعيين';
  String get serviceName => service?.name ?? 'خدمة غير معروفة';
  String get vehicleInfo => vehicle != null
      ? '${vehicle!.make} ${vehicle!.model} - ${vehicle!.plateNumber}'
      : 'لا توجد مركبة';

  /// الحصول على نص الحالة بالعربي
  String get statusArabic {
    switch (status) {
      case 'pending':
        return 'قيد الانتظار';
      case 'accepted':
        return 'تم القبول';
      case 'on_the_way':
        return 'في الطريق';
      case 'in_progress':
        return 'قيد التنفيذ';
      case 'completed':
        return 'مكتمل';
      case 'cancelled':
        return 'ملغي';
      case 'failed':
        return 'فشل';
      default:
        return status;
    }
  }

  /// الحصول على نص حالة التقييم
  String get ratingStatusArabic {
    if (isFullyRated) {
      return 'تم التقييم';
    } else if (hasAnyRating) {
      return 'تقييم جزئي';
    } else if (canRateAny) {
      return 'بانتظار التقييم';
    }
    return '';
  }
}

class DriverLocationRecord {
  final double latitude;
  final double longitude;
  final String address;
  final DateTime recordedAt;
  final double? distanceFromDestination;

  DriverLocationRecord({
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.recordedAt,
    this.distanceFromDestination,
  });

  factory DriverLocationRecord.fromJson(Map<String, dynamic> json) {
    return DriverLocationRecord(
      latitude: (json['latitude'] ?? 0).toDouble(),
      longitude: (json['longitude'] ?? 0).toDouble(),
      address: json['address'] ?? '',
      recordedAt: json['recordedAt'] != null
          ? DateTime.parse(json['recordedAt'])
          : DateTime.now(),
      distanceFromDestination: json['distanceFromDestination']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'recordedAt': recordedAt.toIso8601String(),
      if (distanceFromDestination != null)
        'distanceFromDestination': distanceFromDestination,
    };
  }
}

class OrderStatistics {
  final String status;
  final int count;
  final double totalAmount;

  OrderStatistics({
    required this.status,
    required this.count,
    required this.totalAmount,
  });

  factory OrderStatistics.fromJson(Map<String, dynamic> json) {
    return OrderStatistics(
      status: json['_id'] ?? '',
      count: json['count'] ?? 0,
      totalAmount: (json['totalAmount'] ?? 0).toDouble(),
    );
  }
}

// ✅ إضافة: كلاس طلب التقييم
class RateOrderRequest {
  final double rating;
  final String? comment;
  final double? driverRating;
  final String? driverComment;

  RateOrderRequest({
    required this.rating,
    this.comment,
    this.driverRating,
    this.driverComment,
  });

  Map<String, dynamic> toJson() {
    return {
      'rating': rating,
      if (comment != null && comment!.isNotEmpty) 'comment': comment,
      if (driverRating != null) 'driverRating': driverRating,
      if (driverComment != null && driverComment!.isNotEmpty)
        'driverComment': driverComment,
    };
  }
}

// ✅ إضافة: إحصائيات التقييمات
class RatingStatistics {
  final int totalCompleted;
  final int totalRated;
  final double avgServiceRating;
  final int totalDriverRated;
  final double avgDriverRating;

  RatingStatistics({
    this.totalCompleted = 0,
    this.totalRated = 0,
    this.avgServiceRating = 0,
    this.totalDriverRated = 0,
    this.avgDriverRating = 0,
  });

  factory RatingStatistics.fromJson(Map<String, dynamic> json) {
    return RatingStatistics(
      totalCompleted: json['totalCompleted'] ?? 0,
      totalRated: json['totalRated'] ?? 0,
      avgServiceRating: (json['avgServiceRating'] ?? 0).toDouble(),
      totalDriverRated: json['totalDriverRated'] ?? 0,
      avgDriverRating: (json['avgDriverRating'] ?? 0).toDouble(),
    );
  }
}