import '../models/models.dart';
import '../providers/providers.dart';

class DriverRepository {
  final DriverProvider _driverProvider = DriverProvider();

  /// إنشاء سائق جديد
  Future<ApiResponse<DriverModel>> createDriver({
    required String userId,
    required String licenseNumber,
    DateTime? licenseExpiry,
    LocationModel? location,
  }) async {
    return await _driverProvider.createDriver(
      userId: userId,
      licenseNumber: licenseNumber,
      licenseExpiry: licenseExpiry,
      location: location,
    );
  }

  /// الحصول على جميع السائقين
  Future<ApiResponse<List<DriverModel>>> getAllDrivers({bool? isActive}) async {
    return await _driverProvider.getAllDrivers(isActive: isActive);
  }

  /// الحصول على سائق بالـ ID
  Future<ApiResponse<DriverModel>> getDriverById(String driverId) async {
    return await _driverProvider.getDriverById(driverId);
  }

  /// الحصول على سائق بـ User ID
  Future<ApiResponse<DriverModel>> getDriverByUserId(String userId) async {
    return await _driverProvider.getDriverByUserId(userId);
  }

  /// الحصول على السائقين المتاحين
  Future<ApiResponse<List<DriverModel>>> getAvailableDrivers() async {
    return await _driverProvider.getAvailableDrivers();
  }

  /// تحديث حالة السائق
  Future<ApiResponse<DriverModel>> updateDriverStatus({
    required String driverId,
    required String status,
  }) async {
    return await _driverProvider.updateDriverStatus(
      driverId: driverId,
      status: status,
    );
  }

  /// تحديث موقع السائق
  Future<ApiResponse<DriverModel>> updateDriverLocation({
    required String driverId,
    required double latitude,
    required double longitude,
    required String address,
  }) async {
    return await _driverProvider.updateDriverLocation(
      driverId: driverId,
      latitude: latitude,
      longitude: longitude,
      address: address,
    );
  }

  /// التحقق من السائق
  Future<ApiResponse<DriverModel>> verifyDriver(String driverId) async {
    return await _driverProvider.verifyDriver(driverId);
  }

  /// الحصول على إحصائيات السائقين
  Future<ApiResponse<DriverStatistics>> getDriverStatistics() async {
    return await _driverProvider.getDriverStatistics();
  }

  /// تعطيل السائق
  Future<ApiResponse<DriverModel>> deactivateDriver(String driverId) async {
    return await _driverProvider.deactivateDriver(driverId);
  }

  /// تفعيل السائق
  Future<ApiResponse<DriverModel>> activateDriver(String driverId) async {
    return await _driverProvider.activateDriver(driverId);
  }

  /// زيادة عدد الرحلات
  Future<ApiResponse<DriverModel>> incrementTotalTrips(String driverId) async {
    return await _driverProvider.incrementTotalTrips(driverId);
  }

  /// إضافة أرباح للسائق
  Future<ApiResponse<DriverModel>> addEarnings({
    required String driverId,
    required double amount,
  }) async {
    return await _driverProvider.addEarnings(driverId: driverId, amount: amount);
  }

  /// زيادة عدد الرحلات (اسم مختصر)
  Future<ApiResponse<DriverModel>> incrementTrips(String driverId) async {
    return await _driverProvider.incrementTotalTrips(driverId);
  }
}