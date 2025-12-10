

import 'dart:async';
import 'package:depom_cepte/core/services/database_service.dart';

import 'package:flutter/widgets.dart';



class NotificationProvider with ChangeNotifier, WidgetsBindingObserver {
  final DatabaseService _dbService = DatabaseService();
  StreamSubscription? _subscription;

  Map<String, int> _unreadCounts = {};
  Map<String, int> get unreadCounts => _unreadCounts;

  bool _isClearingNotifications = false;

  NotificationProvider() {
    
    WidgetsBinding.instance.addObserver(this);
    _listenToNotifications();
  }

  
  
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      
      
      
      debugPrint("App resumed. Refreshing notification stream.");
      _subscription?.cancel(); 
      _listenToNotifications(); 
    }
  }

  void _listenToNotifications() {
    _subscription =
        _dbService.getUnreadNotificationsStream().listen((notifications) {
      if (_isClearingNotifications) {
        return;
      }

      final newCounts = <String, int>{};
      for (var notification in notifications) {
        if (notification.targetRole != null) {
          newCounts[notification.targetRole!] =
              (newCounts[notification.targetRole!] ?? 0) + 1;
        }
      }

      
      if (!mapEquals(_unreadCounts, newCounts)) {
        _unreadCounts = newCounts;
        notifyListeners();
      }
    });
  }

  int getCountForRole(String role) {
    return _unreadCounts[role] ?? 0;
  }

  Future<void> markNotificationsAsRead(String role) async {
    if ((_unreadCounts[role] ?? 0) == 0) {
      return;
    }

    try {
      final allUnread = await _dbService.getUnreadNotificationsStream().first;
      final visibleUnreadIds = allUnread
          .where((n) => n.targetRole == role)
          .map((n) => n.id)
          .toList();

      if (visibleUnreadIds.isNotEmpty) {
        _unreadCounts[role] = 0;
        notifyListeners();

        _isClearingNotifications = true;

        await _dbService.markNotificationsAsRead(visibleUnreadIds);

        Future.delayed(const Duration(seconds: 2), () {
          _isClearingNotifications = false;
        });
      }
    } catch (e) {
      debugPrint("Bildirimler okundu olarak işaretlenirken hata: $e");
      _isClearingNotifications = false;
    }
  }

  @override
  void dispose() {
    
    WidgetsBinding.instance.removeObserver(this);
    _subscription?.cancel();
    super.dispose();
  }

  
  
  bool mapEquals<T, U>(Map<T, U> map1, Map<T, U> map2) {
    if (map1.length != map2.length) return false;
    for (final key in map1.keys) {
      if (!map2.containsKey(key) || map1[key] != map2[key]) {
        return false;
      }
    }
    return true;
  }
}
