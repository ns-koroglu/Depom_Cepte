

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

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
    if (Firebase.apps.isEmpty) {
      debugPrint("Firebase başlatılamadı, bildirimler devre dışı.");
      return;
    }

    try {
      await _firebaseMessaging.requestPermission();
    } catch (e) {
      debugPrint("Bildirim izni istenirken hata: $e");
      return;
    }

    
    final fcmToken = await _firebaseMessaging.getToken();
    debugPrint("---------- FCM Token -----------");
    debugPrint(fcmToken);
    debugPrint("--------------------------------");

    
    if (fcmToken != null) {
      await _saveTokenToFirestore(fcmToken);
    }

    
    _firebaseMessaging.onTokenRefresh.listen(_saveTokenToFirestore);

    
    await _initializeLocalNotifications();
    setupInteractedMessageHandler();
    setupForegroundMessageHandler();
  }


  Future<void> _saveTokenToFirestore(String token) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      debugPrint("Kullanıcı giriş yapmadığı için FCM token kaydedilemedi.");
      return;
    }

    try {
      await FirebaseFirestore.instance.collection('user_devices').doc(user.uid).set({
        'user_id': user.uid,
        'fcm_token': token,
        'last_used': FieldValue.serverTimestamp(),
        'platform': defaultTargetPlatform.toString(),
      }, SetOptions(merge: true));
      debugPrint("FCM token başarıyla Firestore'a kaydedildi.");
    } catch (e) {
      debugPrint("Firestore'a FCM token kaydederken hata oluştu: $e");
    }
  }

  Future<void> _initializeLocalNotifications() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    const initSettings =
        InitializationSettings(android: androidInit, iOS: iosInit);
    try {
      await _localNotifications.initialize(initSettings);
    } catch (e) {
      debugPrint("Yerel bildirimler başlatılırken hata: $e");
    }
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
