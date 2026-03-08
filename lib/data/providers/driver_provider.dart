import 'package:dio/dio.dart';
import '../../utils/constants.dart';
import '../models/models.dart';
import 'api_client.dart';

class DriverProvider {
  final ApiClient _client = ApiClient.instance;

  // ═══════════════════════════════════════════════════════════════
  // إنشاء سائق جديد
  // ═══════════════════════════════════════════════════════════════
  Future<ApiResponse<DriverModel>> createDriver({
    required String userId,
    required String licenseNumber,
    DateTime? licenseExpiry,
    LocationModel? location,
  }) async {
    try {
      final data = <String, dynamic>{
        'licenseNumber': licenseNumber,
      };
      if (licenseExpiry != null) {
        data['licenseExpiry'] = licenseExpiry.toIso8601String();
      }
      if (location != null) {
        data['location'] = location.toJson();
      }

      final response = await _client.post(
        ApiEndpoints.drivers,
        queryParameters: {'userId': userId},
        data: data,
      );

      return ApiResponse.success(
        data: DriverModel.fromJson(response.data),
      );
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // جلب جميع السائقين
  // ═══════════════════════════════════════════════════════════════
  Future<ApiResponse<List<DriverModel>>> getAllDrivers({bool? isActive}) async {
    try {
      final response = await _client.get(
        ApiEndpoints.drivers,
        queryParameters: isActive != null ? {'isActive': isActive} : null,
      );

      final drivers = (response.data as List)
          .map((json) => DriverModel.fromJson(json))
          .toList();

      return ApiResponse.success(data: drivers);
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // جلب سائق بالـ ID
  // ═══════════════════════════════════════════════════════════════
  Future<ApiResponse<DriverModel>> getDriverById(String driverId) async {
    try {
      final response = await _client.get(ApiEndpoints.driverById(driverId));

      return ApiResponse.success(
        data: DriverModel.fromJson(response.data),
      );
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // جلب سائق بـ User ID
  // ═══════════════════════════════════════════════════════════════
  Future<ApiResponse<DriverModel>> getDriverByUserId(String userId) async {
    try {
      final response = await _client.get(ApiEndpoints.driverByUserId(userId));

      return ApiResponse.success(
        data: DriverModel.fromJson(response.data),
      );
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // جلب السائقين المتاحين
  // ═══════════════════════════════════════════════════════════════
  Future<ApiResponse<List<DriverModel>>> getAvailableDrivers() async {
    try {
      final response = await _client.get(ApiEndpoints.availableDrivers);

      final drivers = (response.data as List)
          .map((json) => DriverModel.fromJson(json))
          .toList();

      return ApiResponse.success(data: drivers);
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // تحديث حالة السائق
  // ═══════════════════════════════════════════════════════════════
  Future<ApiResponse<DriverModel>> updateDriverStatus({
    required String driverId,
    required String status,
  }) async {
    try {
      final response = await _client.put(
        ApiEndpoints.driverStatus(driverId),
        data: {'status': status},
      );

      return ApiResponse.success(
        data: DriverModel.fromJson(response.data),
      );
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // تحديث موقع السائق
  // ═══════════════════════════════════════════════════════════════
  Future<ApiResponse<DriverModel>> updateDriverLocation({
    required String driverId,
    required double latitude,
    required double longitude,
    required String address,
  }) async {
    try {
      final response = await _client.put(
        ApiEndpoints.driverLocation(driverId),
        data: {
          'latitude': latitude,
          'longitude': longitude,
          'address': address,
        },
      );

      return ApiResponse.success(
        data: DriverModel.fromJson(response.data),
      );
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // توثيق السائق
  // ═══════════════════════════════════════════════════════════════
  Future<ApiResponse<DriverModel>> verifyDriver(String driverId) async {
    try {
      final response = await _client.put(ApiEndpoints.verifyDriver(driverId));

      return ApiResponse.success(
        data: DriverModel.fromJson(response.data),
      );
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // إحصائيات السائقين
  // ═══════════════════════════════════════════════════════════════
  Future<ApiResponse<DriverStatistics>> getDriverStatistics() async {
    try {
      final response = await _client.get(ApiEndpoints.driverStats);

      return ApiResponse.success(
        data: DriverStatistics.fromJson(response.data),
      );
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // تعطيل سائق
  // ═══════════════════════════════════════════════════════════════
  Future<ApiResponse<DriverModel>> deactivateDriver(String driverId) async {
    try {
      final response = await _client.put(ApiEndpoints.deactivateDriver(driverId));

      return ApiResponse.success(
        data: DriverModel.fromJson(response.data),
      );
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // تفعيل سائق
  // ═══════════════════════════════════════════════════════════════
  Future<ApiResponse<DriverModel>> activateDriver(String driverId) async {
    try {
      final response = await _client.put(ApiEndpoints.activateDriver(driverId));

      return ApiResponse.success(
        data: DriverModel.fromJson(response.data),
      );
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // زيادة عدد الرحلات
  // ═══════════════════════════════════════════════════════════════
  Future<ApiResponse<DriverModel>> incrementTotalTrips(String driverId) async {
    try {
      final response = await _client.put(ApiEndpoints.driverTrips(driverId));

      return ApiResponse.success(
        data: DriverModel.fromJson(response.data),
      );
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // إضافة أرباح للسائق
  // ═══════════════════════════════════════════════════════════════
  Future<ApiResponse<DriverModel>> addEarnings({
    required String driverId,
    required double amount,
  }) async {
    try {
      final response = await _client.put(
        ApiEndpoints.driverEarnings(driverId),
        data: {'amount': amount},
      );

      return ApiResponse.success(
        data: DriverModel.fromJson(response.data),
      );
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  String _getErrorMessage(DioException e) {
    if (e.response?.data != null && e.response?.data['message'] != null) {
      return e.response?.data['message'];
    }
    return 'حدث خطأ في الاتصال';
  }
}