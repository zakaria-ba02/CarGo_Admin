import 'package:dio/dio.dart';
import '../../utils/constants.dart';
import '../models/models.dart';
import 'api_client.dart';

class ServiceProvider {
  final ApiClient _client = ApiClient.instance;

  // ═══════════════════════════════════════════════════════════════
  // جلب جميع الخدمات
  Future<ApiResponse<List<ServiceModel>>> getAllServices({bool? isActive}) async {
    try {
      final response = await _client.get(
        ApiEndpoints.services,
        queryParameters: isActive != null ? {'isActive': isActive} : null,
      );

      final services = (response.data as List)
          .map((json) => ServiceModel.fromJson(json))
          .toList();

      return ApiResponse.success(data: services);
    } on DioException catch (e) {
      return ApiResponse.error(message: _getErrorMessage(e), statusCode: e.response?.statusCode);
    } catch (e) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // جلب خدمة بالـ ID
  Future<ApiResponse<ServiceModel>> getServiceById(String serviceId) async {
    try {
      final response = await _client.get(ApiEndpoints.serviceById(serviceId));
      return ApiResponse.success(data: ServiceModel.fromJson(response.data));
    } on DioException catch (e) {
      return ApiResponse.error(message: _getErrorMessage(e), statusCode: e.response?.statusCode);
    } catch (e) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // جلب الخدمات حسب النوع
  Future<ApiResponse<List<ServiceModel>>> getServicesByType(String type) async {
    try {
      final response = await _client.get(ApiEndpoints.servicesByType(type));
      final services = (response.data as List)
          .map((json) => ServiceModel.fromJson(json))
          .toList();
      return ApiResponse.success(data: services);
    } on DioException catch (e) {
      return ApiResponse.error(message: _getErrorMessage(e), statusCode: e.response?.statusCode);
    } catch (e) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // جلب الخدمات الشائعة
  Future<ApiResponse<List<ServiceModel>>> getPopularServices({int limit = 5}) async {
    try {
      final response = await _client.get(ApiEndpoints.popularServices, queryParameters: {'limit': limit});
      final services = (response.data as List)
          .map((json) => ServiceModel.fromJson(json))
          .toList();
      return ApiResponse.success(data: services);
    } on DioException catch (e) {
      return ApiResponse.error(message: _getErrorMessage(e), statusCode: e.response?.statusCode);
    } catch (e) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // إنشاء خدمة جديدة (Admin)
  Future<ApiResponse<ServiceModel>> createService({
    required String name,
    String? description,
    required double basePrice,
    required String serviceType,
    required String category,
    int? estimatedDuration,
    String? icon,
    String? imageUrl,
  }) async {
    try {
      final data = <String, dynamic>{
        'name': name,
        'basePrice': basePrice,
        'serviceType': serviceType,
        'category': category,
      };
      if (description != null) data['description'] = description;
      if (estimatedDuration != null) data['estimatedDuration'] = estimatedDuration;
      if (icon != null) data['icon'] = icon;
      if (imageUrl != null) data['imageUrl'] = imageUrl;

      final response = await _client.post(ApiEndpoints.services, data: data);
      return ApiResponse.success(data: ServiceModel.fromJson(response.data));
    } on DioException catch (e) {
      return ApiResponse.error(message: _getErrorMessage(e), statusCode: e.response?.statusCode);
    } catch (e) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // تحديث خدمة (Admin)
  Future<ApiResponse<ServiceModel>> updateService({
    required String serviceId,
    String? name,
    String? description,
    double? basePrice,
    bool? isActive,
    int? estimatedDuration,
    String? icon,
    String? imageUrl,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (name != null) data['name'] = name;
      if (description != null) data['description'] = description;
      if (basePrice != null) data['basePrice'] = basePrice;
      if (isActive != null) data['isActive'] = isActive;
      if (estimatedDuration != null) data['estimatedDuration'] = estimatedDuration;
      if (icon != null) data['icon'] = icon;
      if (imageUrl != null) data['imageUrl'] = imageUrl;

      final response = await _client.put(ApiEndpoints.serviceById(serviceId), data: data);
      return ApiResponse.success(data: ServiceModel.fromJson(response.data));
    } on DioException catch (e) {
      return ApiResponse.error(message: _getErrorMessage(e), statusCode: e.response?.statusCode);
    } catch (e) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // تعطيل خدمة
  Future<ApiResponse<ServiceModel>> deactivateService(String serviceId) async {
    try {
      final response = await _client.put(ApiEndpoints.deactivateService(serviceId));
      return ApiResponse.success(data: ServiceModel.fromJson(response.data));
    } on DioException catch (e) {
      return ApiResponse.error(message: _getErrorMessage(e), statusCode: e.response?.statusCode);
    } catch (e) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // تفعيل خدمة
  Future<ApiResponse<ServiceModel>> activateService(String serviceId) async {
    try {
      final response = await _client.put(ApiEndpoints.activateService(serviceId));
      return ApiResponse.success(data: ServiceModel.fromJson(response.data));
    } on DioException catch (e) {
      return ApiResponse.error(message: _getErrorMessage(e), statusCode: e.response?.statusCode);
    } catch (e) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // حذف خدمة
  Future<ApiResponse<void>> deleteService(String serviceId) async {
    try {
      final response = await _client.delete(ApiEndpoints.serviceById(serviceId));
      return ApiResponse.success(message: response.data['message']);
    } on DioException catch (e) {
      return ApiResponse.error(message: _getErrorMessage(e), statusCode: e.response?.statusCode);
    } catch (e) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // إحصائيات الخدمات
  Future<ApiResponse<ServiceStatistics>> getServiceStatistics() async {
    try {
      final response = await _client.get(ApiEndpoints.serviceStats);
      return ApiResponse.success(data: ServiceStatistics.fromJson(response.data));
    } on DioException catch (e) {
      return ApiResponse.error(message: _getErrorMessage(e), statusCode: e.response?.statusCode);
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
