import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/inventory_controller.dart';
import '../../utils/app_colors.dart';
import '../../utils/helpers.dart';
import '../widgets/custom_card.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/empty_state.dart';
import '../widgets/status_badge.dart';

class InventoryView extends GetView<InventoryController> {
  const InventoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        title: const Text('إدارة المخزون'),
        actions: [
          IconButton(onPressed: controller.loadAllData, icon: const Icon(Icons.refresh)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddItemForm(context),
        backgroundColor: AppColors.primaryGreen,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        children: [
          _buildSummaryHeader(),
          _buildFilterSection(),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const LoadingState(message: 'جاري التحميل...');
              }
              if (controller.filteredItems.isEmpty) {
                return EmptyState(
                  icon: Icons.inventory_2_rounded,
                  title: 'لا توجد عناصر',
                  subtitle: 'قم بإضافة عنصر جديد للمخزون',
                  buttonText: 'إضافة عنصر',
                  onButtonPressed: () => _showAddItemForm(context),
                );
              }
              return RefreshIndicator(
                onRefresh: controller.loadAllData,
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: controller.filteredItems.length,
                  itemBuilder: (context, index) {
                    final item = controller.filteredItems[index];
                    return _buildInventoryCard(item, context);
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryHeader() {
    return Obx(() {
      final summary = controller.summary.value;
      return Container(
        padding: const EdgeInsets.all(16),
        color: AppColors.white,
        child: Row(
          children: [
            Expanded(child: _buildSummaryItem('إجمالي العناصر', '${summary?.totalItems ?? 0}', AppColors.primaryBlue)),
            Container(width: 1, height: 40, color: AppColors.divider),
            Expanded(child: _buildSummaryItem('مخزون منخفض', '${summary?.lowStockItems ?? 0}', AppColors.error)),
            Container(width: 1, height: 40, color: AppColors.divider),
            Expanded(child: _buildSummaryItem('القيمة الإجمالية', Helpers.formatCurrency(summary?.totalValue ?? 0), AppColors.primaryGreen)),
          ],
        ),
      );
    });
  }

  Widget _buildSummaryItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textMedium)),
      ],
    );
  }

  Widget _buildFilterSection() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      color: AppColors.background,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Obx(() => Row(
          children: [
            _buildFilterChip('الكل', '', controller.selectedType.value.isEmpty),
            ...controller.itemTypes.map((type) => _buildFilterChip(
              type['label']!,
              type['value']!,
              controller.selectedType.value == type['value'],
            )),
            const SizedBox(width: 8),
            FilterChip(
              label: const Text('مخزون منخفض فقط'),
              selected: controller.showLowStockOnly.value,
              onSelected: (_) => controller.toggleLowStockFilter(),
              selectedColor: AppColors.error.withOpacity(0.2),
              checkmarkColor: AppColors.error,
              avatar: controller.showLowStockOnly.value
                  ? const Icon(Icons.warning_amber, size: 16, color: AppColors.error)
                  : null,
            ),
          ],
        )),
      ),
    );
  }

  Widget _buildFilterChip(String label, String value, bool isSelected) {
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) {
          if (value.isEmpty) {
            controller.clearFilter();
          } else {
            controller.setTypeFilter(value);
          }
        },
        selectedColor: AppColors.primaryBlue.withOpacity(0.2),
        checkmarkColor: AppColors.primaryBlue,
      ),
    );
  }

  Widget _buildInventoryCard(item, BuildContext context) {
    return CustomCard(
      margin: const EdgeInsets.only(bottom: 12),
      border: item.isLowStock ? Border.all(color: AppColors.error.withOpacity(0.5)) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: item.isLowStock ? AppColors.error.withOpacity(0.1) : AppColors.primaryGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.inventory_2_rounded,
                  color: item.isLowStock ? AppColors.error : AppColors.primaryGreen,
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                        if (item.isLowStock) const LowStockBadge(),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ItemTypeBadge(type: item.itemType),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildInfoColumn('الكمية', '${item.quantity} ${item.unit}', item.isLowStock ? AppColors.error : AppColors.textDark),
              _buildInfoColumn('السعر/الوحدة', Helpers.formatCurrency(item.unitPrice), AppColors.primaryGreen),
              _buildInfoColumn('الحد الأدنى', '${item.minStockLevel}', AppColors.warning),
              _buildInfoColumn('القيمة', Helpers.formatCurrency(item.totalValue), AppColors.primaryBlue),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _showQuantityDialog(context, item, true),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('زيادة'),
                  style: OutlinedButton.styleFrom(foregroundColor: AppColors.success),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _showQuantityDialog(context, item, false),
                  icon: const Icon(Icons.remove, size: 18),
                  label: const Text('تقليل'),
                  style: OutlinedButton.styleFrom(foregroundColor: AppColors.warning),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () => controller.deleteItem(item.id!),
                icon: const Icon(Icons.delete_outline, color: AppColors.error),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoColumn(String label, String value, Color valueColor) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontWeight: FontWeight.w600, color: valueColor, fontSize: 13)),
      ],
    );
  }

  void _showQuantityDialog(BuildContext context, item, bool isIncrease) {
    controller.addQuantityController.clear();
    Get.dialog(
      AlertDialog(
        title: Text(isIncrease ? 'زيادة الكمية' : 'تقليل الكمية'),
        content: CustomTextField(
          controller: controller.addQuantityController,
          label: 'الكمية',
          hint: 'أدخل الكمية',
          keyboardType: TextInputType.number,
          prefixIcon: isIncrease ? Icons.add : Icons.remove,
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () {
              if (isIncrease) {
                controller.increaseQuantity(item.id!);
              } else {
                controller.decreaseQuantity(item.id!);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: isIncrease ? AppColors.success : AppColors.warning,
            ),
            child: const Text('تأكيد'),
          ),
        ],
      ),
    );
  }

  void _showAddItemForm(BuildContext context) {
    controller.clearForm();
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SingleChildScrollView(
          child: Form(
            key: controller.formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('إضافة عنصر جديد', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    IconButton(onPressed: () => Get.back(), icon: const Icon(Icons.close)),
                  ],
                ),
                const SizedBox(height: 24),
                CustomTextField(
                  controller: controller.nameController,
                  label: 'اسم العنصر',
                  hint: 'أدخل اسم العنصر',
                  prefixIcon: Icons.label_outline,
                  validator: (v) => Helpers.validateRequired(v, 'اسم العنصر'),
                ),
                const SizedBox(height: 16),
                const Text('نوع العنصر', style: TextStyle(color: AppColors.textDark, fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Obx(() => DropdownButtonFormField<String>(
                  value: controller.selectedItemType.value,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AppColors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  items: controller.itemTypes.map((type) => DropdownMenuItem(value: type['value'], child: Text(type['label']!))).toList(),
                  onChanged: (value) { if (value != null) controller.selectedItemType.value = value; },
                )),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        controller: controller.quantityController,
                        label: 'الكمية',
                        hint: 'الكمية',
                        keyboardType: TextInputType.number,
                        validator: (v) => Helpers.validateRequired(v, 'الكمية'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        controller: controller.unitController,
                        label: 'الوحدة',
                        hint: 'مثال: لتر',
                        validator: (v) => Helpers.validateRequired(v, 'الوحدة'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        controller: controller.unitPriceController,
                        label: 'السعر/الوحدة',
                        hint: 'السعر',
                        keyboardType: TextInputType.number,
                        validator: (v) => Helpers.validateRequired(v, 'السعر'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        controller: controller.minStockController,
                        label: 'الحد الأدنى',
                        hint: 'الحد الأدنى',
                        keyboardType: TextInputType.number,
                        validator: (v) => Helpers.validateRequired(v, 'الحد الأدنى'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                GradientButton(
                  text: 'إضافة العنصر',
                  gradient: AppColors.greenGradient,
                  onPressed: controller.createItem,
                  icon: Icons.add,
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }
}