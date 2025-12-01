// TODO: Implementar cuando se configure Firebase (Tarea 10)
// import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// Service for managing push notifications
/// NOTA: Firebase está deshabilitado temporalmente hasta que se configure
/// Este servicio se implementará completamente en la Tarea 10
class NotificationService {
  // final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  /// Initialize notification service
  Future<void> initialize() async {
    debugPrint(
      'NotificationService: Firebase no configurado, omitiendo inicialización',
    );
    // TODO: Descomentar cuando Firebase esté configurado (Tarea 10)

    /* 
    // Request permission
    NotificationSettings settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      // Get FCM token
      String? token = await _fcm.getToken();
      debugPrint('FCM Token: $token');

      // Listen to token refresh
      _fcm.onTokenRefresh.listen((newToken) {
        debugPrint('FCM Token refreshed: $newToken');
        // TODO: Send token to backend
      });

      // Handle foreground messages
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

      // Handle background messages
      FirebaseMessaging.onMessageOpenedApp.listen(_handleBackgroundMessage);
    }
    */
  }

  /* 
  void _handleForegroundMessage(RemoteMessage message) {
    debugPrint('Foreground message: ${message.notification?.title}');
    // TODO: Show local notification
  }

  void _handleBackgroundMessage(RemoteMessage message) {
    debugPrint('Background message opened: ${message.notification?.title}');
    // TODO: Handle navigation
  }

  /// Get FCM token
  Future<String?> getToken() async {
    return await _fcm.getToken();
  }

  /// Subscribe to topic
  Future<void> subscribeToTopic(String topic) async {
    await _fcm.subscribeToTopic(topic);
  }

  /// Unsubscribe from topic
  Future<void> unsubscribeFromTopic(String topic) async {
    await _fcm.unsubscribeFromTopic(topic);
  }
  */
}
