import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../repositories/employee_repository.dart';
import 'supabase_provider.dart';

/// Provider for EmployeeRepository
/// Validates: Requirements 14.1, 14.2, 14.3, 14.4, 14.5
final employeeRepositoryProvider = Provider<EmployeeRepository>((ref) {
  return EmployeeRepository(ref.read(supabaseServiceProvider));
});

/// Provider for platos list for stock management
final platosForStockManagementProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) {
      return ref
          .watch(employeeRepositoryProvider)
          .getAllPlatosForStockManagement();
    });

/// Provider for ingredients list for stock management
final ingredientsForStockManagementProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) {
      return ref
          .watch(employeeRepositoryProvider)
          .getAllIngredientsForStockManagement();
    });
