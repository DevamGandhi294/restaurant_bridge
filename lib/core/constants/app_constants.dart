class AppConstants {
  // Firebase Collections
  static const String restaurants = 'restaurants';
  static const String tables = 'tables';
  static const String menu = 'menu';
  static const String orders = 'orders';
  static const String messages = 'messages';
  static const String dailyRevenue = 'daily_revenue';

  // Order Status
  static const String pending = 'pending';
  static const String preparing = 'preparing';
  static const String ready = 'ready';
  static const String served = 'served';
  static const String cancelled = 'cancelled';

  // Table Status
  static const String free = 'free';
  static const String occupied = 'occupied';

  // Message From
  static const String waiter = 'waiter';
  static const String chef = 'chef';

  // Message Tags
  static const String urgent = 'urgent';
  static const String specialRequest = 'special_request';
  static const String allergyAlert = 'allergy_alert';
  static const String delayOkay = 'delay_okay';

  // Local Storage Keys
  static const String restaurantIdKey = 'restaurant_id';
  static const String isLoggedInKey = 'is_logged_in';
}