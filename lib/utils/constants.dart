class AppConstants {
  // ═══════════════════════════════════════════════════════════════
  // API Configuration
  // ═══════════════════════════════════════════════════════════════
  static const String baseUrl = 'https://cargo-henna.vercel.app/api'; // غيّر للـ IP الخاص بك
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // ═══════════════════════════════════════════════════════════════
  // Storage Keys
  // ═══════════════════════════════════════════════════════════════
  static const String tokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userKey = 'user_data';
  static const String userRoleKey = 'user_role';
  static const String isLoggedInKey = 'is_logged_in';
  static const String languageKey = 'language';
  static const String themeKey = 'theme_mode';

  // ═══════════════════════════════════════════════════════════════
  // User Roles
  // ═══════════════════════════════════════════════════════════════
  static const String roleAdmin = 'admin';
  static const String roleDriver = 'driver';
  static const String roleCustomer = 'customer';

  // ═══════════════════════════════════════════════════════════════
  // Driver Status
  // ═══════════════════════════════════════════════════════════════
  static const String statusAvailable = 'available';
  static const String statusBusy = 'busy';
  static const String statusOffline = 'offline';
  static const String statusOnBreak = 'on_break';

  // ═══════════════════════════════════════════════════════════════
  // Order Status
  // ═══════════════════════════════════════════════════════════════
  static const String orderPending = 'pending';
  static const String orderAccepted = 'accepted';
  static const String orderOnTheWay = 'on_the_way';
  static const String orderInProgress = 'in_progress';
  static const String orderCompleted = 'completed';
  static const String orderCancelled = 'cancelled';
  static const String orderFailed = 'failed';

  // ═══════════════════════════════════════════════════════════════
  // Order Types
  // ═══════════════════════════════════════════════════════════════
  static const String orderTypeImmediate = 'immediate';
  static const String orderTypeScheduled = 'scheduled';

  // ═══════════════════════════════════════════════════════════════
  // Service Types
  // ═══════════════════════════════════════════════════════════════
  static const String serviceFuel = 'fuel';
  static const String serviceCarWash = 'car_wash';
  static const String serviceOilChange = 'oil_change';
  static const String serviceBattery = 'battery';
  static const String serviceTires = 'tires';

  // ═══════════════════════════════════════════════════════════════
  // Item Types (Inventory)
  // ═══════════════════════════════════════════════════════════════
  static const String itemFuel = 'fuel';
  static const String itemOil = 'oil';
  static const String itemBattery = 'battery';
  static const String itemTires = 'tires';
  static const String itemOther = 'other';

  // ═══════════════════════════════════════════════════════════════
  // Driver Request Status
  // ═══════════════════════════════════════════════════════════════
  static const String requestNone = 'none';
  static const String requestPending = 'pending';
  static const String requestApproved = 'approved';
  static const String requestRejected = 'rejected';

  // ═══════════════════════════════════════════════════════════════
  // Notification Types
  // ═══════════════════════════════════════════════════════════════
  static const String notifOrderUpdate = 'order_update';
  static const String notifDriverAssigned = 'driver_assigned';
  static const String notifOrderCompleted = 'order_completed';
  static const String notifPayment = 'payment';
  static const String notifSystem = 'system';

  // ═══════════════════════════════════════════════════════════════
  // Pagination
  // ═══════════════════════════════════════════════════════════════
  static const int defaultPageSize = 20;
  static const int notificationsLimit = 20;

  // ═══════════════════════════════════════════════════════════════
  // Location
  // ═══════════════════════════════════════════════════════════════
  static const double defaultLatitude = 24.7136; // الرياض
  static const double defaultLongitude = 46.6753;
  static const double defaultZoom = 15.0;
  static const double searchRadius = 5.0; // km

  // ═══════════════════════════════════════════════════════════════
  // Animation Durations
  // ═══════════════════════════════════════════════════════════════
  static const Duration fastAnimation = Duration(milliseconds: 200);
  static const Duration normalAnimation = Duration(milliseconds: 300);
  static const Duration slowAnimation = Duration(milliseconds: 500);

  // ═══════════════════════════════════════════════════════════════
  // Sizes
  // ═══════════════════════════════════════════════════════════════
  static const double borderRadius = 12.0;
  static const double cardRadius = 16.0;
  static const double buttonRadius = 12.0;
  static const double inputRadius = 10.0;

  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  static const double paddingXLarge = 32.0;

  static const double iconSmall = 16.0;
  static const double iconMedium = 24.0;
  static const double iconLarge = 32.0;
  static const double iconXLarge = 48.0;

  // ═══════════════════════════════════════════════════════════════
  // App Info
  // ═══════════════════════════════════════════════════════════════
  static const String appName = 'Car Services';
  static const String appVersion = '1.0.0';
}

// ═══════════════════════════════════════════════════════════════
// API Endpoints
// ═══════════════════════════════════════════════════════════════
class ApiEndpoints {
  // Auth
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String refresh = '/auth/refresh';
  static const String profile = '/auth/profile';
  static const String logout = '/auth/logout';

