import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../data/repositories/repositories.dart';
import '../data/models/models.dart';
import '../utils/Local_notification_service.dart';
import '../utils/helpers.dart';
import '../utils/constants.dart';
import '../utils/storage_service.dart';
import '../utils/app_colors.dart';

class DriverHomeController extends GetxController {
  final DriverRepository _driverRepository = DriverRepository();
  final OrderRepository _orderRepository = OrderRepository();
  final NotificationRepository _notificationRepository = NotificationRepository();

  final RxBool isLoading = false.obs;
  final Rx<DriverModel?> driverProfile = Rx<DriverModel?>(null);
  final RxList<OrderModel> availableOrders = <OrderModel>[].obs;
  final RxList<OrderModel> myOrders = <OrderModel>[].obs;
  final Rx<OrderModel?> currentOrder = Rx<OrderModel?>(null);
  final RxList<NotificationModel> notifications = <NotificationModel>[].obs;
  final RxInt unreadCount = 0.obs;

  final Rx<Position?> currentPosition = Rx<Position?>(null);
  final RxString currentAddress = ''.obs;
  final RxBool isLocationEnabled = false.obs;
  final RxBool isOnline = false.obs;
  final RxString driverStatus = AppConstants.statusOffline.obs;

  StreamSubscription<Position>? _positionStreamSubscription;
  Timer? _ordersCheckTimer;
  int _lastOrdersCount = 0;

  @override
  void onInit() {
    super.onInit();
    initializeDriver();
  }

  @override
  void onClose() {
    _positionStreamSubscription?.cancel();
    _ordersCheckTimer?.cancel();
    super.onClose();
  }

  Future<void> initializeDriver() async {
    isLoading.value = true;
    await loadDriverProfile();
    await checkLocationPermission();
    await loadAvailableOrders();
    await loadMyOrders();
    await loadNotifications();
    _startOrdersChecker();
    isLoading.value = false;
  }

