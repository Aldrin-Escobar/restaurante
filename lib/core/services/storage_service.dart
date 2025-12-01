import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Service for managing local storage
class StorageService {
  late final SharedPreferences _prefs;

  // Box names for Hive
  static const String platosBoxName = 'platos_cache';
  static const String promocionesBoxName = 'promociones_cache';
  static const String menuDiaBoxName = 'menu_dia_cache';
  static const String categoriasBoxName = 'categorias_cache';

  // Keys for SharedPreferences
  static const String userIdKey = 'user_id';
  static const String userRoleKey = 'user_role';
  static const String notificationPrefsKey = 'notification_prefs';
  static const String lastSyncKey = 'last_sync';
  static const String offlineModeKey = 'offline_mode';
  static const String platosLastSyncKey = 'platos_last_sync';
  static const String promocionesLastSyncKey = 'promociones_last_sync';
  static const String menuDiaLastSyncKey = 'menu_dia_last_sync';
  static const String categoriasLastSyncKey = 'categorias_last_sync';

  // Cache expiration time in hours
  static const int cacheExpirationHours = 1;

  /// Initialize storage services
  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
    await Hive.initFlutter();
  }

  // SharedPreferences methods

  Future<bool> setString(String key, String value) async {
    return await _prefs.setString(key, value);
  }

  String? getString(String key) {
    return _prefs.getString(key);
  }

  Future<bool> setBool(String key, bool value) async {
    return await _prefs.setBool(key, value);
  }

  bool? getBool(String key) {
    return _prefs.getBool(key);
  }

  Future<bool> setInt(String key, int value) async {
    return await _prefs.setInt(key, value);
  }

  int? getInt(String key) {
    return _prefs.getInt(key);
  }

  Future<bool> setDouble(String key, double value) async {
    return await _prefs.setDouble(key, value);
  }

  double? getDouble(String key) {
    return _prefs.getDouble(key);
  }

  Future<bool> setStringList(String key, List<String> value) async {
    return await _prefs.setStringList(key, value);
  }

  List<String>? getStringList(String key) {
    return _prefs.getStringList(key);
  }

  Future<bool> remove(String key) async {
    return await _prefs.remove(key);
  }

  Future<bool> clear() async {
    return await _prefs.clear();
  }

  bool containsKey(String key) {
    return _prefs.containsKey(key);
  }

  // User session methods

  Future<void> saveUserId(int userId) async {
    await setInt(userIdKey, userId);
  }

  int? getUserId() {
    return getInt(userIdKey);
  }

  Future<void> saveUserRole(String role) async {
    await setString(userRoleKey, role);
  }

  String? getUserRole() {
    return getString(userRoleKey);
  }

  Future<void> clearUserSession() async {
    await remove(userIdKey);
    await remove(userRoleKey);
  }

  // Notification preferences

  Future<void> saveNotificationPreferences(Map<String, bool> prefs) async {
    await setString(notificationPrefsKey, jsonEncode(prefs));
  }

  Map<String, bool>? getNotificationPreferences() {
    final prefsString = getString(notificationPrefsKey);
    if (prefsString == null) return null;

    try {
      final decoded = jsonDecode(prefsString) as Map<String, dynamic>;
      return decoded.map((key, value) => MapEntry(key, value as bool));
    } catch (e) {
      return null;
    }
  }

  // Sync tracking

  Future<void> updateLastSync() async {
    await setString(lastSyncKey, DateTime.now().toIso8601String());
  }

  DateTime? getLastSync() {
    final syncString = getString(lastSyncKey);
    if (syncString == null) return null;

    try {
      return DateTime.parse(syncString);
    } catch (e) {
      return null;
    }
  }

  // Offline mode

  Future<void> setOfflineMode(bool isOffline) async {
    await setBool(offlineModeKey, isOffline);
  }

  bool isOfflineMode() {
    return getBool(offlineModeKey) ?? false;
  }

  // Hive cache methods

  Future<Box<dynamic>> openBox(String name) async {
    if (Hive.isBoxOpen(name)) {
      return Hive.box(name);
    }
    return await Hive.openBox(name);
  }

  Future<void> closeBox(String name) async {
    if (Hive.isBoxOpen(name)) {
      await Hive.box(name).close();
    }
  }

  Future<void> deleteBox(String name) async {
    if (Hive.isBoxOpen(name)) {
      await Hive.box(name).close();
    }
    await Hive.deleteBoxFromDisk(name);
  }

  // Cache platos

  Future<void> cachePlatos(List<Map<String, dynamic>> platos) async {
    final box = await openBox(platosBoxName);
    await box.clear();

    for (var i = 0; i < platos.length; i++) {
      await box.put(i, jsonEncode(platos[i]));
    }

    await setString(platosLastSyncKey, DateTime.now().toIso8601String());
    await updateLastSync();
  }

  Future<List<Map<String, dynamic>>?> getCachedPlatos() async {
    try {
      final box = await openBox(platosBoxName);
      if (box.isEmpty) return null;

      final platos = <Map<String, dynamic>>[];
      for (var i = 0; i < box.length; i++) {
        final platoJson = box.get(i) as String?;
        if (platoJson != null) {
          platos.add(jsonDecode(platoJson) as Map<String, dynamic>);
        }
      }

      return platos.isEmpty ? null : platos;
    } catch (e) {
      return null;
    }
  }

  bool isPlatosCacheStale() {
    return _isCacheStale(platosLastSyncKey);
  }

  // Cache promociones

  Future<void> cachePromociones(List<Map<String, dynamic>> promociones) async {
    final box = await openBox(promocionesBoxName);
    await box.clear();

    for (var i = 0; i < promociones.length; i++) {
      await box.put(i, jsonEncode(promociones[i]));
    }

    await setString(promocionesLastSyncKey, DateTime.now().toIso8601String());
    await updateLastSync();
  }

  Future<List<Map<String, dynamic>>?> getCachedPromociones() async {
    try {
      final box = await openBox(promocionesBoxName);
      if (box.isEmpty) return null;

      final promociones = <Map<String, dynamic>>[];
      for (var i = 0; i < box.length; i++) {
        final promoJson = box.get(i) as String?;
        if (promoJson != null) {
          promociones.add(jsonDecode(promoJson) as Map<String, dynamic>);
        }
      }

      return promociones.isEmpty ? null : promociones;
    } catch (e) {
      return null;
    }
  }

  bool isPromocionesCacheStale() {
    return _isCacheStale(promocionesLastSyncKey);
  }

  // Cache menu del día

  Future<void> cacheMenuDia(List<Map<String, dynamic>> menuItems) async {
    final box = await openBox(menuDiaBoxName);
    await box.clear();

    for (var i = 0; i < menuItems.length; i++) {
      await box.put(i, jsonEncode(menuItems[i]));
    }

    await setString(menuDiaLastSyncKey, DateTime.now().toIso8601String());
    await updateLastSync();
  }

  Future<List<Map<String, dynamic>>?> getCachedMenuDia() async {
    try {
      final box = await openBox(menuDiaBoxName);
      if (box.isEmpty) return null;

      final menuItems = <Map<String, dynamic>>[];
      for (var i = 0; i < box.length; i++) {
        final itemJson = box.get(i) as String?;
        if (itemJson != null) {
          menuItems.add(jsonDecode(itemJson) as Map<String, dynamic>);
        }
      }

      return menuItems.isEmpty ? null : menuItems;
    } catch (e) {
      return null;
    }
  }

  bool isMenuDiaCacheStale() {
    return _isCacheStale(menuDiaLastSyncKey);
  }

  // Cache categorias

  Future<void> cacheCategorias(List<Map<String, dynamic>> categorias) async {
    final box = await openBox(categoriasBoxName);
    await box.clear();

    for (var i = 0; i < categorias.length; i++) {
      await box.put(i, jsonEncode(categorias[i]));
    }

    await setString(categoriasLastSyncKey, DateTime.now().toIso8601String());
    await updateLastSync();
  }

  Future<List<Map<String, dynamic>>?> getCachedCategorias() async {
    try {
      final box = await openBox(categoriasBoxName);
      if (box.isEmpty) return null;

      final categorias = <Map<String, dynamic>>[];
      for (var i = 0; i < box.length; i++) {
        final catJson = box.get(i) as String?;
        if (catJson != null) {
          categorias.add(jsonDecode(catJson) as Map<String, dynamic>);
        }
      }

      return categorias.isEmpty ? null : categorias;
    } catch (e) {
      return null;
    }
  }

  bool isCategoriasCacheStale() {
    return _isCacheStale(categoriasLastSyncKey);
  }

  // Clear all cache

  Future<void> clearAllCache() async {
    await deleteBox(platosBoxName);
    await deleteBox(promocionesBoxName);
    await deleteBox(menuDiaBoxName);
    await deleteBox(categoriasBoxName);
    await remove(lastSyncKey);
    await remove(platosLastSyncKey);
    await remove(promocionesLastSyncKey);
    await remove(menuDiaLastSyncKey);
    await remove(categoriasLastSyncKey);
  }

  // Check if cache is stale (older than configured expiration time)

  bool isCacheStale() {
    final lastSync = getLastSync();
    if (lastSync == null) return true;

    final now = DateTime.now();
    final difference = now.difference(lastSync);

    return difference.inHours >= cacheExpirationHours;
  }

  // Helper method to check if specific cache is stale
  bool _isCacheStale(String cacheKey) {
    final lastSyncString = getString(cacheKey);
    if (lastSyncString == null) return true;

    try {
      final lastSync = DateTime.parse(lastSyncString);
      final now = DateTime.now();
      final difference = now.difference(lastSync);

      return difference.inHours >= cacheExpirationHours;
    } catch (e) {
      return true;
    }
  }

  // Get cache timestamp for display
  DateTime? getCacheTimestamp(String cacheType) {
    String? key;
    switch (cacheType) {
      case 'platos':
        key = platosLastSyncKey;
        break;
      case 'promociones':
        key = promocionesLastSyncKey;
        break;
      case 'menu_dia':
        key = menuDiaLastSyncKey;
        break;
      case 'categorias':
        key = categoriasLastSyncKey;
        break;
      default:
        return null;
    }

    final timestampString = getString(key);
    if (timestampString == null) return null;

    try {
      return DateTime.parse(timestampString);
    } catch (e) {
      return null;
    }
  }
}
