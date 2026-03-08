import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../data/repositories/repositories.dart';
import '../data/repositories/rating_repository.dart';
import '../data/models/models.dart';
import '../utils/helpers.dart';

class ServicesController extends GetxController {
  final ServiceRepository _serviceRepository = ServiceRepository();
  final RatingRepository _ratingRepository = RatingRepository();

  // Observable Variables
  final RxBool isLoading = false.obs;
  final RxList<ServiceModel> services = <ServiceModel>[].obs;
  final RxList<ServiceModel> filteredServices = <ServiceModel>[].obs;
  final Rx<ServiceModel?> selectedService = Rx<ServiceModel?>(null);

  // Filter
  final RxString selectedType = ''.obs;
  final RxBool showActiveOnly = true.obs;

  // Form Controllers
  final nameController = TextEditingController();
  final descriptionController = TextEditingController();
  final basePriceController = TextEditingController();
  final estimatedDurationController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  final RxString selectedServiceType = 'fuel'.obs;
  final RxString selectedCategory = 'fuel_super'.obs;

  // Rating Variables
  final RxBool isLoadingRatings = false.obs;
  final RxList<RatingModel> serviceRatings = <RatingModel>[].obs;
  final RxDouble serviceAvgRating = 0.0.obs;
  final RxMap<int, int> ratingDistribution = <int, int>{}.obs;

  // Service Types
  final List<Map<String, String>> serviceTypes = [
    {'value': 'fuel', 'label': 'وقود'},
    {'value': 'car_wash', 'label': 'غسيل سيارات'},
    {'value': 'oil_change', 'label': 'تغيير زيت'},
    {'value': 'battery', 'label': 'بطارية'},
    {'value': 'tires', 'label': 'إطارات'},
  ];

  // Categories Map
  final Map<String, List<Map<String, String>>> categoriesByType = {
    'fuel': [
      {'value': 'fuel_super', 'label': 'بنزين ممتاز'},
      {'value': 'fuel_special', 'label': 'بنزين خاص'},
      {'value': 'fuel_diesel', 'label': 'ديزل'},
    ],
    'car_wash': [
      {'value': 'wash_exterior', 'label': 'غسيل خارجي'},
      {'value': 'wash_interior', 'label': 'غسيل داخلي'},
      {'value': 'wash_full', 'label': 'غسيل كامل'},
      {'value': 'wash_polish', 'label': 'تلميع'},
      {'value': 'wash_windows', 'label': 'غسيل نوافذ'},
    ],
    'oil_change': [
      {'value': 'oil_change', 'label': 'تغيير زيت'},
      {'value': 'oil_filter', 'label': 'فلتر زيت'},
      {'value': 'fluids_check', 'label': 'فحص السوائل'},
    ],
    'battery': [
      {'value': 'battery_check', 'label': 'فحص بطارية'},
      {'value': 'battery_replace', 'label': 'تبديل بطارية'},
      {'value': 'battery_jumpstart', 'label': 'تشغيل بطارية'},
    ],
    'tires': [
      {'value': 'tire_check', 'label': 'فحص إطارات'},
      {'value': 'tire_repair', 'label': 'إصلاح إطارات'},
      {'value': 'tire_replace', 'label': 'تبديل إطارات'},
    ],
  };

  List<Map<String, String>> get availableCategories {
    return categoriesByType[selectedServiceType.value] ?? [];
  }

  @override
  void onInit() {
    super.onInit();
    loadServices();
    ever(selectedServiceType, (_) {
      final cats = availableCategories;
      if (cats.isNotEmpty) {
        selectedCategory.value = cats.first['value']!;
      }
    });
  }

  @override
  void onClose() {
    nameController.dispose();
    descriptionController.dispose();
    basePriceController.dispose();
    estimatedDurationController.dispose();
    super.onClose();
  }

  // ═══════════════════════════════════════════════════════════════
  // Load Services
  // ═══════════════════════════════════════════════════════════════
  Future<void> loadServices() async {
    isLoading.value = true;

    final response = await _serviceRepository.getAllServices(
      isActive: showActiveOnly.value ? true : null,
    );

    if (response.success && response.data != null) {
      services.value = response.data!;
      applyFilter();
    } else {
      Helpers.showErrorSnackbar(response.message ?? 'فشل في تحميل الخدمات');
    }

    isLoading.value = false;
  }