  /// بدء فحص الطلبات الجديدة كل 30 ثانية
  void _startOrdersChecker() {
    _ordersCheckTimer?.cancel();
    _ordersCheckTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (isOnline.value) {
        _checkForNewOrders();
      }
    });
  }

  /// التحقق من وجود طلبات جديدة
  Future<void> _checkForNewOrders() async {
    final response = await _orderRepository.getAvailableOrders();
    if (response.success && response.data != null) {
      final newCount = response.data!.length;

      // إذا وجدت طلبات جديدة
      if (newCount > _lastOrdersCount && response.data!.isNotEmpty) {
        final newOrder = response.data!.first;

        // إظهار إشعار
        await LocalNotificationService.showNewOrderNotification(
          orderId: newOrder.id ?? '',
          serviceName: newOrder.serviceName,
          customerName: newOrder.customerName,
          price: newOrder.totalPrice,
        );
      }

      _lastOrdersCount = newCount;
      availableOrders.value = response.data!;
    }
  }

  Future<void> loadDriverProfile() async {
    final userId = StorageService.getUserId();
    if (userId == null) return;

    final response = await _driverRepository.getDriverByUserId(userId);
    if (response.success && response.data != null) {
      driverProfile.value = response.data;
      driverStatus.value = response.data!.status;
      isOnline.value = response.data!.isAvailable;
    }
  }

  Future<void> checkLocationPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      isLocationEnabled.value = false;
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        isLocationEnabled.value = false;
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      isLocationEnabled.value = false;
      Helpers.showErrorSnackbar('يرجى تفعيل صلاحية الموقع من الإعدادات');
      return;
    }

    isLocationEnabled.value = true;
    await getCurrentLocation();
  }

  Future<void> getCurrentLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      currentPosition.value = position;

      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        currentAddress.value = '${place.street}, ${place.locality}, ${place.country}';
      }
    } catch (e) {
      debugPrint('Error getting location: $e');
    }
  }

  void startLocationTracking() {
    _positionStreamSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    ).listen((Position position) async {
      currentPosition.value = position;

      try {
        final placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
        if (placemarks.isNotEmpty) {
          final place = placemarks.first;
          currentAddress.value = '${place.street}, ${place.locality}';
        }
      } catch (e) {
        debugPrint('Error getting address: $e');
      }

      if (driverProfile.value?.id != null) {
        await updateDriverLocation();
      }

      if (currentOrder.value != null && currentOrder.value!.isLocationTrackingActive) {
        await updateOrderLocation();
      }
    });
  }

  void stopLocationTracking() {
    _positionStreamSubscription?.cancel();
    _positionStreamSubscription = null;
  }

  Future<void> updateDriverLocation() async {
    if (currentPosition.value == null || driverProfile.value?.id == null) return;

    await _driverRepository.updateDriverLocation(
      driverId: driverProfile.value!.id!,
      latitude: currentPosition.value!.latitude,
      longitude: currentPosition.value!.longitude,
      address: currentAddress.value,
    );
  }

  Future<void> updateOrderLocation() async {
    if (currentPosition.value == null || currentOrder.value?.id == null) return;

    await _orderRepository.updateDriverLocation(
      orderId: currentOrder.value!.id!,
      latitude: currentPosition.value!.latitude,
      longitude: currentPosition.value!.longitude,
      address: currentAddress.value,
    );
  }

  Future<void> toggleOnlineStatus() async {
    // منع الضغط المتكرر
    if (_isTogglingStatus) return;
    _isTogglingStatus = true;

    final newOnlineStatus = !isOnline.value;
    final newStatus = newOnlineStatus ? AppConstants.statusAvailable : AppConstants.statusOffline;

    Helpers.showLoadingDialog(
      message: newOnlineStatus ? 'جاري الاتصال...' : 'جاري قطع الاتصال...',
      icon: newOnlineStatus ? Icons.wifi : Icons.wifi_off,
    );

    try {
      // إذا كان هناك ملف سائق، نحدث في الـ Backend
      if (driverProfile.value?.id != null) {
        final response = await _driverRepository.updateDriverStatus(
          driverId: driverProfile.value!.id!,
          status: newStatus,
        ).timeout(const Duration(seconds: 10));

        if (response.success && response.data != null) {
          driverProfile.value = response.data;
        }
      }

      // تحديث الحالة محلياً
      isOnline.value = newOnlineStatus;
      driverStatus.value = newStatus;

      // بدء أو إيقاف تتبع الموقع (بدون await لتجنب التأخير)
      if (newOnlineStatus) {
        _initLocationTracking();
        loadAvailableOrders(); // بدون await
      } else {
        stopLocationTracking();
      }

    } catch (e) {
      debugPrint('Error toggling online status: $e');
      // تحديث الحالة محلياً حتى لو فشل الـ Backend
      isOnline.value = newOnlineStatus;
      driverStatus.value = newStatus;
    }

    // إغلاق Loading دائماً
    Helpers.hideLoadingDialog();
    _isTogglingStatus = false;

    // إظهار رسالة النجاح
    await Future.delayed(const Duration(milliseconds: 100));
    if (newOnlineStatus) {
      Helpers.showSuccessSnackbar('أنت متصل الآن');
    } else {
      Helpers.showInfoSnackbar('أنت غير متصل');
    }
  }

  bool _isTogglingStatus = false;

  /// تهيئة تتبع الموقع بدون dialogs
  void _initLocationTracking() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        isLocationEnabled.value = false;
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever ||
          permission == LocationPermission.denied) {
        isLocationEnabled.value = false;
        return;
      }

      isLocationEnabled.value = true;
      getCurrentLocation();
      startLocationTracking();
    } catch (e) {
      debugPrint('Location init error: $e');
    }
  }

  Future<void> loadAvailableOrders() async {
    final response = await _orderRepository.getAvailableOrders();
    if (response.success && response.data != null) {
      availableOrders.value = response.data!;
    }
  }

  Future<void> loadMyOrders() async {
    final response = await _orderRepository.getDriverOrders();
    if (response.success && response.data != null) {
      myOrders.value = response.data!;
      final activeOrder = response.data!.firstWhereOrNull(
            (o) => o.isAccepted || o.isOnTheWay || o.isInProgress,
      );
      currentOrder.value = activeOrder;
    }
  }

  Future<void> acceptOrder(String orderId) async {
    // التحقق من وجود ملف سائق مسجل
    if (driverProfile.value?.id == null) {
      Helpers.showErrorSnackbar('يجب أن تكون مسجلاً كسائق في النظام لقبول الطلبات');
      return;
    }

    final confirm = await Helpers.showConfirmDialog(
      title: 'قبول الطلب',
      message: 'هل تريد قبول هذا الطلب؟',
      confirmText: 'قبول',
      icon: Icons.assignment_turned_in_rounded,
    );

    if (confirm != true) return;

    Helpers.showLoadingDialog(
      message: 'جاري قبول الطلب...',
      icon: Icons.assignment_turned_in_rounded,
    );

    try {
      await _driverRepository.updateDriverStatus(
        driverId: driverProfile.value!.id!,
        status: AppConstants.statusBusy,
      ).timeout(const Duration(seconds: 10));

      final response = await _orderRepository.updateOrderStatus(
        orderId: orderId,
        status: AppConstants.orderAccepted,
        driverId: driverProfile.value!.id,
      ).timeout(const Duration(seconds: 10));

      Helpers.hideLoadingDialog();

      if (response.success && response.data != null) {
        currentOrder.value = response.data;
        driverStatus.value = AppConstants.statusBusy;
        availableOrders.removeWhere((o) => o.id == orderId);
        myOrders.add(response.data!);
        await _orderRepository.startTracking(orderId);
        Helpers.showSuccessSnackbar('تم قبول الطلب بنجاح');
      } else {
        await _driverRepository.updateDriverStatus(
          driverId: driverProfile.value!.id!,
          status: AppConstants.statusAvailable,
        );
        Helpers.showErrorSnackbar(response.message ?? 'فشل في قبول الطلب');
      }
    } catch (e) {
      Helpers.hideLoadingDialog();
      debugPrint('acceptOrder error: $e');
      Helpers.showErrorSnackbar('انتهت مهلة الاتصال - حاول مرة أخرى');
    }
  }

  bool _isStartingExecution = false;

  Future<void> startExecution(String orderId) async {
    // منع الضغط المتكرر
    if (_isStartingExecution) return;
    _isStartingExecution = true;

    Helpers.showLoadingDialog(
      message: 'جاري بدء التنفيذ...',
      icon: Icons.play_circle_filled_rounded,
    );

    try {
      // محاولة استخدام endpoint بدء التنفيذ مع timeout
      var response = await _orderRepository.startExecution(orderId)
          .timeout(const Duration(seconds: 10));

      // إذا فشل، نستخدم updateOrderStatus كبديل
      if (!response.success) {
        response = await _orderRepository.updateOrderStatus(
          orderId: orderId,
          status: AppConstants.orderInProgress,
        ).timeout(const Duration(seconds: 10));
      }

      // إغلاق Loading
      Helpers.hideLoadingDialog();
      _isStartingExecution = false;

      await Future.delayed(const Duration(milliseconds: 100));

      if (response.success && response.data != null) {
        currentOrder.value = response.data;
        final index = myOrders.indexWhere((o) => o.id == orderId);
        if (index != -1) myOrders[index] = response.data!;
        Helpers.showSuccessSnackbar('تم بدء تنفيذ الطلب');
      } else {
        Helpers.showErrorSnackbar(response.message ?? 'فشل في بدء التنفيذ');
      }
    } catch (e) {
      Helpers.hideLoadingDialog();
      _isStartingExecution = false;
      debugPrint('startExecution error: $e');
      await Future.delayed(const Duration(milliseconds: 100));
      Helpers.showErrorSnackbar('انتهت مهلة الاتصال - حاول مرة أخرى');
    }
  }

  Future<void> completeOrder(String orderId) async {
    final confirm = await Helpers.showConfirmDialog(
      title: 'إكمال الطلب',
      message: 'هل تم إكمال الخدمة بنجاح؟',
      confirmText: 'تأكيد الإكمال',
      icon: Icons.check_circle_rounded,
      confirmColor: AppColors.success,
    );

    if (confirm != true) return;

    Helpers.showLoadingDialog(
      message: 'جاري إكمال الطلب...',
      icon: Icons.check_circle_rounded,
    );
    await _orderRepository.stopTracking(orderId);

    final response = await _orderRepository.updateOrderStatus(
      orderId: orderId,
      status: AppConstants.orderCompleted,
    );

    if (driverProfile.value?.id != null) {
      await _driverRepository.updateDriverStatus(
        driverId: driverProfile.value!.id!,
        status: AppConstants.statusAvailable,
      );
      driverStatus.value = AppConstants.statusAvailable;
    }

    Helpers.hideLoadingDialog();

    if (response.success && response.data != null) {
      currentOrder.value = null;
      final index = myOrders.indexWhere((o) => o.id == orderId);
      if (index != -1) myOrders[index] = response.data!;

      if (driverProfile.value?.id != null) {
        await _driverRepository.incrementTotalTrips(driverProfile.value!.id!);
        await loadDriverProfile();
      }
      Helpers.showSuccessSnackbar('تم إكمال الطلب بنجاح');
    } else {
      Helpers.showErrorSnackbar(response.message ?? 'فشل في إكمال الطلب');
    }
  }

  /// إكمال الطلب مع تفاصيل الكمية والسعر
  Future<void> completeOrderWithDetails({
    required String orderId,
    required double quantity,
    required double totalPrice,
    String? notes,
  }) async {
    Helpers.showLoadingDialog(
      message: 'جاري إكمال الطلب...',
      icon: Icons.attach_money_rounded,
    );

    try {
      // إيقاف التتبع
      await _orderRepository.stopTracking(orderId);

      // تحديث الطلب مع السعر النهائي
      final response = await _orderRepository.updateOrderStatus(
        orderId: orderId,
        status: AppConstants.orderCompleted,
      );

      Helpers.hideLoadingDialog();

      if (response.success && response.data != null) {
        // تحديث الأرباح
        if (driverProfile.value?.id != null) {
          await _driverRepository.addEarnings(
            driverId: driverProfile.value!.id!,
            amount: totalPrice,
          );
          // إعادة تحميل ملف السائق لتحديث الأرباح
          await loadDriverProfile();
        }

        currentOrder.value = null;
        final index = myOrders.indexWhere((o) => o.id == orderId);
        if (index != -1) {
          myOrders[index] = response.data!;
        }

        // تحديث حالة السائق
        if (driverProfile.value?.id != null) {
          await _driverRepository.updateDriverStatus(
            driverId: driverProfile.value!.id!,
            status: AppConstants.statusAvailable,
          );
          driverStatus.value = AppConstants.statusAvailable;
        }

        // زيادة عدد الرحلات
        if (driverProfile.value?.id != null) {
          await _driverRepository.incrementTrips(driverProfile.value!.id!);
        }

        Get.back(); // العودة من صفحة إكمال الطلب
        Helpers.showSuccessSnackbar('تم إكمال الطلب بنجاح\nالأرباح: ${totalPrice.toStringAsFixed(0)} ل.س');
      } else {
        Helpers.showErrorSnackbar(response.message ?? 'فشل في إكمال الطلب');
      }
    } catch (e) {
      Helpers.hideLoadingDialog();
      Helpers.showErrorSnackbar('حدث خطأ: $e');
    }
  }

  /// التحقق من وجود طلبات جديدة وإرسال إشعار
  Future<void> checkForNewOrders() async {
    if (!isOnline.value) return;

    final oldCount = availableOrders.length;
    await loadAvailableOrders();
    final newCount = availableOrders.length;

    // إذا وجدت طلبات جديدة
    if (newCount > oldCount && availableOrders.isNotEmpty) {
      final newOrder = availableOrders.first;
      await _showNewOrderNotification(newOrder);
    }
  }

  /// إظهار إشعار طلب جديد
  Future<void> _showNewOrderNotification(OrderModel order) async {
    // استخدام الإشعارات المحلية
    // سيتم استدعاء هذه الدالة من خدمة الإشعارات
  }

  Future<void> loadNotifications() async {
    final userId = StorageService.getUserId();
    if (userId == null) return;

    final response = await _notificationRepository.getUserNotifications(userId);
    if (response.success && response.data != null) {
      notifications.value = response.data!;
    }

    final countResponse = await _notificationRepository.getUnreadCount(userId);
    if (countResponse.success && countResponse.data != null) {
      unreadCount.value = countResponse.data!;
    }
  }

  Future<void> markNotificationAsRead(String notificationId) async {
    final response = await _notificationRepository.markAsRead(notificationId);
    if (response.success) {
      final index = notifications.indexWhere((n) => n.id == notificationId);
      if (index != -1) {
        notifications[index] = notifications[index].copyWith(isRead: true);
      }
      if (unreadCount.value > 0) unreadCount.value--;
    }
  }

  Future<void> markAllAsRead() async {
    final userId = StorageService.getUserId();
    if (userId == null) return;

    final response = await _notificationRepository.markAllAsRead(userId);
    if (response.success) {
      for (int i = 0; i < notifications.length; i++) {
        notifications[i] = notifications[i].copyWith(isRead: true);
      }
      unreadCount.value = 0;
    }
  }

  Future<void> refreshData() async {
    await Future.wait([
      loadDriverProfile(),
      loadAvailableOrders(),
      loadMyOrders(),
      loadNotifications(),
    ]);
  }

  bool get hasActiveOrder => currentOrder.value != null;
  int get completedOrdersCount => myOrders.where((o) => o.isCompleted).length;
  double get totalEarnings => driverProfile.value?.totalEarnings ?? 0;
  double get rating => driverProfile.value?.rating ?? 0;
}