import 'package:dio/dio.dart';
import '../../utils/constants.dart';
import '../models/models.dart';
import 'api_client.dart';

class OrderProvider {
  final ApiClient _client = ApiClient.instance;

  // ═══════════════════════════════════════════════════════════════
  // جلب جميع الطلبات (Admin)
  // ═══════════════════════════════════════════════════════════════
  Future<ApiResponse<List<OrderModel>>> getAllOrders({String? status}) async {
    try {
      final response = await _client.get(
        ApiEndpoints.orders,
        queryParameters: status != null ? {'status': status} : null,
      );

      final orders = (response.data as List)
          .map((json) => OrderModel.fromJson(json))
          .toList();

      return ApiResponse.success(data: orders);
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
  // جلب طلب بالـ ID
  // ═══════════════════════════════════════════════════════════════
  Future<ApiResponse<OrderModel>> getOrderById(String orderId) async {
    try {
      final response = await _client.get(ApiEndpoints.orderById(orderId));

      return ApiResponse.success(
        data: OrderModel.fromJson(response.data),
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
  // جلب الطلبات المتاحة (Driver)
  // ═══════════════════════════════════════════════════════════════
  Future<ApiResponse<List<OrderModel>>> getAvailableOrders({String? orderType}) async {
    try {
      final response = await _client.get(
        ApiEndpoints.availableOrders,
        queryParameters: orderType != null ? {'orderType': orderType} : null,
      );

      final orders = (response.data as List)
          .map((json) => OrderModel.fromJson(json))
          .toList();

      return ApiResponse.success(data: orders);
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
  // جلب طلباتي كسائق
  // ═══════════════════════════════════════════════════════════════
  Future<ApiResponse<List<OrderModel>>> getDriverOrders({String? status}) async {
    try {
      final response = await _client.get(
        ApiEndpoints.driverOrders,
        queryParameters: status != null ? {'status': status} : null,
      );

      final orders = (response.data as List)
          .map((json) => OrderModel.fromJson(json))
          .toList();

      return ApiResponse.success(data: orders);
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
  // تعيين سائق لطلب (Admin)
  // ═══════════════════════════════════════════════════════════════
  Future<ApiResponse<OrderModel>> assignDriver({
    required String orderId,
    required String driverId,
  }) async {
    try {
      final response = await _client.put(
        ApiEndpoints.assignDriver(orderId),
        data: {'driverId': driverId},
      );

      return ApiResponse.success(
        data: OrderModel.fromJson(response.data),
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
  // تحديث حالة الطلب
  // ═══════════════════════════════════════════════════════════════
  Future<ApiResponse<OrderModel>> updateOrderStatus({
    required String orderId,
    required String status,
    String? driverId,
  }) async {
    try {
      final data = <String, dynamic>{'status': status};
      if (driverId != null) data['driverId'] = driverId;

      final response = await _client.put(
        ApiEndpoints.updateOrderStatus(orderId),
        data: data,
      );

      return ApiResponse.success(
        data: OrderModel.fromJson(response.data),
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
  // بدء تنفيذ الطلب (Driver)
  // ═══════════════════════════════════════════════════════════════
  Future<ApiResponse<OrderModel>> startExecution(String orderId) async {
    try {
      final response = await _client.put(ApiEndpoints.startExecution(orderId));

      return ApiResponse.success(
        data: OrderModel.fromJson(response.data),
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
  // تحديث موقع السائق للطلب
  // ═══════════════════════════════════════════════════════════════
  Future<ApiResponse<OrderModel>> updateDriverLocation({
    required String orderId,
    required double latitude,
    required double longitude,
    required String address,
  }) async {
    try {
      final response = await _client.put(
        ApiEndpoints.driverLocationTracking(orderId),
        data: {
          'latitude': latitude,
          'longitude': longitude,
          'address': address,
        },
      );

      return ApiResponse.success(
        data: OrderModel.fromJson(response.data),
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
  // بدء تتبع الموقع
  // ═══════════════════════════════════════════════════════════════
  Future<ApiResponse<OrderModel>> startTracking(String orderId) async {
    try {
      final response = await _client.put(ApiEndpoints.startTracking(orderId));

      return ApiResponse.success(
        data: OrderModel.fromJson(response.data),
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
  // إيقاف تتبع الموقع
  // ═══════════════════════════════════════════════════════════════
  Future<ApiResponse<OrderModel>> stopTracking(String orderId) async {
    try {
      final response = await _client.put(ApiEndpoints.stopTracking(orderId));

      return ApiResponse.success(
        data: OrderModel.fromJson(response.data),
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
  // إحصائيات الطلبات (Admin)
  // ═══════════════════════════════════════════════════════════════
  Future<ApiResponse<List<OrderStatistics>>> getOrderStatistics() async {
    try {
      final response = await _client.get(ApiEndpoints.orderStats);

      final stats = (response.data as List)
          .map((json) => OrderStatistics.fromJson(json))
          .toList();

      return ApiResponse.success(data: stats);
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
  // إلغاء الطلب
  // ═══════════════════════════════════════════════════════════════
  Future<ApiResponse<OrderModel>> cancelOrder(String orderId) async {
    try {
      final response = await _client.put(ApiEndpoints.cancelOrder(orderId));

      return ApiResponse.success(
        data: OrderModel.fromJson(response.data),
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
  // حذف الطلب (Admin)
  // ═══════════════════════════════════════════════════════════════
  Future<ApiResponse<void>> deleteOrder(String orderId) async {
    try {
      final response = await _client.delete(ApiEndpoints.orderById(orderId));

      return ApiResponse.success(
        message: response.data['message'],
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
  // تقييم الطلب
  // ═══════════════════════════════════════════════════════════════
  Future<ApiResponse<OrderModel>> rateOrder({
    required String orderId,
    required double rating,
    String? comment,
  }) async {
    try {
      final data = <String, dynamic>{'rating': rating};
      if (comment != null) data['comment'] = comment;

      final response = await _client.put(
        ApiEndpoints.rateOrder(orderId),
        data: data,
      );

      return ApiResponse.success(
        data: OrderModel.fromJson(response.data),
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
  // إنشاء طلب جديد
  // ═══════════════════════════════════════════════════════════════
  Future<ApiResponse<OrderModel>> createOrder({
    required String serviceId,
    required String vehicleId,
    required double latitude,
    required double longitude,
    required String address,
    String? orderType,
    DateTime? scheduledAt,
    String? notes,
  }) async {
    try {
      final data = <String, dynamic>{
        'serviceId': serviceId,
        'vehicleId': vehicleId,
        'location': {
          'latitude': latitude,
          'longitude': longitude,
          'address': address,
        },
      };
      if (orderType != null) data['orderType'] = orderType;
      if (scheduledAt != null) data['scheduledAt'] = scheduledAt.toIso8601String();
      if (notes != null) data['notes'] = notes;

      final response = await _client.post(
        ApiEndpoints.createOrder,
        data: data,
      );

      return ApiResponse.success(
        data: OrderModel.fromJson(response.data),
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