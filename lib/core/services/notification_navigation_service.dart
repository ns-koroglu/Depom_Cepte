

import 'package:depom_cepte/core/services/database_service.dart';
import 'package:depom_cepte/features/requisitions/screens/pending_requisitions_screen.dart';
import 'package:flutter/material.dart';

class NotificationNavigationService {
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  Future<void> handleNotificationTap(Map<String, dynamic> data) async {
    final String? type = data['type'];
    final String? notificationId = data['id'];

    debugPrint("Bildirim tıklandı: Tip -> $type, ID -> $notificationId");

    if (notificationId != null) {
      await DatabaseService().markNotificationsAsRead([notificationId]);
      debugPrint("Bildirim ($notificationId) okundu olarak işaretlendi.");
    }

    final currentState = navigatorKey.currentState;
    if (currentState == null) return;

    switch (type) {
      case 'requisition_request':
        currentState.push(
          MaterialPageRoute(
            builder: (context) => const PendingRequisitionsScreen(),
          ),
        );
        break;
      default:
        debugPrint("İşlenecek bir bildirim yönlendirmesi bulunamadı: $type");
        break;
    }
  }
}