  // Users
  static const String users = '/users';
  static const String myProfile = '/users/me/profile';
  static const String updateLocation = '/users/me/location';
  static const String requestDriver = '/users/me/request-driver';
  static const String pendingDriverRequests = '/users/driver-requests/pending';
  static String userById(String id) => '/users/$id';
  static String approveDriver(String id) => '/users/$id/approve-driver';
  static String rejectDriver(String id) => '/users/$id/reject-driver';
  static String deactivateUser(String id) => '/users/$id/deactivate';
  static String activateUser(String id) => '/users/$id/activate';
  static String deleteUser(String id) => '/users/$id';

  // Drivers
  static const String drivers = '/drivers';
  static const String availableDrivers = '/drivers/status/available';
  static const String driverStats = '/drivers/stats/overview';
  static String driverById(String id) => '/drivers/$id';
  static String driverByUserId(String userId) => '/drivers/user/$userId';
  static String driverStatus(String id) => '/drivers/$id/status';
  static String driverLocation(String id) => '/drivers/$id/location';
  static String verifyDriver(String id) => '/drivers/$id/verify';
  static String driverEarnings(String id) => '/drivers/$id/earnings';
  static String driverRating(String id) => '/drivers/$id/rating';
  static String driverTrips(String id) => '/drivers/$id/trips';
  static String deactivateDriver(String id) => '/drivers/$id/deactivate';
  static String activateDriver(String id) => '/drivers/$id/activate';

  // Services
  static const String services = '/services';
  static const String popularServices = '/services/popular';
  static const String serviceStats = '/services/stats';
  static String serviceById(String id) => '/services/$id';
  static String servicesByType(String type) => '/services/type/$type';
  static String servicesByCategory(String category) => '/services/category/$category';
  static String deactivateService(String id) => '/services/$id/deactivate';
  static String activateService(String id) => '/services/$id/activate';
  static String updateServiceRating(String id) => '/services/$id/rating';
  static String incrementOrderCount(String id) => '/services/$id/order-count';

  // Orders
  static const String orders = '/orders';
  static const String createOrder = '/orders/create/order';
  static const String myOrders = '/orders/my';
  static const String availableOrders = '/orders/available/list';
  static const String driverOrders = '/orders/driver/my';
  static const String orderStats = '/orders/stats/all';
  static String orderById(String id) => '/orders/$id';
  static String assignDriver(String id) => '/orders/$id/assign-driver';
  static String updateOrderStatus(String id) => '/orders/$id/status';
  static String rateOrder(String id) => '/orders/$id/rate';
  static String cancelOrder(String id) => '/orders/$id/cancel';
  static String startExecution(String id) => '/orders/$id/start-execution';
  static String driverLocationTracking(String id) => '/orders/$id/driver-location';
  static String startTracking(String id) => '/orders/$id/start-tracking';
  static String stopTracking(String id) => '/orders/$id/stop-tracking';

  // Inventory
  static const String inventory = '/inventory';
  static const String lowStock = '/inventory/low-stock';
  static const String inventorySummary = '/inventory/summary';
  static const String inventoryByType = '/inventory/stats/by-type';
  static String inventoryById(String id) => '/inventory/$id';
  static String inventoryByItemType(String type) => '/inventory/type/$type';
  static String decreaseQuantity(String id) => '/inventory/$id/decrease';
  static String increaseQuantity(String id) => '/inventory/$id/increase';
  static String deactivateInventory(String id) => '/inventory/$id/deactivate';
  static String activateInventory(String id) => '/inventory/$id/activate';

  // Notifications
  static const String notifications = '/notifications';
  static String userNotifications(String userId) => '/notifications/user/$userId';
  static String unreadNotifications(String userId) => '/notifications/user/$userId/unread';
  static String unreadCount(String userId) => '/notifications/user/$userId/unread-count';
  static String markAsRead(String id) => '/notifications/$id/read';
  static String markAllAsRead(String userId) => '/notifications/user/$userId/read-all';
  static String deleteNotification(String id) => '/notifications/$id';
  static String deleteAllNotifications(String userId) => '/notifications/user/$userId/all';

  // Ratings
  static const String ratings = '/ratings';
  static String ratingById(String id) => '/ratings/$id';
  static String ratingsByOrder(String orderId) => '/ratings/order/$orderId';
  static String ratingsByService(String serviceId) => '/ratings/service/$serviceId';
  static String ratingsByDriver(String driverId) => '/ratings/driver/$driverId';
  static String avgRatingForService(String serviceId) => '/ratings/service/$serviceId/average';
  static String avgRatingForDriver(String driverId) => '/ratings/driver/$driverId/average';
  static String ratingDistribution(String serviceId) => '/ratings/service/$serviceId/distribution';

  // Vehicles
  static const String vehicles = '/vehicles';
  static const String myVehicles = '/vehicles/my';
  static const String vehicleCount = '/vehicles/stats/count';
  static String vehicleById(String id) => '/vehicles/$id';
  static String userVehicles(String userId) => '/vehicles/user/$userId';
  static String vehicleLocation(String id) => '/vehicles/$id/location';
  static String vehicleServiceDate(String id) => '/vehicles/$id/service-date';
  static String deactivateVehicle(String id) => '/vehicles/$id/deactivate';
  static String activateVehicle(String id) => '/vehicles/$id/activate';
}