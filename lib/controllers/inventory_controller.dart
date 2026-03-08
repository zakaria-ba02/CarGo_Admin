import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../data/repositories/repositories.dart';
import '../data/models/models.dart';
import '../utils/helpers.dart';

class InventoryController extends GetxController {
  final InventoryRepository _inventoryRepository = InventoryRepository();

  // ───────────────── Observable State ─────────────────
  final RxBool isLoading = false.obs;
  final RxList<InventoryModel> items = <InventoryModel>[].obs;
  final RxList<InventoryModel> filteredItems = <InventoryModel>[].obs;
  final RxList<InventoryModel> lowStockItems = <InventoryModel>[].obs;
  final Rx<InventorySummary?> summary = Rx<InventorySummary?>(null);
  final RxList<InventoryByType> statsByType = <InventoryByType>[].obs;

  // Filters
  final RxString selectedType = ''.obs;
  final RxBool showLowStockOnly = false.obs;

  // Form Controllers
  final nameController = TextEditingController();
  final descriptionController = TextEditingController();
  final quantityController = TextEditingController();
  final unitController = TextEditingController();
  final unitPriceController = TextEditingController();
  final minStockController = TextEditingController();
  final maxStockController = TextEditingController();
  final addQuantityController = TextEditingController();

  final formKey = GlobalKey<FormState>();
  final RxString selectedItemType = 'fuel'.obs;

  final List<Map<String, String>> itemTypes = const [
    {'value': 'fuel', 'label': 'وقود'},
    {'value': 'oil', 'label': 'زيت'},
    {'value': 'battery', 'label': 'بطارية'},
    {'value': 'tires', 'label': 'إطارات'},
    {'value': 'other', 'label': 'أخرى'},
  ];

  @override
  void onInit() {
    super.onInit();
    loadAllData();
  }

  @override
  void onClose() {
    nameController.dispose();
    descriptionController.dispose();
    quantityController.dispose();
    unitController.dispose();
    unitPriceController.dispose();
    minStockController.dispose();
    maxStockController.dispose();
    addQuantityController.dispose();
    super.onClose();
  }

  Future<void> loadAllData() async {
    isLoading.value = true;
    await Future.wait([
      loadItems(),
      loadSummary(),
      loadStatsByType(),
      loadLowStockItems(),
    ]);
    isLoading.value = false;
  }

  Future<void> loadItems() async {
    final response = await _inventoryRepository.getAllItems();
    if (response.success && response.data != null) {
      items.value = response.data!;
      applyFilter();
    }
  }

  Future<void> loadSummary() async {
    final response = await _inventoryRepository.getInventorySummary();
    if (response.success && response.data != null) {
      summary.value = response.data;
    }
  }

  Future<void> loadStatsByType() async {
    final response = await _inventoryRepository.getInventoryByTypeStats();
    if (response.success && response.data != null) {
      statsByType.value = response.data!;
    }
  }

  Future<void> loadLowStockItems() async {
    final response = await _inventoryRepository.getLowStockItems();
    if (response.success && response.data != null) {
      lowStockItems.value = response.data!;
    }
  }

  void applyFilter() {
    var result = items.toList();
    if (selectedType.value.isNotEmpty) {
      result = result.where((i) => i.itemType == selectedType.value).toList();
    }
    if (showLowStockOnly.value) {
      result = result.where((i) => i.isLowStock).toList();
    }
    filteredItems.value = result;
  }

  void setTypeFilter(String type) {
    selectedType.value = type;
    applyFilter();
  }

  void toggleLowStockFilter() {
    showLowStockOnly.value = !showLowStockOnly.value;
    applyFilter();
  }

  void clearFilter() {
    selectedType.value = '';
    showLowStockOnly.value = false;
    applyFilter();
  }

