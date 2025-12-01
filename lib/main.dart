import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
// TODO: Descomentar cuando se implemente Tarea 10 (Notificaciones)
// import 'package:firebase_core/firebase_core.dart';
import 'core/routing/app_router.dart';
import 'core/services/supabase_service.dart';
import 'core/services/storage_service.dart';
// import 'core/services/notification_service.dart';
import 'core/services/connectivity_service.dart';
import 'core/services/sync_service.dart';
import 'core/constants/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'core/providers/auth_provider.dart';
import 'core/providers/supabase_provider.dart';
import 'core/providers/storage_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize SharedPreferences first (required by Supabase)
  await SharedPreferences.getInstance();

  // Load environment variables
  await dotenv.load(fileName: 'assets/env/.env');

  // TODO: Descomentar cuando se configure Firebase (Tarea 10 - Notificaciones)
  /*
  // Initialize Firebase (optional - only needed for notifications)
  try {
    await Firebase.initializeApp();
    debugPrint('Firebase initialized successfully');
  } catch (e) {
    debugPrint('Firebase initialization failed: $e');
    debugPrint('Continuing without Firebase (notifications will not work)');
  }
  */

  // Initialize services
  final supabaseUrl = dotenv.env['API_URL_SUPABASE'] ?? '';
  final supabaseKey = dotenv.env['API_KEY_SUPABASE'] ?? '';

  debugPrint('🔵 Configuración Supabase:');
  debugPrint('🔵 URL: $supabaseUrl');
  debugPrint(
    '🔵 Key (primeros 20 chars): ${supabaseKey.length > 20 ? supabaseKey.substring(0, 20) : supabaseKey}...',
  );
  debugPrint('🔵 Key length: ${supabaseKey.length}');

  if (supabaseUrl.isEmpty || supabaseKey.isEmpty) {
    debugPrint('🔴 ERROR: Variables de entorno de Supabase no configuradas!');
  }

  // Advertencia si parece ser service_role key en lugar de anon key
  if (supabaseKey.startsWith('sb_secret_') || supabaseKey.startsWith('sbp_')) {
    debugPrint('⚠️ ADVERTENCIA: La API key parece ser una service_role key.');
    debugPrint(
      '⚠️ Para apps móviles deberías usar la ANON KEY (empieza con eyJ...)',
    );
  }

  final supabaseService = SupabaseService();
  try {
    await supabaseService.initialize(supabaseUrl, supabaseKey);
    debugPrint('✅ Supabase inicializado correctamente');
  } catch (e) {
    debugPrint('🔴 Error al inicializar Supabase: $e');
  }

  final storageService = StorageService();
  await storageService.initialize();
  setStorageServiceInstance(storageService);

  // TODO: Descomentar cuando se implemente Tarea 10 (Notificaciones)
  // final notificationService = NotificationService();
  // await notificationService.initialize();

  final connectivityService = ConnectivityService();
  await connectivityService.initialize();

  final syncService = SyncService(storageService, connectivityService);
  await syncService.initialize();

  // Create ProviderScope with overrides for initialized services
  runApp(
    ProviderScope(
      overrides: [supabaseServiceProvider.overrideWithValue(supabaseService)],
      child: const MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Listen to auth state changes and update router
    ref.listen(currentUserProvider, (previous, next) {
      AppRouter.currentUser = next;
      // Force router to re-evaluate redirects
      AppRouter.router.refresh();
    });

    return MaterialApp.router(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: AppRouter.router,
    );
  }
}
