import '../models/models.dart';
import '../providers/providers.dart';

class ServiceRepository {
  final ServiceProvider _serviceProvider = ServiceProvider();

  /// الحصول على جميع الخدمات
  Future<ApiResponse<List<ServiceModel>>> getAllServices({bool? isActive}) async {
    return await _serviceProvider.getAllServices(isActive: isActive);
  }

  /// الحصول على خدمة بالـ ID
  Future<ApiResponse<ServiceModel>> getServiceById(String serviceId) async {
    return await _serviceProvider.getServiceById(serviceId);
  }

  /// الحصول على الخدمات حسب النوع
  Future<ApiResponse<List<ServiceModel>>> getServicesByType(String type) async {
    return await _serviceProvider.getServicesByType(type);
  }

  /// الحصول على الخدمات الشائعة
  Future<ApiResponse<List<ServiceModel>>> getPopularServices({int limit = 5}) async {
    return await _serviceProvider.getPopularServices(limit: limit);
  }

  /// إنشاء خدمة جديدة
  Future<ApiResponse<ServiceModel>> createService({
    required String name,
    String? description,
    required double basePrice,
    required String serviceType,
    required String category,
    int? estimatedDuration,
    String? icon,
  }) async {
    return await _serviceProvider.createService(
      name: name,
      description: description,
      basePrice: basePrice,
      serviceType: serviceType,
      category: category,
      estimatedDuration: estimatedDuration,
      icon: icon,
    );
  }

  /// تحديث خدمة
  Future<ApiResponse<ServiceModel>> updateService({
    required String serviceId,
    String? name,
    String? description,
    double? basePrice,
    bool? isActive,
    int? estimatedDuration,
    String? icon,
  }) async {
    return await _serviceProvider.updateService(
      serviceId: serviceId,
      name: name,
      description: description,
      basePrice: basePrice,
      isActive: isActive,
      estimatedDuration: estimatedDuration,
      icon: icon,
    );
  }

  /// تعطيل خدمة
  Future<ApiResponse<ServiceModel>> deactivateService(String serviceId) async {
    return await _serviceProvider.deactivateService(serviceId);
  }

  /// تفعيل خدمة
  Future<ApiResponse<ServiceModel>> activateService(String serviceId) async {
    return await _serviceProvider.activateService(serviceId);
  }

  /// حذف خدمة
  Future<ApiResponse<void>> deleteService(String serviceId) async {
    return await _serviceProvider.deleteService(serviceId);
  }

  /// الحصول على إحصائيات الخدمات
  Future<ApiResponse<ServiceStatistics>> getServiceStatistics() async {
    return await _serviceProvider.getServiceStatistics();
  }
}