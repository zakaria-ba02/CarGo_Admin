import 'package:dio/dio.dart';
import '../../utils/constants.dart';
import '../models/api_response.dart';
import 'api_client.dart';

class AuthProvider {
  final ApiClient _client = ApiClient.instance;

  // ═══════════════════════════════════════════════════════════════
  // تسجيل الدخول
  // ═══════════════════════════════════════════════════════════════
  Future<ApiResponse<AuthResponse>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.post(
        ApiEndpoints.login,
        data: {
          'email': email,
          'password': password,
        },
      );

      return ApiResponse.success(
        data: AuthResponse.fromJson(response.data),
        message: response.data['message'],
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
        error: e.toString(),
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'حدث خطأ غير متوقع',
        error: e.toString(),
      );
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // التسجيل
  // ═══════════════════════════════════════════════════════════════
  Future<ApiResponse<AuthResponse>> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String confirmPassword,
    String role = 'customer',
  }) async {
    try {
      final response = await _client.post(
        ApiEndpoints.register,
        data: {
          'name': name,
          'email': email,
          'phone': phone,
          'password': password,
          'confirmPassword': confirmPassword,
          'role': role,
        },
      );

      return ApiResponse.success(
        data: AuthResponse.fromJson(response.data),
        message: response.data['message'],
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
        error: e.toString(),
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'حدث خطأ غير متوقع',
        error: e.toString(),
      );
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // تحديث التوكن
  // ═══════════════════════════════════════════════════════════════
  Future<ApiResponse<TokenResponse>> refreshToken(String refreshToken) async {
    try {
      final response = await _client.post(
        ApiEndpoints.refresh,
        data: {'refresh_token': refreshToken},
      );

      return ApiResponse.success(
        data: TokenResponse.fromJson(response.data),
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
        error: e.toString(),
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'حدث خطأ غير متوقع',
        error: e.toString(),
      );
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // الحصول على الملف الشخصي
  // ═══════════════════════════════════════════════════════════════
  Future<ApiResponse<Map<String, dynamic>>> getProfile() async {
    try {
      final response = await _client.get(ApiEndpoints.profile);

      return ApiResponse.success(
        data: response.data,
        message: response.data['message'],
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
        error: e.toString(),
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'حدث خطأ غير متوقع',
        error: e.toString(),
      );
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // تسجيل الخروج
  // ═══════════════════════════════════════════════════════════════
  Future<ApiResponse<void>> logout() async {
    try {
      final response = await _client.post(ApiEndpoints.logout);

      return ApiResponse.success(
        message: response.data['message'],
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
        error: e.toString(),
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'حدث خطأ غير متوقع',
        error: e.toString(),
      );
    }
  }

  String _getErrorMessage(DioException e) {
    if (e.response?.data != null && e.response?.data['message'] != null) {
      return e.response?.data['message'];
    }
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return 'انتهت مهلة الاتصال';
      case DioExceptionType.receiveTimeout:
        return 'انتهت مهلة استلام البيانات';
      case DioExceptionType.sendTimeout:
        return 'انتهت مهلة إرسال البيانات';
      case DioExceptionType.connectionError:
        return 'خطأ في الاتصال بالإنترنت';
      default:
        return 'حدث خطأ في الاتصال';
    }
  }
}