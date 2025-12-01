import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;
import '../core/services/supabase_service.dart';
import '../core/errors/app_exception.dart';
import '../models/user.dart';

/// Repository for authentication operations
class AuthRepository {
  final SupabaseService _supabase;

  AuthRepository(this._supabase);

  /// Register a new user with Supabase Auth and create profile in usuarios table
  /// Validates: Requirements 1.1
  /// [rol] defaults to 'CLIENTE' but can be set for testing purposes
  Future<User> register(
    String email,
    String password,
    String nombre, {
    String rol = 'CLIENTE',
  }) async {
    try {
      // Step 1: Create auth user with Supabase Auth
      final authResponse = await _supabase.client.auth.signUp(
        email: email,
        password: password,
        data: {'nombre': nombre, 'rol': rol},
      );

      if (authResponse.user == null) {
        throw AuthException('Failed to create user account');
      }

      final authUser = authResponse.user!;

      // Step 2: Create user profile in usuarios table
      // El ID se auto-genera (BIGSERIAL), guardamos el UUID en auth_uuid
      final userData = {
        'auth_uuid': authUser.id, // UUID de Supabase Auth
        'nombre': nombre,
        'email': email,
        'rol': rol,
      };

      final userRecord = await _supabase.insert('usuarios', userData);

      return User.fromJson(userRecord);
    } on supabase.AuthException catch (e) {
      print('🔴 Auth Error: ${e.message}');
      throw AuthException(
        'Registration failed: ${e.message}',
        code: 'registration_error',
        originalError: e,
      );
    } catch (e) {
      print('🔴 General Error: $e');
      print('🔴 Error Type: ${e.runtimeType}');
      if (e is AppException) rethrow;
      throw AuthException(
        'Registration failed: $e',
        code: 'registration_error',
        originalError: e,
      );
    }
  }

  /// Login user with email and password, loading complete profile
  /// Validates: Requirements 1.2
  Future<User> login(String email, String password) async {
    try {
      print('🔵 [AuthRepository] Iniciando login para: $email');

      // Step 1: Authenticate with Supabase Auth
      final authResponse = await _supabase.client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      print('🔵 [AuthRepository] Respuesta de auth recibida');

      if (authResponse.user == null) {
        print('🔴 [AuthRepository] Usuario null en respuesta');
        throw AuthException(
          'Credenciales inválidas',
          code: 'invalid_credentials',
        );
      }

      final authUser = authResponse.user!;
      print('✅ [AuthRepository] Auth exitoso, UUID: ${authUser.id}');

      // Step 2: Load complete user profile from usuarios table
      print('🔵 [AuthRepository] Buscando perfil en tabla usuarios...');
      final userRecords = await _supabase.select(
        'usuarios',
        filters: {'auth_uuid': authUser.id}, // Buscar por UUID de Auth
        limit: 1,
      );

      if (userRecords.isEmpty) {
        print(
          '🔴 [AuthRepository] Perfil no encontrado para UUID: ${authUser.id}',
        );
        throw AuthException(
          'No se encontró el perfil de usuario. Contacta al administrador.',
          code: 'user_not_found',
        );
      }

      print('✅ [AuthRepository] Perfil encontrado, parseando...');
      return User.fromJson(userRecords.first);
    } on supabase.AuthException catch (e) {
      print('🔴 [AuthRepository] Supabase AuthException: ${e.message}');
      print('🔴 [AuthRepository] Status Code: ${e.statusCode}');

      // Mapear errores específicos de Supabase
      String userMessage;
      String errorCode;

      final msg = e.message.toLowerCase();

      // Detectar errores de DNS/conexión primero (Failed host lookup)
      if (msg.contains('failed host lookup') ||
          msg.contains('socketexception') ||
          msg.contains('no address associated')) {
        throw NetworkException(
          'No se puede conectar al servidor. Verifica:\n'
          '• Tu conexión a internet\n'
          '• Que el proyecto de Supabase esté activo\n'
          '• La URL de Supabase sea correcta',
          code: 'connection_failed',
          originalError: e,
        );
      }

      if (msg.contains('invalid login credentials') ||
          msg.contains('invalid_credentials')) {
        userMessage = 'Email o contraseña incorrectos';
        errorCode = 'invalid_credentials';
      } else if (msg.contains('email not confirmed')) {
        userMessage =
            'Tu email no ha sido confirmado. Revisa tu bandeja de entrada.';
        errorCode = 'email_not_confirmed';
      } else if (msg.contains('user not found')) {
        userMessage = 'No existe una cuenta con ese email';
        errorCode = 'user_not_found';
      } else if (msg.contains('too many requests')) {
        userMessage =
            'Demasiados intentos. Espera unos minutos e intenta de nuevo.';
        errorCode = 'rate_limit';
      } else if (msg.contains('network') || msg.contains('connection')) {
        userMessage = 'Error de conexión. Verifica tu internet.';
        errorCode = 'network_error';
      } else {
        userMessage = 'Error de autenticación: ${e.message}';
        errorCode = 'auth_error';
      }

      throw AuthException(userMessage, code: errorCode, originalError: e);
    } catch (e) {
      print('🔴 [AuthRepository] Error general: $e');
      print('🔴 [AuthRepository] Tipo: ${e.runtimeType}');

      if (e is AppException) rethrow;

      // Detectar errores de red
      final errorStr = e.toString().toLowerCase();
      if (errorStr.contains('socketexception') ||
          errorStr.contains('connection refused') ||
          errorStr.contains('network') ||
          errorStr.contains('handshake') ||
          errorStr.contains('failed host lookup')) {
        throw NetworkException(
          'No se pudo conectar al servidor. Verifica tu conexión a internet.',
          code: 'network_error',
          originalError: e,
        );
      }

      throw AuthException(
        'Error al iniciar sesión. Intenta nuevamente.',
        code: 'login_error',
        originalError: e,
      );
    }
  }

