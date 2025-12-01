import '../errors/app_exception.dart';

/// Maps exceptions to user-friendly Spanish messages
class ErrorMessages {
  /// Get user-friendly error message in Spanish
  static String getErrorMessage(dynamic error) {
    if (error is AppException) {
      return _getAppExceptionMessage(error);
    }

    // Generic error message
    return 'Ha ocurrido un error inesperado. Por favor, intenta nuevamente.';
  }

  static String _getAppExceptionMessage(AppException exception) {
    // Check for specific error codes first
    if (exception.code != null) {
      final codeMessage = _getMessageByCode(exception.code!);
      if (codeMessage != null) return codeMessage;
    }

    // Check by exception type
    if (exception is NetworkException) {
      return _getNetworkExceptionMessage(exception);
    } else if (exception is AuthException) {
      return _getAuthExceptionMessage(exception);
    } else if (exception is ValidationException) {
      return _getValidationExceptionMessage(exception);
    } else if (exception is DatabaseException) {
      return _getDatabaseExceptionMessage(exception);
    } else if (exception is NotFoundException) {
      return _getNotFoundExceptionMessage(exception);
    } else if (exception is PermissionException) {
      return _getPermissionExceptionMessage(exception);
    }

    // Fallback to exception message or generic message
    return exception.message.isNotEmpty
        ? exception.message
        : 'Ha ocurrido un error. Por favor, intenta nuevamente.';
  }

  static String? _getMessageByCode(String code) {
    final codeMessages = <String, String>{
      // Network errors
      'network_error':
          'No se pudo conectar al servidor. Verifica tu conexión a internet.',
      'timeout': 'La operación tardó demasiado. Por favor, intenta nuevamente.',
      'no_internet':
          'No hay conexión a internet. Por favor, verifica tu conexión.',
      'connection_refused': 'No se pudo conectar al servidor.',
      'connection_failed':
          'No se puede conectar al servidor. Verifica tu conexión a internet y que el servicio esté disponible.',

      // Auth errors
      'auth_error':
          'Error de autenticación. Por favor, inicia sesión nuevamente.',
      'invalid_credentials': 'Email o contraseña incorrectos.',
      'user_not_found': 'No se encontró un usuario con ese email.',
      'email_already_exists': 'Ya existe una cuenta con ese email.',
      'weak_password': 'La contraseña debe tener al menos 6 caracteres.',
      'invalid_email': 'El formato del email no es válido.',
      'session_expired':
          'Tu sesión ha expirado. Por favor, inicia sesión nuevamente.',
      'email_not_confirmed':
          'Tu email no ha sido confirmado. Revisa tu bandeja de entrada.',
      'rate_limit':
          'Demasiados intentos. Espera unos minutos e intenta de nuevo.',
      'login_error': 'Error al iniciar sesión. Verifica tus credenciales.',
      'registration_error': 'Error al registrar. Intenta nuevamente.',
      'profile_not_found': 'No se encontró el perfil de usuario.',

      // Validation errors
      'validation_error': 'Los datos ingresados no son válidos.',
      'required_field': 'Este campo es obligatorio.',
      'invalid_format': 'El formato ingresado no es válido.',
      'invalid_phone': 'El número de teléfono no es válido.',
      'invalid_date': 'La fecha ingresada no es válida.',
      'past_date': 'La fecha no puede ser en el pasado.',
      'invalid_quantity': 'La cantidad debe ser mayor a cero.',

      // Database errors
      'database_error': 'Error al acceder a la base de datos.',
      'duplicate_entry': 'Ya existe un registro con esos datos.',
      'foreign_key_violation': 'No se puede eliminar porque está siendo usado.',

      // Not found errors
      'not_found': 'No se encontró el recurso solicitado.',
      'plato_not_found': 'No se encontró el plato.',
      'reserva_not_found': 'No se encontró la reserva.',
      'pedido_not_found': 'No se encontró el pedido.',

      // Permission errors
      'permission_denied': 'No tienes permisos para realizar esta acción.',
      'unauthorized': 'Debes iniciar sesión para continuar.',
    };

    return codeMessages[code];
  }

  static String _getNetworkExceptionMessage(NetworkException exception) {
    if (exception.message.toLowerCase().contains('timeout')) {
      return 'La operación tardó demasiado. Por favor, intenta nuevamente.';
    }
    if (exception.message.toLowerCase().contains('connection')) {
      return 'No se pudo conectar al servidor. Verifica tu conexión a internet.';
    }
    return 'Error de conexión. Por favor, verifica tu conexión a internet.';
  }

  static String _getAuthExceptionMessage(AuthException exception) {
    final message = exception.message.toLowerCase();

    if (message.contains('invalid') && message.contains('credentials')) {
      return 'Email o contraseña incorrectos.';
    }
    if (message.contains('user') && message.contains('not found')) {
      return 'No se encontró un usuario con ese email.';
    }
    if (message.contains('email') && message.contains('already')) {
      return 'Ya existe una cuenta con ese email.';
    }
    if (message.contains('password') && message.contains('weak')) {
      return 'La contraseña debe tener al menos 6 caracteres.';
    }
    if (message.contains('session') && message.contains('expired')) {
      return 'Tu sesión ha expirado. Por favor, inicia sesión nuevamente.';
    }

    return 'Error de autenticación. Por favor, verifica tus credenciales.';
  }

  static String _getValidationExceptionMessage(ValidationException exception) {
    final message = exception.message.toLowerCase();

    if (message.contains('required')) {
      return 'Por favor, completa todos los campos obligatorios.';
    }
    if (message.contains('email')) {
      return 'El formato del email no es válido.';
    }
    if (message.contains('phone') || message.contains('teléfono')) {
      return 'El número de teléfono no es válido.';
    }
    if (message.contains('date') || message.contains('fecha')) {
      return 'La fecha ingresada no es válida.';
    }
    if (message.contains('quantity') || message.contains('cantidad')) {
      return 'La cantidad debe ser mayor a cero.';
    }

    return 'Los datos ingresados no son válidos. Por favor, verifica la información.';
  }

  static String _getDatabaseExceptionMessage(DatabaseException exception) {
    final message = exception.message.toLowerCase();

    if (message.contains('duplicate') || message.contains('unique')) {
      return 'Ya existe un registro con esos datos.';
    }
    if (message.contains('foreign key') || message.contains('constraint')) {
      return 'No se puede eliminar porque está siendo usado en otros registros.';
    }

    return 'Error al guardar los datos. Por favor, intenta nuevamente.';
  }

  static String _getNotFoundExceptionMessage(NotFoundException exception) {
    final message = exception.message.toLowerCase();

    if (message.contains('plato')) {
      return 'No se encontró el plato solicitado.';
    }
    if (message.contains('reserva')) {
      return 'No se encontró la reserva.';
    }
    if (message.contains('pedido') || message.contains('order')) {
      return 'No se encontró el pedido.';
    }
    if (message.contains('user') || message.contains('usuario')) {
      return 'No se encontró el usuario.';
    }

    return 'No se encontró el recurso solicitado.';
  }

  static String _getPermissionExceptionMessage(PermissionException exception) {
    final message = exception.message.toLowerCase();

    if (message.contains('unauthorized') || message.contains('login')) {
      return 'Debes iniciar sesión para continuar.';
    }

    return 'No tienes permisos para realizar esta acción.';
  }
}
