import 'dart:async';
import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../errors/app_exception.dart' as app_errors;

/// Service for managing Supabase client and operations
class SupabaseService {
  late final SupabaseClient _client;
  final Map<String, RealtimeChannel> _subscriptions = {};

  SupabaseClient get client => _client;

  /// Initialize Supabase with environment variables
  Future<void> initialize(String url, String anonKey) async {
    try {
      await Supabase.initialize(url: url, anonKey: anonKey);
      _client = Supabase.instance.client;
    } catch (e) {
      throw app_errors.NetworkException(
        'Failed to initialize Supabase',
        originalError: e,
      );
    }
  }

  /// Execute a query with error handling
  Future<T> executeQuery<T>(Future<T> Function() query) async {
    try {
      return await query();
    } on AuthException catch (e) {
      throw app_errors.AuthException(
        e.message,
        code: 'auth_error',
        originalError: e,
      );
    } on PostgrestException catch (e) {
      throw app_errors.DatabaseException(
        e.message,
        code: e.code,
        originalError: e,
      );
    } on StorageException catch (e) {
      throw app_errors.DatabaseException(
        e.message,
        code: 'storage_error',
        originalError: e,
      );
    } catch (e) {
      throw app_errors.NetworkException(
        'Database operation failed',
        originalError: e,
      );
    }
  }

  // Query Helpers

  /// Select data from a table with error handling
  Future<List<Map<String, dynamic>>> select(
    String table, {
    String? columns,
    Map<String, dynamic>? filters,
    String? orderBy,
    bool ascending = true,
    int? limit,
  }) async {
    return executeQuery(() async {
      dynamic query = _client.from(table).select(columns ?? '*');

      // Apply filters
      if (filters != null) {
        filters.forEach((key, value) {
          query = query.eq(key, value);
        });
      }

      // Apply ordering
      if (orderBy != null) {
        query = query.order(orderBy, ascending: ascending);
      }

      // Apply limit
      if (limit != null) {
        query = query.limit(limit);
      }

      final response = await query;
      return List<Map<String, dynamic>>.from(response);
    });
  }

  /// Insert data into a table with error handling
  Future<Map<String, dynamic>> insert(
    String table,
    Map<String, dynamic> data,
  ) async {
    return executeQuery(() async {
      final response = await _client.from(table).insert(data).select().single();
      return response;
    });
  }

  /// Update data in a table with error handling
  Future<Map<String, dynamic>> update(
    String table,
    Map<String, dynamic> data, {
    required Map<String, dynamic> filters,
  }) async {
    return executeQuery(() async {
      var query = _client.from(table).update(data);

      // Apply filters
      filters.forEach((key, value) {
        query = query.eq(key, value);
      });

      final response = await query.select().single();
      return response;
    });
  }

  /// Delete data from a table with error handling
  Future<void> delete(
    String table, {
    required Map<String, dynamic> filters,
  }) async {
    return executeQuery(() async {
      var query = _client.from(table).delete();

      // Apply filters
      filters.forEach((key, value) {
        query = query.eq(key, value);
      });

      await query;
    });
  }

  /// Execute a custom query with error handling
  Future<List<Map<String, dynamic>>> customQuery(
    String table,
    PostgrestFilterBuilder Function(PostgrestFilterBuilder) queryBuilder,
  ) async {
    return executeQuery(() async {
      final query = _client.from(table).select();
      final response = await queryBuilder(query);
      return List<Map<String, dynamic>>.from(response);
    });
  }

  // Realtime Subscriptions

  /// Subscribe to table changes with error handling
  RealtimeChannel subscribeToTable(
    String table, {
    required String channelName,
    RealtimeChannelConfig? config,
    void Function(PostgresChangePayload)? onInsert,
    void Function(PostgresChangePayload)? onUpdate,
    void Function(PostgresChangePayload)? onDelete,
  }) {
    // Remove existing subscription if it exists
    unsubscribe(channelName);

    final channel = config != null
        ? _client.channel(channelName, opts: config)
        : _client.channel(channelName);

    // Setup event listeners
    if (onInsert != null) {
      channel.onPostgresChanges(
        event: PostgresChangeEvent.insert,
        schema: 'public',
        table: table,
        callback: onInsert,
      );
    }

    if (onUpdate != null) {
      channel.onPostgresChanges(
        event: PostgresChangeEvent.update,
        schema: 'public',
        table: table,
        callback: onUpdate,
      );
    }

    if (onDelete != null) {
      channel.onPostgresChanges(
        event: PostgresChangeEvent.delete,
        schema: 'public',
        table: table,
        callback: onDelete,
      );
    }

    // Subscribe to the channel
    channel.subscribe();

    // Store the subscription
    _subscriptions[channelName] = channel;

    return channel;
  }

  /// Unsubscribe from a channel
  Future<void> unsubscribe(String channelName) async {
    final channel = _subscriptions[channelName];
    if (channel != null) {
      await _client.removeChannel(channel);
      _subscriptions.remove(channelName);
    }
  }

  /// Unsubscribe from all channels
  Future<void> unsubscribeAll() async {
    for (final channel in _subscriptions.values) {
      await _client.removeChannel(channel);
    }
    _subscriptions.clear();
  }

  // Auth Helpers

  /// Get current user
  User? get currentUser => _client.auth.currentUser;

  /// Auth state changes stream
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  /// Check if user is authenticated
  bool get isAuthenticated => currentUser != null;

  // Storage Helpers

  /// Upload file to storage
  Future<String> uploadFile(
    String bucket,
    String path,
    Uint8List fileBytes, {
    Map<String, String>? metadata,
  }) async {
    return executeQuery(() async {
      await _client.storage
          .from(bucket)
          .uploadBinary(
            path,
            fileBytes,
            fileOptions: FileOptions(
              upsert: true,
              contentType: metadata?['contentType'],
            ),
          );

      return _client.storage.from(bucket).getPublicUrl(path);
    });
  }

  /// Delete file from storage
  Future<void> deleteFile(String bucket, String path) async {
    return executeQuery(() async {
      await _client.storage.from(bucket).remove([path]);
    });
  }

  /// Get public URL for a file
  String getPublicUrl(String bucket, String path) {
    return _client.storage.from(bucket).getPublicUrl(path);
  }

  /// Dispose resources
  Future<void> dispose() async {
    await unsubscribeAll();
  }
}
