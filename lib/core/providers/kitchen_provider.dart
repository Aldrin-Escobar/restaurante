import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../repositories/kitchen_repository.dart';
import '../../models/pedido.dart';
import '../../models/reserva.dart';
import 'supabase_provider.dart';

/// Provider for KitchenRepository
final kitchenRepositoryProvider = Provider<KitchenRepository>((ref) {
  return KitchenRepository(ref.read(supabaseServiceProvider));
});

/// StreamProvider for active orders with realtime updates
/// Automatically updates when orders change in the database
/// Validates: Requirements 12.1
final activePedidosProvider = StreamProvider<List<Pedido>>((ref) {
  return ref.watch(kitchenRepositoryProvider).watchActivePedidos();
});

/// FutureProvider for orders filtered by status
/// Takes estado as parameter (PENDIENTE, EN_PREPARACION, LISTO, etc.)
/// Validates: Requirements 12.3
final pedidosByStatusProvider = FutureProvider.family<List<Pedido>, String>((
  ref,
  estado,
) {
  return ref.watch(kitchenRepositoryProvider).getPedidosByStatus(estado);
});

/// FutureProvider for today's reservations (tipo MESA)
/// Validates: Requirements 13.1
final todayReservationsProvider = FutureProvider<List<Reserva>>((ref) {
  return ref.watch(kitchenRepositoryProvider).getTodayReservations();
});

/// FutureProvider for order detail with items
/// Takes pedidoId as parameter
/// Validates: Requirements 12.2
final pedidoDetailProvider = FutureProvider.family<Pedido, int>((
  ref,
  pedidoId,
) {
  return ref.watch(kitchenRepositoryProvider).getPedidoDetail(pedidoId);
});
