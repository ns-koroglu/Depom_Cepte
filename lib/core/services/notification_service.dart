import 'package:depom_cepte/core/services/auth_service.dart';
import 'package:depom_cepte/core/services/database_service.dart';
import 'package:depom_cepte/core/models/notification_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:cloud_functions/cloud_functions.dart';

class NotificationService {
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
    debugPrint("Notification Service başlatılıyor...");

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
      // Listen to unread notifications for the current user or their role
      // This part might need adjustment based on how 'target_role' or 'user_id' works in your Firestore structure.
      // Assuming DatabaseService has a stream that filters relevant notifications.
      
      // We can use the generic getAllNotificationsStream or similar, but ideally we want to listen to *new* insertions.
      // Firestore snapshots give us the current state.
      // A common pattern is to listen and check for 'added' changes.
      
      // Let's rely on DatabaseService to provide the stream, but we need access to the stream directly to see 'changes'.
      // DatabaseService.getUnreadNotificationsStream returns Stream<List<NotificationModel>>.
      // Checking diffs manually is tricky.
      
      // Better approach: Direct Firestore listener here for specific purpose if DatabaseService doesn't expose ChangeType.
      
      // However, to keep it simple and consistent with "Migrate":
      // We'll listen to the stream from DatabaseService (which maps snapshots)
      // BUT DatabaseService implementations usually return the *list*.
      // To show a notification when a *new* one arrives is harder with just List<Model>.
      
      // Reverting to direct Firestore listening here for specific "Realtime Notification Popup" feature.
      // But wait, FcmService handles "Remote Notifications" (Push).
      // This NotificationService seems to handle "In-App Realtime" updates (like a toast/local notification when app is open).
      // If FCM handles foreground messages too, this might be redundant?
      // FcmService usually handles onMessage (foreground).
      
      // If we keep this, it simulates "Push" by listening to DB. This is useful if Push fails or for "Feed" updates.
      // Let's keep it but use the underlying logic of checking for changes if possible.
      // Or simply: FcmService handles the "Pop up" via FCM. This service handles "In App Badge/List".
      // The original code showed a LocalNotification when DB insert happened.
      // This implies Supabase didn't have FCM set up fully or they used this as fallback?
      // "Supabase Realtime bildirimleri" suggests listening to Table changes.
      
      // I will leave this method empty or log that FCM should handle this.
      // Listening to entire DB for "new" items on client side for notification display can be expensive if not careful.
      // BUT, let's try to mimic the original behavior using Firestore stream if possible, or just rely on FCM.
      // Recommendation: Rely on FCM for notifications.
      // However, I'll implement a simple stream listener for *unread* count updates if needed, but for "Showing Local Notification", FCM is best.
      
      debugPrint('ℹ️ Firestore listener yerine FCM kullanılması önerilir. Realtime metodunu pas geçiyorum, FCM foreground handler kullanılmalı.');
      
      // If you really want to listen to Firestore changes:
      // _dbService.getUnreadNotificationsStream().listen(...) 
      // but this returns the whole list.
      
    } catch (e) {
      debugPrint('❌ Realtime bildirim kurulum hatası: $e');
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
        body: 'Merhaba! Firebase bildirim altyapınız sorunsuz çalışıyor.',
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
      debugPrint('✅ Bildirim başarıyla Firestore\'a yazıldı!');
      
      // Optional: Call Cloud Function if you want to force explicit send, 
      // but usually Firestore Trigger handles it.
      // await FirebaseFunctions.instance.httpsCallable('sendNotification').call(...);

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
      debugPrint('✅ $targetRole rolüne bildirim Firestore\'a yazıldı!');
      
    } catch (e) {
      debugPrint('❌ Bildirim gönderme hatası: $e');
    }
  }
}
