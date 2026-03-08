import '../models/models.dart';
import '../providers/providers.dart';

class InventoryRepository {
  final InventoryProvider _inventoryProvider = InventoryProvider();

  Future<ApiResponse<List<InventoryModel>>> getAllItems({bool? isActive}) async {
    return await _inventoryProvider.getAllInventory(isActive: isActive);
  }

  Future<ApiResponse<InventoryModel>> getItemById(String itemId) async {
    return await _inventoryProvider.getInventoryById(itemId);
  }

  Future<ApiResponse<List<InventoryModel>>> getItemsByType(String type) async {
    return await _inventoryProvider.getInventoryByType(type);
  }

  Future<ApiResponse<List<InventoryModel>>> getLowStockItems() async {
    return await _inventoryProvider.getLowStockItems();
  }

  Future<ApiResponse<InventoryModel>> createItem({
    required String name,
    required String itemType,
    required int quantity,
    required String unit,
    required double unitPrice,
    String? description,
    required int minStockLevel,
    int? maxStockLevel,
    String? supplierId,
  }) async {
    return await _inventoryProvider.createInventoryItem(
      name: name,
      itemType: itemType,
      quantity: quantity,
      unit: unit,
      unitPrice: unitPrice,
      description: description,
      minStockLevel: minStockLevel,
      maxStockLevel: maxStockLevel,
      supplierId: supplierId,
    );
  }

  Future<ApiResponse<InventoryModel>> updateItem({
    required String itemId,
    String? name,
    int? quantity,
    double? unitPrice,
    int? minStockLevel,
    bool? isActive,
  }) async {
    return await _inventoryProvider.updateInventoryItem(
      itemId: itemId,
      name: name,
      quantity: quantity,
      unitPrice: unitPrice,
      minStockLevel: minStockLevel,
      isActive: isActive,
    );
  }

  Future<ApiResponse<InventoryModel>> increaseQuantity({
    required String itemId,
    required int quantity,
  }) async {
    return await _inventoryProvider.increaseQuantity(
      itemId: itemId,
      quantity: quantity,
    );
  }

  Future<ApiResponse<InventoryModel>> decreaseQuantity({
    required String itemId,
    required int quantity,
  }) async {
    return await _inventoryProvider.decreaseQuantity(
      itemId: itemId,
      quantity: quantity,
    );
  }

  Future<ApiResponse<InventorySummary>> getInventorySummary() async {
    return await _inventoryProvider.getInventorySummary();
  }

  Future<ApiResponse<List<InventoryByType>>> getInventoryByTypeStats() async {
    return await _inventoryProvider.getInventoryByTypeStats();
  }

  Future<ApiResponse<InventoryModel>> deactivateItem(String itemId) async {
    return await _inventoryProvider.deactivateItem(itemId);
  }

  Future<ApiResponse<InventoryModel>> activateItem(String itemId) async {
    return await _inventoryProvider.activateItem(itemId);
  }

  Future<ApiResponse<void>> deleteItem(String itemId) async {
    return await _inventoryProvider.deleteItem(itemId);
  }
}
