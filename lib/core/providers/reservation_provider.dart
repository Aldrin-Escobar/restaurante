import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../repositories/reservation_repository.dart';
import '../../models/reserva.dart';
import 'supabase_provider.dart';

/// Provider for ReservationRepository
final reservationRepositoryProvider = Provider<ReservationRepository>((ref) {
  return ReservationRepository(ref.read(supabaseServiceProvider));
});

/// FutureProvider.family for user reservations
/// Returns all reservations for a specific user
final userReservationsProvider = FutureProvider.family<List<Reserva>, int>((
  ref,
  userId,
) {
  return ref.watch(reservationRepositoryProvider).getUserReservations(userId);
});

/// FutureProvider.family for future reservations
/// Returns only future reservations for a specific user
final futureReservationsProvider = FutureProvider.family<List<Reserva>, int>((
  ref,
  userId,
) {
  return ref.watch(reservationRepositoryProvider).getFutureReservations(userId);
});
