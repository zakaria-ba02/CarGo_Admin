import 'package:get/get.dart';
import '../views/auth/Splash view.dart';
import '../views/auth/login_view.dart';
import '../views/admin/admin_home_view.dart';
import '../views/admin/services_view.dart';
import '../views/admin/inventory_view.dart';
import '../views/admin/orders_view.dart';
import '../views/admin/driver_requests_view.dart';
import '../views/driver/driver_home_view.dart';
import '../views/driver/driver_orders_view.dart';
import '../views/driver/driver_map_view.dart';
import '../views/driver/notifications_view.dart';
import '../views/driver/complete_order_view.dart';
import '../bindings/app_binding.dart';

class AppRoutes {
  // Auth Routes
  static const String splash = '/';
  static const String login = '/login';

  // Admin Routes
  static const String adminHome = '/admin/home';
  static const String adminServices = '/admin/services';
  static const String adminInventory = '/admin/inventory';
  static const String adminOrders = '/admin/orders';
  static const String adminDriverRequests = '/admin/driver-requests';

  // Driver Routes
  static const String driverHome = '/driver/home';
  static const String driverOrders = '/driver/orders';
  static const String driverMap = '/driver/map';
  static const String driverNotifications = '/driver/notifications';
  static const String driverCompleteOrder = '/driver/complete-order';

  static List<GetPage> get pages => [
    // Splash
    GetPage(
      name: splash,
      page: () => const SplashView(),
      binding: AppBinding(),
      transition: Transition.fadeIn,
    ),

    // Auth
    GetPage(
      name: login,
      page: () => const LoginView(),
      binding: AppBinding(),
      transition: Transition.fadeIn,
    ),

    // Admin
    GetPage(
      name: adminHome,
      page: () => const AdminHomeView(),
      binding: AppBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: adminServices,
      page: () => const ServicesView(),
      binding: AppBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: adminInventory,
      page: () => const InventoryView(),
      binding: AppBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: adminOrders,
      page: () => const OrdersView(),
      binding: AppBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: adminDriverRequests,
      page: () => const DriverRequestsView(),
      binding: AppBinding(),
      transition: Transition.rightToLeft,
    ),

    // Driver
    GetPage(
      name: driverHome,
      page: () => const DriverHomeView(),
      binding: AppBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: driverOrders,
      page: () => const DriverOrdersView(),
      binding: AppBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: driverMap,
      page: () => const DriverMapView(),
      binding: AppBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: driverNotifications,
      page: () => const NotificationsView(),
      binding: AppBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: driverCompleteOrder,
      page: () => CompleteOrderView(order: Get.arguments),
      binding: AppBinding(),
      transition: Transition.rightToLeft,
    ),
  ];
}