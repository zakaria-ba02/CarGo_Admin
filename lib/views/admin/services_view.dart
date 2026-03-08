import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/services_controller.dart';
import '../../utils/app_colors.dart';
import '../../utils/helpers.dart';
import '../widgets/custom_card.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/empty_state.dart';
import '../widgets/status_badge.dart';
import '../widgets/service_ratings_sheet.dart';

class ServicesView extends GetView<ServicesController> {
  const ServicesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        title: const Text('إدارة الخدمات'),
        actions: [
          IconButton(
            onPressed: controller.loadServices,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showServiceForm(context),
        backgroundColor: AppColors.primaryBlue,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        children: [
          _buildFilterChips(),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const LoadingState(message: 'جاري التحميل...');
              }
              if (controller.filteredServices.isEmpty) {
                return EmptyState(
                  icon: Icons.miscellaneous_services_rounded,
                  title: 'لا توجد خدمات',
                  subtitle: 'قم بإضافة خدمة جديدة للبدء',
                  buttonText: 'إضافة خدمة',
                  onButtonPressed: () => _showServiceForm(context),
                );
              }
              return RefreshIndicator(
                onRefresh: controller.loadServices,
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: controller.filteredServices.length,
                  itemBuilder: (context, index) {
                    final service = controller.filteredServices[index];
                    return _buildServiceCard(service, context);
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      color: AppColors.white,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Obx(() => Row(
          children: [
            _buildFilterChip('الكل', '', controller.selectedType.value.isEmpty),
            ...controller.serviceTypes.map((type) => _buildFilterChip(
              type['label']!,
              type['value']!,
              controller.selectedType.value == type['value'],
            )),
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
        labelStyle: TextStyle(
          color: isSelected ? AppColors.primaryBlue : AppColors.textMedium,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
    );
  }

  Widget _buildServiceCard(service, BuildContext context) {
    return CustomCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ═══════════════════════════════════════════════════════
          // Header: Icon + Name + Status
          // ═══════════════════════════════════════════════════════
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Helpers.getServiceTypeIcon(service.serviceType),
                  color: AppColors.primaryBlue,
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
                        Expanded(
                          child: Text(
                            service.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: service.isActive
                                ? AppColors.success.withOpacity(0.1)
                                : AppColors.error.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            service.isActive ? 'نشط' : 'معطل',
                            style: TextStyle(
                              color: service.isActive ? AppColors.success : AppColors.error,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ServiceTypeBadge(type: service.serviceType),
                  ],
                ),
              ),
            ],
          ),

          // ═══════════════════════════════════════════════════════
          // Description
          // ═══════════════════════════════════════════════════════
          if (service.description != null && service.description!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              service.description!,
              style: const TextStyle(color: AppColors.textMedium, fontSize: 13),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],

          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),

          // ═══════════════════════════════════════════════════════
          // Stats Row: Price + Rating + Orders
          // ═══════════════════════════════════════════════════════
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  'السعر',
                  Helpers.formatCurrency(service.basePrice),
                  AppColors.primaryGreen,
                ),
              ),
              Container(
                width: 1,
                height: 30,
                color: AppColors.divider,
              ),
              Expanded(
                child: _buildStatItem(
                  'التقييم',
                  service.averageRating > 0
                      ? service.averageRating.toStringAsFixed(1)
                      : '-',
                  const Color(0xFFE6A800),
                  icon: Icons.star,
                ),
              ),
              Container(
                width: 1,
                height: 30,
                color: AppColors.divider,
              ),
              Expanded(
                child: _buildStatItem(
                  'الطلبات',
                  '${service.orderCount}',
                  AppColors.primaryBlue,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // ═══════════════════════════════════════════════════════
          // Ratings Button (Full Width)
          // ═══════════════════════════════════════════════════════
          InkWell(
            onTap: () => ServiceRatingsSheet.show(context, service),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8E1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFFFE082)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.star_rounded, size: 18, color: Color(0xFFE6A800)),
                  const SizedBox(width: 6),
                  Text(
                    'عرض التقييمات',
                    style: const TextStyle(
                      color: Color(0xFFE6A800),
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  if (service.averageRating > 0) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFE082),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        service.averageRating.toStringAsFixed(1),
                        style: const TextStyle(
                          color: Color(0xFF6D4C00),
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: 10),

          // ═══════════════════════════════════════════════════════
          // Action Buttons: Edit + Toggle + Delete
          // ═══════════════════════════════════════════════════════
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      controller.setServiceForEdit(service);
                      _showServiceForm(context, isEdit: true);
                    },
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text('تعديل', style: TextStyle(fontSize: 13)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryBlue,
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: OutlinedButton.icon(
                    onPressed: () => controller.toggleServiceStatus(service),
                    icon: Icon(
                      service.isActive ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      size: 16,
                    ),
                    label: Text(
                      service.isActive ? 'تعطيل' : 'تفعيل',
                      style: const TextStyle(fontSize: 13),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: service.isActive ? AppColors.warning : AppColors.success,
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 40,
                width: 40,
                child: OutlinedButton(
                  onPressed: () => controller.deleteService(service.id!),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: BorderSide(color: AppColors.error.withOpacity(0.3)),
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Icon(Icons.delete_outline, size: 18),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // Stat Item Widget
  // ═══════════════════════════════════════════════════════════════
  Widget _buildStatItem(String label, String value, Color color, {IconData? icon}) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textLight,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 2),
            ],
            Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showServiceForm(BuildContext context, {bool isEdit = false}) {
    if (!isEdit) controller.clearForm();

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
                    Text(
                      isEdit ? 'تعديل الخدمة' : 'إضافة خدمة جديدة',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    IconButton(onPressed: () => Get.back(), icon: const Icon(Icons.close)),
                  ],
                ),
                const SizedBox(height: 24),
                CustomTextField(
                  controller: controller.nameController,
                  label: 'اسم الخدمة',
                  hint: 'أدخل اسم الخدمة',
                  prefixIcon: Icons.label_outline,
                  validator: (v) => Helpers.validateRequired(v, 'اسم الخدمة'),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: controller.descriptionController,
                  label: 'الوصف (اختياري)',
                  hint: 'أدخل وصف الخدمة',
                  prefixIcon: Icons.description_outlined,
                  maxLines: 3,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: controller.basePriceController,
                  label: 'السعر الأساسي',
                  hint: 'أدخل السعر',
                  prefixIcon: Icons.attach_money,
                  keyboardType: TextInputType.number,
                  validator: (v) => Helpers.validateRequired(v, 'السعر'),
                ),
                const SizedBox(height: 16),
                if (!isEdit) ...[
                  const Text('نوع الخدمة', style: TextStyle(color: AppColors.textDark, fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Obx(() => DropdownButtonFormField<String>(
                    value: controller.selectedServiceType.value,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AppColors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.divider)),
                    ),
                    items: controller.serviceTypes.map((type) => DropdownMenuItem(value: type['value'], child: Text(type['label']!))).toList(),
                    onChanged: (value) { if (value != null) controller.selectedServiceType.value = value; },
                  )),
                  const SizedBox(height: 16),
                  const Text('التصنيف', style: TextStyle(color: AppColors.textDark, fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Obx(() => DropdownButtonFormField<String>(
                    value: controller.availableCategories.isNotEmpty ? controller.selectedCategory.value : null,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AppColors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.divider)),
                    ),
                    items: controller.availableCategories.map((cat) => DropdownMenuItem(value: cat['value'], child: Text(cat['label']!))).toList(),
                    onChanged: (value) { if (value != null) controller.selectedCategory.value = value; },
                  )),
                  const SizedBox(height: 16),
                ],
                const SizedBox(height: 8),
                GradientButton(
                  text: isEdit ? 'حفظ التعديلات' : 'إضافة الخدمة',
                  onPressed: () {
                    if (isEdit && controller.selectedService.value?.id != null) {
                      controller.updateService(controller.selectedService.value!.id!);
                    } else {
                      controller.createService();
                    }
                  },
                  icon: isEdit ? Icons.save : Icons.add,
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