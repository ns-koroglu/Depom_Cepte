

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static SupabaseService? _instance;
  static SupabaseService get instance => _instance ??= SupabaseService._();

  SupabaseService._();

  SupabaseClient get client => Supabase.instance.client;

  
  User? get currentUser => client.auth.currentUser;

  get supabaseClient => null;

  
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    Map<String, dynamic>? metadata,
  }) async {
    return await client.auth.signUp(
      email: email,
      password: password,
      data: metadata,
    );
  }

  Future<AuthResponse> signInWithPassword({
    required String email,
    required String password,
  }) async {
    return await client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() async {
    await client.auth.signOut();
  }

  
  Future<List<Map<String, dynamic>>> select({
    required String table,
    String? columns,
    String? filter,
    Map<String, dynamic>? params,
  }) async {
    try {
      var query = client.from(table).select(columns ?? '*');

      if (filter != null && params != null) {
        query = query.eq(filter, params[filter]);
      }

      final result = await query;
      return List<Map<String, dynamic>>.from(result);
    } catch (e) {
      debugPrint('Supabase select hatası - Table: $table, Error: $e');
      if (e.toString().contains('stack depth limit exceeded')) {
        throw Exception(
            'Veritabanı sorgusu çok karmaşık. Lütfen daha basit bir sorgu deneyin.');
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> selectSingle({
    required String table,
    String? columns,
    String? filter,
    dynamic value,
  }) async {
    try {
      var query = client.from(table).select(columns ?? '*');

      if (filter != null) {
        query = query.eq(filter, value);
      }

      final results = await query;
      return results.isNotEmpty ? results.first : null;
    } catch (e) {
      debugPrint(
          'Supabase selectSingle hatası - Table: $table, Filter: $filter, Value: $value, Error: $e');
      if (e.toString().contains('stack depth limit exceeded')) {
        throw Exception(
            'Veritabanı sorgusu çok karmaşık. Lütfen işlemi tekrar deneyin.');
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> insert({
    required String table,
    required Map<String, dynamic> data,
  }) async {
    try {
      final cleanData = <String, dynamic>{};
      data.forEach((key, value) {
        if (value != null) {
          cleanData[key] = value;
        }
      });

      debugPrint(
          'Supabase insert - Table: $table, Data keys: ${cleanData.keys.toList()}');

      final result =
          await client.from(table).insert(cleanData).select().single();
      return result;
    } catch (e) {
      debugPrint('Supabase insert hatası - Table: $table, Error: $e');
      if (e.toString().contains('stack depth limit exceeded')) {
        throw Exception(
            'Şube oluşturma işlemi çok karmaşık. Lütfen şube adını kısaltın ve tekrar deneyin.');
      }
      if (e.toString().contains('duplicate key')) {
        throw Exception(
            'Bu şube adı zaten kullanılıyor. Lütfen farklı bir ad seçin.');
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> update({
    required String table,
    required Map<String, dynamic> data,
    required String filter,
    required dynamic value,
  }) async {
    try {
      final result =
          await client.from(table).update(data).eq(filter, value).select();

      
      if (result.isEmpty) {
        debugPrint(
            'Supabase update: Güncellenecek kayıt bulunamadı - Table: $table, Filter: $filter, Value: $value');
        return null;
      }

      return result.first;
    } catch (e) {
      debugPrint('Supabase update hatası - Table: $table, Error: $e');
      rethrow;
    }
  }

  Future<void> delete({
    required String table,
    required String filter,
    required dynamic value,
  }) async {
    try {
      await client.from(table).delete().eq(filter, value);
    } catch (e) {
      debugPrint('Supabase delete hatası - Table: $table, Error: $e');
      rethrow;
    }
  }

  
  RealtimeChannel subscribe({
    required String table,
    required String event,
    required Function(Map<String, dynamic>) callback,
  }) {
    return client
        .channel('public:$table')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: table,
          callback: (payload) {
            callback(payload.newRecord);
          },
        )
        .subscribe();
  }
}
