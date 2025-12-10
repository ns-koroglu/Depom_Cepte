

import 'package:depom_cepte/core/services/auth_service.dart';
import 'package:depom_cepte/core/services/database_service.dart';
import 'package:depom_cepte/core/services/supabase_service.dart';
import 'package:depom_cepte/core/models/notification_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class NotificationService {
  final SupabaseService _supabaseService = SupabaseService.instance;
  final DatabaseService _dbService = DatabaseService();
  final AuthService _authService = AuthService();
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel channel = AndroidNotificationChannel(
    'high_importance_channel',
    'Yüksek Öncelikli Bildirimler',
    description: 'Bu kanal, önemli bildirimler için kullanılır.',
    importance: Importance.high,
    playSound: true,
  );

  Future<void> initNotifications() async {
    debugPrint("Supabase Notification Service başlatılıyor...");

    
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    
    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    debugPrint('✅ Local notifications başlatıldı.');

    
    await _setupRealtimeNotifications();
  }

  Future<void> _setupRealtimeNotifications() async {
    try {
      
      _supabaseService.subscribe(
        table: 'notifications',
        event: 'INSERT',
        callback: (data) async {
          debugPrint('🔔 Yeni bildirim alındı: $data');
          await _handleRealtimeNotification(data);
        },
      );

      debugPrint('✅ Supabase Realtime bildirimleri başlatıldı.');
    } catch (e) {
      debugPrint('❌ Realtime bildirim kurulum hatası: $e');
    }
  }

  Future<void> _handleRealtimeNotification(Map<String, dynamic> data) async {
    try {
      final notification = NotificationModel.fromMap(data, data['id']);

      
      await _showLocalNotification(
        title: notification.title,
        body: notification.body,
        data: notification.data,
      );
    } catch (e) {
      debugPrint('❌ Bildirim işleme hatası: $e');
    }
  }

  Future<void> _showLocalNotification({
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'high_importance_channel',
      'Yüksek Öncelikli Bildirimler',
      channelDescription: 'Bu kanal, önemli bildirimler için kullanılır.',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title,
      body,
      notificationDetails,
      payload: data?.toString(),
    );
  }

  void _onNotificationTapped(NotificationResponse response) {
    debugPrint('🔔 Bildirime tıklandı: ${response.payload}');
    
    
  }

  
  Future<void> sendTestNotification() async {
    try {
      final user = _authService.currentUser;
      if (user == null) {
        debugPrint('❌ Kullanıcı giriş yapmamış.');
        return;
      }

      final notification = NotificationModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: '✅ Test Bildirimi Başarılı!',
        body: 'Merhaba! Supabase bildirim altyapınız sorunsuz çalışıyor.',
        createdAt: DateTime.now(),
        type: 'test',
        data: {
          'type': 'test',
          'click_action': 'FLUTTER_NOTIFICATION_CLICK',
        },
        isRead: false,
      );

      await _dbService.createNotification(notification);
      debugPrint('✅ Test bildirimi başarıyla oluşturuldu!');
    } catch (e) {
      debugPrint('❌ Test bildirimi hatası: $e');
    }
  }

  
  Future<void> sendNotification({
    required String title,
    required String body,
    required String userId,
    Map<String, dynamic>? data,
  }) async {
    try {
      final notificationData = data ?? {};
      notificationData['user_id'] = userId;

      final notification = NotificationModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        body: body,
        createdAt: DateTime.now(),
        data: notificationData,
        isRead: false,
      );

      await _dbService.createNotification(notification);
      debugPrint('✅ Bildirim başarıyla gönderildi!');

      
      final uri = Uri.parse(
          'https:
      try {
        final response = await http.post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'record': notification.toMap()}),
        );
        if (response.statusCode == 200) {
          debugPrint('✅ Push fonksiyonu başarıyla tetiklendi');
        } else {
          debugPrint('❌ Push fonksiyonu hatası: ${response.body}');
        }
      } catch (e) {
        debugPrint('❌ Push fonksiyonu tetikleme hatası: $e');
      }
    } catch (e) {
      debugPrint('❌ Bildirim gönderme hatası: $e');
    }
  }

  
  Future<void> sendNotificationToRole({
    required String title,
    required String body,
    required String targetRole,
    Map<String, dynamic>? data,
    String? type,
  }) async {
    try {
      final notificationData = data ?? {};
      notificationData['target_role'] = targetRole;

      final notification = NotificationModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        body: body,
        createdAt: DateTime.now(),
        data: notificationData,
        isRead: false,
        type: type,
      );

      await _dbService.createNotificationForRole(notification, targetRole);
      debugPrint('✅ $targetRole rolüne bildirim gönderildi!');

      
      final uri = Uri.parse(
          'https:
      try {
        final response = await http.post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'record': {
              'target_role': targetRole,
              'title': title,
              'body': body,
              'data': notificationData,
              'type': type,
            }
          }),
        );
        if (response.statusCode == 200) {
          debugPrint('✅ Push fonksiyonu başarıyla tetiklendi');
        } else {
          debugPrint('❌ Push fonksiyonu hatası: ${response.body}');
        }
      } catch (e) {
        debugPrint('❌ Push fonksiyonu tetikleme hatası: $e');
      }
    } catch (e) {
      debugPrint('❌ Bildirim gönderme hatası: $e');
    }
  }
}
