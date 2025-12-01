import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../repositories/order_repository.dart';
import '../../models/pedido.dart';
import 'supabase_provider.dart';

/// Provider for OrderRepository
final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return OrderRepository(ref.read(supabaseServiceProvider));
});

/// Provider for user orders with chronological sorting
/// Takes userId as parameter
final userOrdersProvider = FutureProvider.family<List<Pedido>, int>((
  ref,
  userId,
) {
  return ref.watch(orderRepositoryProvider).getUserOrders(userId);
});

/// Provider for order detail
/// Takes orderId as parameter
final orderDetailProvider = FutureProvider.family<Pedido, int>((ref, orderId) {
  return ref.watch(orderRepositoryProvider).getOrderDetail(orderId);
});