  /// Send password recovery email
  /// Validates: Requirements 1.3
  Future<void> recoverPassword(String email) async {
    try {
      await _supabase.client.auth.resetPasswordForEmail(email);
    } on supabase.AuthException catch (e) {
      throw AuthException(
        'Password recovery failed: ${e.message}',
        code: 'password_recovery_error',
        originalError: e,
      );
    } catch (e) {
      throw AuthException(
        'Password recovery failed',
        code: 'password_recovery_error',
        originalError: e,
      );
    }
  }

  /// Update user profile in usuarios table
  /// Validates: Requirements 1.4
  Future<User> updateProfile(User user) async {
    try {
      final userData = {
        'nombre': user.nombre,
        'telefono': user.telefono,
        'preferencias': user.preferencias,
        'alergias': user.alergias,
      };

      final updatedRecord = await _supabase.update(
        'usuarios',
        userData,
        filters: {'id': user.id},
      );

      return User.fromJson(updatedRecord);
    } catch (e) {
      if (e is AppException) rethrow;
      throw AuthException(
        'Profile update failed',
        code: 'profile_update_error',
        originalError: e,
      );
    }
  }

  /// Logout user and clear local data
  /// Validates: Requirements 1.5
  Future<void> logout() async {
    try {
      await _supabase.client.auth.signOut();
      // Local data cleanup will be handled by the provider
    } on supabase.AuthException catch (e) {
      throw AuthException(
        'Logout failed: ${e.message}',
        code: 'logout_error',
        originalError: e,
      );
    } catch (e) {
      throw AuthException(
        'Logout failed',
        code: 'logout_error',
        originalError: e,
      );
    }
  }

  /// Stream of authentication state changes
  /// Returns User object when authenticated, null when not
  Stream<User?> get authStateChanges {
    return _supabase.authStateChanges.asyncMap((authState) async {
      final authUser = authState.session?.user;

      if (authUser == null) {
        return null;
      }

      try {
        // Load complete user profile from usuarios table
        final userRecords = await _supabase.select(
          'usuarios',
          filters: {'auth_uuid': authUser.id}, // Buscar por UUID de Auth
          limit: 1,
        );

        if (userRecords.isEmpty) {
          return null;
        }

        return User.fromJson(userRecords.first);
      } catch (e) {
        // If profile loading fails, return null
        return null;
      }
    });
  }

  /// Get current authenticated user
  Future<User?> getCurrentUser() async {
    final authUser = _supabase.currentUser;

    if (authUser == null) {
      return null;
    }

    try {
      final userRecords = await _supabase.select(
        'usuarios',
        filters: {'auth_uuid': authUser.id}, // Buscar por UUID de Auth
        limit: 1,
      );

      if (userRecords.isEmpty) {
        return null;
      }

      return User.fromJson(userRecords.first);
    } catch (e) {
      return null;
    }
  }
}
