import 'user_model.dart';

class DriverModel {
  final String? id;
  final String userId;
  final UserModel? user;
  final List<String> services;
  final String licenseNumber;
  final DateTime? licenseExpiry;
  final String status;
  final LocationModel? location;
  final int totalTrips;
  final double rating;
  final double totalEarnings;
  final DateTime? verifiedAt;
  final bool isVerified;
  final String? documentURL;
  final bool isActive;
  final List<String>? vehicleIds;
  final DateTime? lastOnlineAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  DriverModel({
    this.id,
    required this.userId,
    this.user,
    this.services = const [],
    required this.licenseNumber,
    this.licenseExpiry,
    this.status = 'offline',
    this.location,
    this.totalTrips = 0,
    this.rating = 5,
    this.totalEarnings = 0,
    this.verifiedAt,
    this.isVerified = false,
    this.documentURL,
    this.isActive = true,
    this.vehicleIds,
    this.lastOnlineAt,
    this.createdAt,
    this.updatedAt,
  });

  factory DriverModel.fromJson(Map<String, dynamic> json) {
    return DriverModel(
      id: json['_id']?.toString() ?? json['id']?.toString(),
      userId: json['userId'] is Map
          ? json['userId']['_id']?.toString() ?? ''
          : json['userId']?.toString() ?? '',
      user: json['userId'] is Map
          ? UserModel.fromJson(json['userId'])
          : null,
      services: json['services'] != null
          ? List<String>.from(json['services'].map((e) => e.toString()))
          : [],
      licenseNumber: json['licenseNumber'] ?? '',
      licenseExpiry: json['licenseExpiry'] != null
          ? DateTime.tryParse(json['licenseExpiry'])
          : null,
      status: json['status'] ?? 'offline',
      location: json['location'] != null
          ? LocationModel.fromJson(json['location'])
          : null,
      totalTrips: json['totalTrips'] ?? 0,
      rating: (json['rating'] ?? 5).toDouble(),
      totalEarnings: (json['totalEarnings'] ?? 0).toDouble(),
      verifiedAt: json['verifiedAt'] != null
          ? DateTime.tryParse(json['verifiedAt'])
          : null,
      isVerified: json['isVerified'] ?? false,
      documentURL: json['documentURL'],
      isActive: json['isActive'] ?? true,
      vehicleIds: json['vehicleIds'] != null
          ? List<String>.from(json['vehicleIds'].map((e) => e.toString()))
          : null,
      lastOnlineAt: json['lastOnlineAt'] != null
          ? DateTime.tryParse(json['lastOnlineAt'])
          : null,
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
      'services': services,
      'licenseNumber': licenseNumber,
      if (licenseExpiry != null) 'licenseExpiry': licenseExpiry!.toIso8601String(),
      'status': status,
      if (location != null) 'location': location!.toJson(),
      'totalTrips': totalTrips,
      'rating': rating,
      'totalEarnings': totalEarnings,
      'isVerified': isVerified,
      if (documentURL != null) 'documentURL': documentURL,
      'isActive': isActive,
      if (vehicleIds != null) 'vehicleIds': vehicleIds,
    };
  }

  DriverModel copyWith({
    String? id,
    String? userId,
    UserModel? user,
    List<String>? services,
    String? licenseNumber,
    DateTime? licenseExpiry,
    String? status,
    LocationModel? location,
    int? totalTrips,
    double? rating,
    double? totalEarnings,
    DateTime? verifiedAt,
    bool? isVerified,
    String? documentURL,
    bool? isActive,
    List<String>? vehicleIds,
    DateTime? lastOnlineAt,
  }) {
    return DriverModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      user: user ?? this.user,
      services: services ?? this.services,
      licenseNumber: licenseNumber ?? this.licenseNumber,
      licenseExpiry: licenseExpiry ?? this.licenseExpiry,
      status: status ?? this.status,
      location: location ?? this.location,
      totalTrips: totalTrips ?? this.totalTrips,
      rating: rating ?? this.rating,
      totalEarnings: totalEarnings ?? this.totalEarnings,
      verifiedAt: verifiedAt ?? this.verifiedAt,
      isVerified: isVerified ?? this.isVerified,
      documentURL: documentURL ?? this.documentURL,
      isActive: isActive ?? this.isActive,
      vehicleIds: vehicleIds ?? this.vehicleIds,
      lastOnlineAt: lastOnlineAt ?? this.lastOnlineAt,
    );
  }

  bool get isAvailable => status == 'available';
  bool get isBusy => status == 'busy';
  bool get isOffline => status == 'offline';
  bool get isOnBreak => status == 'on_break';

  String get displayName => user?.name ?? 'سائق غير معروف';
  String get displayPhone => user?.phone ?? '-';
  String get displayEmail => user?.email ?? '-';
}

class DriverStatistics {
  final int totalDrivers;
  final int availableDrivers;
  final double averageRating;
  final double totalEarnings;

  DriverStatistics({
    this.totalDrivers = 0,
    this.availableDrivers = 0,
    this.averageRating = 0,
    this.totalEarnings = 0,
  });

  factory DriverStatistics.fromJson(Map<String, dynamic> json) {
    return DriverStatistics(
      totalDrivers: json['totalDrivers'] ?? 0,
      availableDrivers: json['availableDrivers'] ?? 0,
      averageRating: (json['averageRating'] ?? 0).toDouble(),
      totalEarnings: (json['totalEarnings'] ?? 0).toDouble(),
    );
  }
}