  // ═══════════════════════════════════════════════════════════════
  // Apply Filter
  // ═══════════════════════════════════════════════════════════════
  void applyFilter() {
    if (selectedType.value.isEmpty) {
      filteredServices.value = services;
    } else {
      filteredServices.value = services
          .where((s) => s.serviceType == selectedType.value)
          .toList();
    }
  }

  void setTypeFilter(String type) {
    selectedType.value = type;
    applyFilter();
  }

  void clearFilter() {
    selectedType.value = '';
    applyFilter();
  }

  // ═══════════════════════════════════════════════════════════════
  // Create Service
  // ═══════════════════════════════════════════════════════════════
  Future<void> createService() async {
    if (!formKey.currentState!.validate()) return;

    Helpers.showLoadingDialog(message: 'جاري إنشاء الخدمة...');

    final response = await _serviceRepository.createService(
      name: nameController.text.trim(),
      description: descriptionController.text.trim().isNotEmpty
          ? descriptionController.text.trim()
          : null,
      basePrice: double.parse(basePriceController.text),
      serviceType: selectedServiceType.value,
      category: selectedCategory.value,
      estimatedDuration: estimatedDurationController.text.isNotEmpty
          ? int.parse(estimatedDurationController.text)
          : null,
    );

    Helpers.hideLoadingDialog();

    if (response.success && response.data != null) {
      services.add(response.data!);
      applyFilter();
      clearForm();
      Get.back();
      Helpers.showSuccessSnackbar('تم إنشاء الخدمة بنجاح');
    } else {
      Helpers.showErrorSnackbar(response.message ?? 'فشل في إنشاء الخدمة');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // Update Service
  // ═══════════════════════════════════════════════════════════════
  Future<void> updateService(String serviceId) async {
    if (!formKey.currentState!.validate()) return;

    Helpers.showLoadingDialog(message: 'جاري التحديث...');

    final response = await _serviceRepository.updateService(
      serviceId: serviceId,
      name: nameController.text.trim(),
      description: descriptionController.text.trim().isNotEmpty
          ? descriptionController.text.trim()
          : null,
      basePrice: double.parse(basePriceController.text),
      estimatedDuration: estimatedDurationController.text.isNotEmpty
          ? int.parse(estimatedDurationController.text)
          : null,
    );

    Helpers.hideLoadingDialog();

    if (response.success && response.data != null) {
      final index = services.indexWhere((s) => s.id == serviceId);
      if (index != -1) {
        services[index] = response.data!;
        applyFilter();
      }
      clearForm();
      Get.back();
      Helpers.showSuccessSnackbar('تم تحديث الخدمة بنجاح');
    } else {
      Helpers.showErrorSnackbar(response.message ?? 'فشل في تحديث الخدمة');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // Toggle Service Status
  // ═══════════════════════════════════════════════════════════════
  Future<void> toggleServiceStatus(ServiceModel service) async {
    final response = service.isActive
        ? await _serviceRepository.deactivateService(service.id!)
        : await _serviceRepository.activateService(service.id!);

    if (response.success && response.data != null) {
      final index = services.indexWhere((s) => s.id == service.id);
      if (index != -1) {
        services[index] = response.data!;
        applyFilter();
      }
      Helpers.showSuccessSnackbar(
        service.isActive ? 'تم تعطيل الخدمة' : 'تم تفعيل الخدمة',
      );
    } else {
      Helpers.showErrorSnackbar(response.message ?? 'فشل في تحديث الحالة');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // Delete Service
  // ═══════════════════════════════════════════════════════════════
  Future<void> deleteService(String serviceId) async {
    final confirm = await Helpers.showConfirmDialog(
      title: 'حذف الخدمة',
      message: 'هل أنت متأكد من حذف هذه الخدمة؟',
      confirmText: 'حذف',
      confirmColor: Colors.red,
    );

    if (confirm != true) return;

    Helpers.showLoadingDialog(message: 'جاري الحذف...');

    final response = await _serviceRepository.deleteService(serviceId);

    Helpers.hideLoadingDialog();

    if (response.success) {
      services.removeWhere((s) => s.id == serviceId);
      applyFilter();
      Helpers.showSuccessSnackbar('تم حذف الخدمة بنجاح');
    } else {
      Helpers.showErrorSnackbar(response.message ?? 'فشل في حذف الخدمة');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // Load Ratings for a Service
  // ═══════════════════════════════════════════════════════════════
  Future<void> loadServiceRatings(String serviceId) async {
    isLoadingRatings.value = true;
    serviceRatings.clear();
    ratingDistribution.clear();
    serviceAvgRating.value = 0.0;

    if (kDebugMode) {
      print('⭐ [ServicesController] Loading ratings for service: $serviceId');
    }

    try {
      // جلب التقييمات
      final ratingsResponse = await _ratingRepository.getRatingsByService(serviceId);
      if (kDebugMode) {
        print('⭐ [ServicesController] Ratings response: success=${ratingsResponse.success}, data=${ratingsResponse.data?.length ?? 'null'}, message=${ratingsResponse.message}');
      }
      if (ratingsResponse.success && ratingsResponse.data != null) {
        serviceRatings.value = ratingsResponse.data!;
      }

      // جلب المتوسط
      final avgResponse = await _ratingRepository.getAverageRatingForService(serviceId);
      if (kDebugMode) {
        print('⭐ [ServicesController] Average response: success=${avgResponse.success}, data=${avgResponse.data}');
      }
      if (avgResponse.success && avgResponse.data != null) {
        serviceAvgRating.value = avgResponse.data!;
      }

      // جلب التوزيع
      final distResponse = await _ratingRepository.getRatingDistribution(serviceId);
      if (kDebugMode) {
        print('⭐ [ServicesController] Distribution response: success=${distResponse.success}, data=${distResponse.data}');
      }
      if (distResponse.success && distResponse.data != null) {
        ratingDistribution.value = distResponse.data!;
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ [ServicesController] Error loading ratings: $e');
      }
    }

    isLoadingRatings.value = false;
  }

  // ═══════════════════════════════════════════════════════════════
  // Delete Rating (Admin)
  // ═══════════════════════════════════════════════════════════════
  Future<void> deleteRating(String ratingId, String serviceId) async {
    final confirm = await Helpers.showConfirmDialog(
      title: 'حذف التقييم',
      message: 'هل أنت متأكد من حذف هذا التقييم؟',
      confirmText: 'حذف',
      confirmColor: Colors.red,
    );

    if (confirm != true) return;

    Helpers.showLoadingDialog(message: 'جاري الحذف...');

    final response = await _ratingRepository.deleteRating(ratingId);

    Helpers.hideLoadingDialog();

    if (response.success) {
      serviceRatings.removeWhere((r) => r.id == ratingId);
      // إعادة حساب المتوسط والتوزيع محلياً
      if (serviceRatings.isNotEmpty) {
        final sum = serviceRatings.fold<double>(0, (prev, r) => prev + r.rating);
        serviceAvgRating.value = sum / serviceRatings.length;
      } else {
        serviceAvgRating.value = 0.0;
      }
      ratingDistribution.clear();
      for (var r in serviceRatings) {
        final star = r.rating.round();
        ratingDistribution[star] = (ratingDistribution[star] ?? 0) + 1;
      }
      Helpers.showSuccessSnackbar('تم حذف التقييم بنجاح');
    } else {
      Helpers.showErrorSnackbar(response.message ?? 'فشل في حذف التقييم');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // Helper Methods
  // ═══════════════════════════════════════════════════════════════
  void setServiceForEdit(ServiceModel service) {
    selectedService.value = service;
    nameController.text = service.name;
    descriptionController.text = service.description ?? '';
    basePriceController.text = service.basePrice.toString();
    estimatedDurationController.text = service.estimatedDuration.toString();
    selectedServiceType.value = service.serviceType;
    selectedCategory.value = service.category;
  }

  void clearForm() {
    selectedService.value = null;
    nameController.clear();
    descriptionController.clear();
    basePriceController.clear();
    estimatedDurationController.clear();
    selectedServiceType.value = 'fuel';
    selectedCategory.value = 'fuel_super';
  }
}