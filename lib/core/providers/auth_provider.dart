import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../repositories/auth_repository.dart';
import '../../models/user.dart';
import 'supabase_provider.dart';

/// Provider for AuthRepository
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.read(supabaseServiceProvider));
});

/// StreamProvider for authentication state changes
/// Returns User when authenticated, null when not authenticated
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

/// StateProvider for current user
/// This is used to store the current user state in the app
final currentUserProvider = StateProvider<User?>((ref) => null);
