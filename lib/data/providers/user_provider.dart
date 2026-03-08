import 'package:dio/dio.dart';
import '../../utils/constants.dart';
import '../models/models.dart';
import 'api_client.dart';

class UserProvider {
  final ApiClient _client = ApiClient.instance;

  Future<ApiResponse<List<UserModel>>> getAllUsers({
    String? role,
    bool? isActive,
  }) async {
    try {
      final response = await _client.get(
        ApiEndpoints.users,
        queryParameters: {
          if (role != null) 'role': role,
          if (isActive != null) 'isActive': isActive,
        },
      );

      final users = (response.data as List)
          .map((json) => UserModel.fromJson(json))
          .toList();

      return ApiResponse.success(data: users);
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (_) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  Future<ApiResponse<UserModel>> getUserById(String userId) async {
    try {
      final response = await _client.get(ApiEndpoints.userById(userId));
      return ApiResponse.success(data: UserModel.fromJson(response.data));
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (_) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  Future<ApiResponse<UserModel>> getMyProfile() async {
    try {
      final response = await _client.get(ApiEndpoints.myProfile);
      return ApiResponse.success(data: UserModel.fromJson(response.data));
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (_) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  Future<ApiResponse<UserModel>> updateMyProfile({
    String? name,
    String? phone,
    String? profileImage,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (name != null) data['name'] = name;
      if (phone != null) data['phone'] = phone;
      if (profileImage != null) data['profileImage'] = profileImage;

      final response = await _client.put(ApiEndpoints.myProfile, data: data);
      return ApiResponse.success(data: UserModel.fromJson(response.data));
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (_) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  Future<ApiResponse<UserModel>> updateMyLocation({
    required double latitude,
    required double longitude,
    required String address,
  }) async {
    try {
      final response = await _client.put(ApiEndpoints.updateLocation, data: {
        'latitude': latitude,
        'longitude': longitude,
        'address': address,
      });
      return ApiResponse.success(data: UserModel.fromJson(response.data));
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (_) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  Future<ApiResponse<UserModel>> requestToBecomeDriver() async {
    try {
      final response = await _client.post(ApiEndpoints.requestDriver);
      return ApiResponse.success(data: UserModel.fromJson(response.data));
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (_) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  Future<ApiResponse<List<UserModel>>> getPendingDriverRequests() async {
    try {
      final response = await _client.get(ApiEndpoints.pendingDriverRequests);
      final users = (response.data as List)
          .map((json) => UserModel.fromJson(json))
          .toList();
      return ApiResponse.success(data: users);
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (_) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  Future<ApiResponse<UserModel>> approveDriverRequest(String userId) async {
    try {
      final response = await _client.put(ApiEndpoints.approveDriver(userId));
      return ApiResponse.success(data: UserModel.fromJson(response.data));
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (_) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  Future<ApiResponse<UserModel>> rejectDriverRequest(String userId) async {
    try {
      final response = await _client.put(ApiEndpoints.rejectDriver(userId));
      return ApiResponse.success(data: UserModel.fromJson(response.data));
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (_) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  Future<ApiResponse<UserModel>> deactivateUser(String userId) async {
    try {
      final response = await _client.put(ApiEndpoints.deactivateUser(userId));
      return ApiResponse.success(data: UserModel.fromJson(response.data));
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (_) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  Future<ApiResponse<UserModel>> activateUser(String userId) async {
    try {
      final response = await _client.put(ApiEndpoints.activateUser(userId));
      return ApiResponse.success(data: UserModel.fromJson(response.data));
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (_) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  Future<ApiResponse<void>> deleteUser(String userId) async {
    try {
      final response = await _client.delete(ApiEndpoints.deleteUser(userId));
      return ApiResponse.success(message: response.data['message']);
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (_) {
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
