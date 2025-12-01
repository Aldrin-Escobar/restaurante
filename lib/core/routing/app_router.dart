import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../constants/app_routes.dart';
import '../../models/user.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/register_screen.dart';
import '../../screens/auth/profile_screen.dart';
import '../../screens/cliente/cliente_shell_screen.dart';
import '../../screens/catalog/catalog_screen.dart';
import '../../screens/orders/cart_screen.dart';
import '../../screens/reservations/reservations_list_screen.dart';
import '../../screens/orders/order_history_screen.dart';
import '../../screens/history/history_screen.dart';
import '../../screens/admin/admin_home_screen.dart';
import '../../screens/admin/platos_management_screen.dart';
import '../../screens/admin/promotions_management_screen.dart';
import '../../screens/admin/daily_menu_management_screen.dart';
import '../../screens/admin/stock_management_screen.dart';
import '../../screens/admin/ingredients_management_screen.dart';
import '../../screens/admin/mesas_management_screen.dart';
import '../../screens/kitchen/kitchen_panel_screen.dart';
import '../../screens/kitchen/today_reservations_screen.dart';
import '../../screens/employee/employee_home_screen.dart';
import '../../screens/employee/quick_stock_management_screen.dart';
import '../../screens/reports/reports_dashboard_screen.dart';

/// App router configuration with role-based navigation
class AppRouter {
  /// Current user for role-based routing
  static User? currentUser;

  /// Check if user has required role
  static bool _hasRole(List<String> allowedRoles) {
    if (currentUser == null) return false;
    return allowedRoles.contains(currentUser!.rol);
  }

  /// Redirect logic based on authentication and role
  static String? _redirect(BuildContext context, GoRouterState state) {
    final isLoggedIn = currentUser != null;
    final isAuthRoute =
        state.matchedLocation == AppRoutes.login ||
        state.matchedLocation == AppRoutes.register;

    // If not logged in and trying to access protected route, redirect to login
    if (!isLoggedIn && !isAuthRoute) {
      return AppRoutes.login;
    }

    // If logged in and on auth route, redirect to role-specific home
    if (isLoggedIn && isAuthRoute) {
      return _getRoleBasedHome(currentUser!.rol);
    }

    // Check role-based access
    if (isLoggedIn) {
      final location = state.matchedLocation;

      // Admin routes
      if (location.startsWith('/admin') && !_hasRole(['ADMIN', 'GERENTE'])) {
        return _getRoleBasedHome(currentUser!.rol);
      }

      // Kitchen routes
      if (location.startsWith('/kitchen') && !_hasRole(['COCINA', 'ADMIN'])) {
        return _getRoleBasedHome(currentUser!.rol);
      }

      // Employee routes
      if (location.startsWith('/employee') &&
          !_hasRole(['EMPLEADO', 'ADMIN'])) {
        return _getRoleBasedHome(currentUser!.rol);
      }

      // Reports routes (Manager only)
      if (location.startsWith('/reports') && !_hasRole(['GERENTE', 'ADMIN'])) {
        return _getRoleBasedHome(currentUser!.rol);
      }
    }

    return null; // No redirect needed
  }

  /// Get home route based on user role
  static String _getRoleBasedHome(String rol) {
    switch (rol) {
      case 'ADMIN':
        return AppRoutes.adminHome;
      case 'COCINA':
        return AppRoutes.kitchenPanel;
      case 'EMPLEADO':
        return AppRoutes.employeeHome;
      case 'GERENTE':
        return AppRoutes.reportsDashboard;
      case 'CLIENTE':
      default:
        return AppRoutes.home;
    }
  }

  static GoRouter router = GoRouter(
    initialLocation: AppRoutes.login,
    redirect: _redirect,
    routes: [
      // Auth routes (public)
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => const ProfileScreen(),
      ),

      // Cliente routes (CLIENTE role)
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const ClienteShellScreen(),
      ),
      GoRoute(
        path: AppRoutes.catalog,
        builder: (context, state) => const CatalogScreen(),
      ),
      GoRoute(
        path: AppRoutes.cart,
        builder: (context, state) => const CartScreen(),
      ),
      GoRoute(
        path: AppRoutes.reservationsList,
        builder: (context, state) => const ReservationsListScreen(),
      ),
      GoRoute(
        path: AppRoutes.orderHistory,
        builder: (context, state) => const OrderHistoryScreen(),
      ),
      GoRoute(
        path: AppRoutes.history,
        builder: (context, state) => const HistoryScreen(),
      ),

      // Admin routes (ADMIN, GERENTE roles)
      GoRoute(
        path: AppRoutes.adminHome,
        builder: (context, state) => const AdminHomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.platosManagement,
        builder: (context, state) => const PlatosManagementScreen(),
      ),
      GoRoute(
        path: AppRoutes.promotionsManagement,
        builder: (context, state) => const PromotionsManagementScreen(),
      ),
      GoRoute(
        path: AppRoutes.dailyMenuManagement,
        builder: (context, state) => const DailyMenuManagementScreen(),
      ),
      GoRoute(
        path: AppRoutes.stockManagement,
        builder: (context, state) => const StockManagementScreen(),
      ),
      GoRoute(
        path: AppRoutes.ingredientsManagement,
        builder: (context, state) => const IngredientsManagementScreen(),
      ),
      GoRoute(
        path: AppRoutes.mesasManagement,
        builder: (context, state) => const MesasManagementScreen(),
      ),

      // Kitchen routes (COCINA, ADMIN roles)
      GoRoute(
        path: AppRoutes.kitchenPanel,
        builder: (context, state) => const KitchenPanelScreen(),
      ),
      GoRoute(
        path: AppRoutes.todayReservations,
        builder: (context, state) => const TodayReservationsScreen(),
      ),

      // Employee routes (EMPLEADO, ADMIN roles)
      GoRoute(
        path: AppRoutes.employeeHome,
        builder: (context, state) => const EmployeeHomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.quickStockManagement,
        builder: (context, state) => const QuickStockManagementScreen(),
      ),

      // Manager routes (GERENTE, ADMIN roles)
      GoRoute(
        path: AppRoutes.reportsDashboard,
        builder: (context, state) => const ReportsDashboardScreen(),
      ),
    ],
    errorBuilder: (context, state) =>
        Scaffold(body: Center(child: Text('Error: ${state.error}'))),
  );
}
