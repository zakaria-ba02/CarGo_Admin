import '../models/models.dart';
import '../providers/providers.dart';

class AuthRepository {
  final AuthProvider _authProvider = AuthProvider();

  /// تسجيل الدخول
  Future<ApiResponse<AuthResponse>> login({
    required String email,
    required String password,
  }) async {
    return await _authProvider.login(
      email: email,
      password: password,
    );
  }

  /// تسجيل مستخدم جديد
  Future<ApiResponse<AuthResponse>> register({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
    required String phone,
    String role = 'customer',
  }) async {
    return await _authProvider.register(
      name: name,
      email: email,
      password: password,
      confirmPassword: confirmPassword,
      phone: phone,
      role: role,
    );
  }

  /// تحديث التوكن
  Future<ApiResponse<TokenResponse>> refreshToken(String refreshToken) async {
    return await _authProvider.refreshToken(refreshToken);
  }

  /// الحصول على الملف الشخصي
  Future<ApiResponse<UserModel>> getProfile() async {
    final response = await _authProvider.getProfile();

    if (response.success && response.data != null) {
      return ApiResponse.success(
        data: UserModel.fromJson(response.data!),
        message: response.message,
        statusCode: response.statusCode,
      );
    }

    return ApiResponse.error(
      message: response.message ?? 'فشل في جلب الملف الشخصي',
      statusCode: response.statusCode,
    );
  }

  /// تسجيل الخروج
  Future<ApiResponse<void>> logout() async {
    return await _authProvider.logout();
  }
}
