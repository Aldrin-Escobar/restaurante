/// App route constants
class AppRoutes {
  AppRoutes._();

  // Auth routes
  static const String login = '/login';
  static const String register = '/register';
  static const String profile = '/profile';

  // Cliente routes
  static const String home = '/';
  static const String catalog = '/catalog';
  static const String platoDetail = '/catalog/:id';
  static const String cart = '/cart';
  static const String createReservation = '/reservations/create';
  static const String reservationsList = '/reservations';
  static const String orderStatus = '/orders/:id';
  static const String orderHistory = '/orders/history';
  static const String history = '/history';

  // Admin routes
  static const String adminHome = '/admin';
  static const String platosManagement = '/admin/platos';
  static const String ingredientsManagement = '/admin/ingredients';
  static const String promotionsManagement = '/admin/promotions';
  static const String dailyMenuManagement = '/admin/daily-menu';
  static const String stockManagement = '/admin/stock';
  static const String mesasManagement = '/admin/mesas';

  // Kitchen routes
  static const String kitchenPanel = '/kitchen';
  static const String todayReservations = '/kitchen/reservations';

  // Employee routes
  static const String employeeHome = '/employee';
  static const String quickStockManagement = '/employee/quick-stock';

  // Manager routes
  static const String reportsDashboard = '/reports';
}