  Future<void> createItem() async {
    if (!formKey.currentState!.validate()) return;

    Helpers.showLoadingDialog(message: 'جاري إضافة العنصر...');

    final response = await _inventoryRepository.createItem(
      name: nameController.text.trim(),
      description: descriptionController.text.trim().isNotEmpty
          ? descriptionController.text.trim()
          : null,
      itemType: selectedItemType.value,
      quantity: int.parse(quantityController.text),
      unit: unitController.text.trim(),
      unitPrice: double.parse(unitPriceController.text),
      minStockLevel: int.parse(minStockController.text),
      maxStockLevel: maxStockController.text.isNotEmpty
          ? int.parse(maxStockController.text)
          : null,
    );

    Helpers.hideLoadingDialog();

    if (response.success && response.data != null) {
      items.add(response.data!);
      applyFilter();
      clearForm();
      Get.back();
      await loadSummary();
      await loadStatsByType();
      Helpers.showSuccessSnackbar('تم إضافة العنصر بنجاح');
    } else {
      Helpers.showErrorSnackbar(response.message ?? 'فشل في إضافة العنصر');
    }
  }

  Future<void> increaseQuantity(String itemId) async {
    final quantity = int.tryParse(addQuantityController.text);

    if (quantity == null || quantity <= 0) {
      Helpers.showErrorSnackbar('يرجى إدخال كمية صحيحة');
      return;
    }

    Helpers.showLoadingDialog(message: 'جاري زيادة الكمية...');

    final response = await _inventoryRepository.increaseQuantity(
      itemId: itemId,
      quantity: quantity,
    );

    Helpers.hideLoadingDialog();

    if (response.success && response.data != null) {
      final index = items.indexWhere((i) => i.id == itemId);
      if (index != -1) {
        items[index] = response.data!;
        applyFilter();
      }
      addQuantityController.clear();
      Get.back();
      await loadSummary();
      await loadLowStockItems();
      Helpers.showSuccessSnackbar('تم زيادة الكمية بنجاح');
    } else {
      Helpers.showErrorSnackbar(response.message ?? 'فشل في زيادة الكمية');
    }
  }

  Future<void> decreaseQuantity(String itemId) async {
    final quantity = int.tryParse(addQuantityController.text);

    if (quantity == null || quantity <= 0) {
      Helpers.showErrorSnackbar('يرجى إدخال كمية صحيحة');
      return;
    }

    Helpers.showLoadingDialog(message: 'جاري تقليل الكمية...');

    final response = await _inventoryRepository.decreaseQuantity(
      itemId: itemId,
      quantity: quantity,
    );

    Helpers.hideLoadingDialog();

    if (response.success && response.data != null) {
      final index = items.indexWhere((i) => i.id == itemId);
      if (index != -1) {
        items[index] = response.data!;
        applyFilter();
      }
      addQuantityController.clear();
      Get.back();
      await loadSummary();
      await loadLowStockItems();
      Helpers.showSuccessSnackbar('تم تقليل الكمية بنجاح');
    } else {
      Helpers.showErrorSnackbar(response.message ?? 'فشل في تقليل الكمية');
    }
  }

  Future<void> deleteItem(String itemId) async {
    final confirm = await Helpers.showConfirmDialog(
      title: 'حذف العنصر',
      message: 'هل أنت متأكد من حذف هذا العنصر؟',
      confirmText: 'حذف',
      confirmColor: Colors.red,
    );

    if (confirm != true) return;

    Helpers.showLoadingDialog(message: 'جاري الحذف...');
    final response = await _inventoryRepository.deleteItem(itemId);
    Helpers.hideLoadingDialog();

    if (response.success) {
      items.removeWhere((i) => i.id == itemId);
      applyFilter();
      await loadSummary();
      await loadStatsByType();
      await loadLowStockItems();
      Helpers.showSuccessSnackbar('تم حذف العنصر بنجاح');
    } else {
      Helpers.showErrorSnackbar(response.message ?? 'فشل في حذف العنصر');
    }
  }

  void clearForm() {
    nameController.clear();
    descriptionController.clear();
    quantityController.clear();
    unitController.clear();
    unitPriceController.clear();
    minStockController.clear();
    maxStockController.clear();
    selectedItemType.value = 'fuel';
  }
}