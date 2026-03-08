class UserModel {
  final String? id;
  final String name;
  final String email;
  final String phone;
  final String role;
  final String driverRequestStatus;
  final bool isActive;
  final String? profileImage;
  final LocationModel? location;
  final double rating;
  final int totalOrders;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  UserModel({
    this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    this.driverRequestStatus = 'none',
    this.isActive = true,
    this.profileImage,
    this.location,
    this.rating = 0,
    this.totalOrders = 0,
    this.createdAt,
    this.updatedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id']?.toString() ?? json['id']?.toString(),
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      role: json['role'] ?? 'customer',
      driverRequestStatus: json['driverRequestStatus'] ?? 'none',
      isActive: json['isActive'] ?? true,
      profileImage: json['profileImage'],
      location: json['location'] != null
          ? LocationModel.fromJson(json['location'])
          : null,
      rating: (json['rating'] ?? 0).toDouble(),
      totalOrders: json['totalOrders'] ?? 0,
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
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'driverRequestStatus': driverRequestStatus,
      'isActive': isActive,
      if (profileImage != null) 'profileImage': profileImage,
      if (location != null) 'location': location!.toJson(),
      'rating': rating,
      'totalOrders': totalOrders,
    };
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? role,
    String? driverRequestStatus,
    bool? isActive,
    String? profileImage,
    LocationModel? location,
    double? rating,
    int? totalOrders,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      driverRequestStatus: driverRequestStatus ?? this.driverRequestStatus,
      isActive: isActive ?? this.isActive,
      profileImage: profileImage ?? this.profileImage,
      location: location ?? this.location,
      rating: rating ?? this.rating,
      totalOrders: totalOrders ?? this.totalOrders,
    );
  }

  bool get isPendingDriverRequest => driverRequestStatus == 'pending';
  bool get isApprovedDriver => driverRequestStatus == 'approved';
  bool get isRejectedDriver => driverRequestStatus == 'rejected';
  bool get isAdminRole => role == 'admin';
  bool get isDriverRole => role == 'driver';
  bool get isCustomerRole => role == 'customer';
}

class LocationModel {
  final double latitude;
  final double longitude;
  final String address;

  LocationModel({
    required this.latitude,
    required this.longitude,
    required this.address,
  });

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      latitude: (json['latitude'] ?? 0).toDouble(),
      longitude: (json['longitude'] ?? 0).toDouble(),
      address: json['address'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
    };
  }
}