

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FcmService {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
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
    
    await _firebaseMessaging.requestPermission();

    
    final fcmToken = await _firebaseMessaging.getToken();
    debugPrint("---------- FCM Token -----------");
    debugPrint(fcmToken);
    debugPrint("--------------------------------");

    
    if (fcmToken != null) {
      await _saveTokenToSupabase(fcmToken);
    }

    
    _firebaseMessaging.onTokenRefresh.listen(_saveTokenToSupabase);

    
    await _initializeLocalNotifications();
    setupInteractedMessageHandler();
    setupForegroundMessageHandler();
  }

  Future<void> _saveTokenToSupabase(String token) async {
    final supabase = Supabase.instance.client;
    
    final userId = supabase.auth.currentUser?.id;

    if (userId == null) {
      debugPrint("Kullanıcı giriş yapmadığı için FCM token kaydedilemedi.");
      return;
    }

    try {
      
      
      await supabase.from('user_devices').upsert({
        'user_id': userId,
        'fcm_token': token,
        'last_used': DateTime.now().toIso8601String(),
      });
      debugPrint("FCM token başarıyla Supabase'e kaydedildi.");
    } catch (e) {
      debugPrint("Supabase'e FCM token kaydederken hata oluştu: $e");
    }
  }

  Future<void> _initializeLocalNotifications() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    const initSettings =
        InitializationSettings(android: androidInit, iOS: iosInit);
    await _localNotifications.initialize(initSettings);
  }

  void setupInteractedMessageHandler() {
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessage);
  }

  void _handleMessage(RemoteMessage message) {
    debugPrint('Bildirime tıklandı! Data: ${message.data}');
  }

  void setupForegroundMessageHandler() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint(
          'Uygulama açıkken bildirim alındı: ${message.notification?.title}');
      _showLocalNotification(
        title: message.notification?.title ?? 'Bildirim',
        body: message.notification?.body ?? '',
        data: message.data,
      );
    });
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
}
