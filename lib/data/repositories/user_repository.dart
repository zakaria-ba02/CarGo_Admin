import '../models/models.dart';
import '../providers/providers.dart';

class UserRepository {
  final UserProvider _userProvider = UserProvider();

  /// الحصول على جميع المستخدمين
  Future<ApiResponse<List<UserModel>>> getAllUsers({
    String? role,
    bool? isActive,
  }) async {
    return await _userProvider.getAllUsers(
      role: role,
      isActive: isActive,
    );
  }

  /// الحصول على مستخدم بالـ ID
  Future<ApiResponse<UserModel>> getUserById(String id) async {
    return await _userProvider.getUserById(id);
  }

  /// الحصول على ملفي الشخصي
  Future<ApiResponse<UserModel>> getMyProfile() async {
    return await _userProvider.getMyProfile();
  }

  /// تحديث ملفي الشخصي
  Future<ApiResponse<UserModel>> updateMyProfile({
    String? name,
    String? phone,
    String? profileImage,
  }) async {
    return await _userProvider.updateMyProfile(
      name: name,
      phone: phone,
      profileImage: profileImage,
    );
  }

  /// تحديث موقعي
  Future<ApiResponse<UserModel>> updateMyLocation({
    required double latitude,
    required double longitude,
    required String address,
  }) async {
    return await _userProvider.updateMyLocation(
      latitude: latitude,
      longitude: longitude,
      address: address,
    );
  }

  /// طلب أن أصبح سائق
  Future<ApiResponse<UserModel>> requestToBecomeDriver() async {
    return await _userProvider.requestToBecomeDriver();
  }

  /// الحصول على طلبات السائقين المعلقة
  Future<ApiResponse<List<UserModel>>> getPendingDriverRequests() async {
    return await _userProvider.getPendingDriverRequests();
  }

  /// الموافقة على طلب سائق
  Future<ApiResponse<UserModel>> approveDriverRequest(String userId) async {
    return await _userProvider.approveDriverRequest(userId);
  }

  /// رفض طلب سائق
  Future<ApiResponse<UserModel>> rejectDriverRequest(String userId) async {
    return await _userProvider.rejectDriverRequest(userId);
  }

  /// تعطيل مستخدم
  Future<ApiResponse<UserModel>> deactivateUser(String userId) async {
    return await _userProvider.deactivateUser(userId);
  }

  /// تفعيل مستخدم
  Future<ApiResponse<UserModel>> activateUser(String userId) async {
    return await _userProvider.activateUser(userId);
  }

  /// حذف مستخدم
  Future<ApiResponse<void>> deleteUser(String userId) async {
    return await _userProvider.deleteUser(userId);
  }
}