import 'package:dio/dio.dart';
import '../../utils/constants.dart';
import '../models/models.dart';
import 'api_client.dart';

class InventoryProvider {
  final ApiClient _client = ApiClient.instance;

  // ───────────────── Aliases for Repository ─────────────────

  Future<ApiResponse<List<InventoryModel>>> getAllItems({
    int page = 1,
    int limit = 20,
    String? type,
    bool? isActive,
  }) {
    return getAllInventory(isActive: isActive);
  }

  Future<ApiResponse<InventoryModel>> getItemById(String id) {
    return getInventoryById(id);
  }

  Future<ApiResponse<List<InventoryModel>>> getItemsByType(String type) {
    return getInventoryByType(type);
  }

  Future<ApiResponse<InventoryModel>> createItem({
    required String name,
    String? description,
    required String itemType,
    required int quantity, // ✅
    required String unit,
    required double unitPrice,
    required int minStockLevel,
    int? maxStockLevel,
  }) {
    return createInventoryItem(
      name: name,
      itemType: itemType,
      quantity: quantity,
      unit: unit,
      unitPrice: unitPrice,
      description: description,
      minStockLevel: minStockLevel,
      maxStockLevel: maxStockLevel,
    );
  }

  Future<ApiResponse<InventoryModel>> updateItem({
    required String itemId,
    String? name,
    int? quantity, // ✅
    double? unitPrice,
    int? minStockLevel,
    bool? isActive,
  }) {
    return updateInventoryItem(
      itemId: itemId,
      name: name,
      quantity: quantity,
      unitPrice: unitPrice,
      minStockLevel: minStockLevel,
      isActive: isActive,
    );
  }

  // ───────────────── Actual Implementations ─────────────────

  Future<ApiResponse<List<InventoryModel>>> getAllInventory({bool? isActive}) async {
    try {
      final response = await _client.get(
        ApiEndpoints.inventory,
        queryParameters: isActive != null ? {'isActive': isActive} : null,
      );
      final items = (response.data as List)
          .map((json) => InventoryModel.fromJson(json))
          .toList();
      return ApiResponse.success(data: items);
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (_) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  Future<ApiResponse<InventoryModel>> getInventoryById(String itemId) async {
    try {
      final response = await _client.get(ApiEndpoints.inventoryById(itemId));
      return ApiResponse.success(
        data: InventoryModel.fromJson(response.data),
      );
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (_) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  Future<ApiResponse<List<InventoryModel>>> getInventoryByType(String type) async {
    try {
      final response =
      await _client.get(ApiEndpoints.inventoryByItemType(type));
      final items = (response.data as List)
          .map((json) => InventoryModel.fromJson(json))
          .toList();
      return ApiResponse.success(data: items);
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (_) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  Future<ApiResponse<List<InventoryModel>>> getLowStockItems() async {
    try {
      final response = await _client.get(ApiEndpoints.lowStock);
      final items = (response.data as List)
          .map((json) => InventoryModel.fromJson(json))
          .toList();
      return ApiResponse.success(data: items);
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (_) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  Future<ApiResponse<InventoryModel>> createInventoryItem({
    required String name,
    required String itemType,
    required int quantity, // ✅
    required String unit,
    required double unitPrice,
    String? description,
    required int minStockLevel,
    int? maxStockLevel,
    String? supplierId,
  }) async {
    try {
      final data = {
        'name': name,
        'itemType': itemType,
        'quantity': quantity,
        'unit': unit,
        'unitPrice': unitPrice,
        'minStockLevel': minStockLevel,
        if (description != null) 'description': description,
        if (maxStockLevel != null) 'maxStockLevel': maxStockLevel,
        if (supplierId != null) 'supplierId': supplierId,
      };

      final response =
      await _client.post(ApiEndpoints.inventory, data: data);

      return ApiResponse.success(
        data: InventoryModel.fromJson(response.data),
      );
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (_) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  Future<ApiResponse<InventoryModel>> updateInventoryItem({
    required String itemId,
    String? name,
    int? quantity, // ✅
    double? unitPrice,
    int? minStockLevel,
    bool? isActive,
  }) async {
    try {
      final data = {
        if (name != null) 'name': name,
        if (quantity != null) 'quantity': quantity,
        if (unitPrice != null) 'unitPrice': unitPrice,
        if (minStockLevel != null) 'minStockLevel': minStockLevel,
        if (isActive != null) 'isActive': isActive,
      };

      final response = await _client.put(
        ApiEndpoints.inventoryById(itemId),
        data: data,
      );

      return ApiResponse.success(
        data: InventoryModel.fromJson(response.data),
      );
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (_) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  Future<ApiResponse<InventoryModel>> increaseQuantity({
    required String itemId,
    required int quantity, // ✅
  }) async {
    try {
      final response = await _client.put(
        ApiEndpoints.increaseQuantity(itemId),
        data: {'quantity': quantity},
      );
      return ApiResponse.success(
        data: InventoryModel.fromJson(response.data),
      );
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (_) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  Future<ApiResponse<InventoryModel>> decreaseQuantity({
    required String itemId,
    required int quantity, // ✅
  }) async {
    try {
      final response = await _client.put(
        ApiEndpoints.decreaseQuantity(itemId),
        data: {'quantity': quantity},
      );
      return ApiResponse.success(
        data: InventoryModel.fromJson(response.data),
      );
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (_) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  Future<ApiResponse<InventorySummary>> getInventorySummary() async {
    try {
      final response = await _client.get(ApiEndpoints.inventorySummary);
      return ApiResponse.success(
        data: InventorySummary.fromJson(response.data),
      );
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (_) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  Future<ApiResponse<List<InventoryByType>>> getInventoryByTypeStats() async {
    try {
      final response = await _client.get(ApiEndpoints.inventoryByType);
      final stats = (response.data as List)
          .map((json) => InventoryByType.fromJson(json))
          .toList();
      return ApiResponse.success(data: stats);
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (_) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  Future<ApiResponse<InventoryModel>> deactivateItem(String itemId) async {
    try {
      final response =
      await _client.put(ApiEndpoints.deactivateInventory(itemId));
      return ApiResponse.success(
        data: InventoryModel.fromJson(response.data),
      );
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (_) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  Future<ApiResponse<InventoryModel>> activateItem(String itemId) async {
    try {
      final response =
      await _client.put(ApiEndpoints.activateInventory(itemId));
      return ApiResponse.success(
        data: InventoryModel.fromJson(response.data),
      );
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (_) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  Future<ApiResponse<void>> deleteItem(String itemId) async {
    try {
      final response =
      await _client.delete(ApiEndpoints.inventoryById(itemId));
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
