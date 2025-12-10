

import 'package:depom_cepte/core/models/notification_model.dart';
import 'package:depom_cepte/core/services/database_service.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen>
    with WidgetsBindingObserver {
  final DatabaseService _dbService = DatabaseService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _markAllAsRead();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _markAllAsRead();
    }
  }

  
  void _markAllAsRead() async {
    final snapshot = await _dbService.getUnreadNotificationsStream().first;
    final unreadIds = snapshot.map((notification) => notification.id).toList();
    if (unreadIds.isNotEmpty) {
      await _dbService.markNotificationsAsRead(unreadIds);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bildirimler'),
      ),
      body: StreamBuilder<List<NotificationModel>>(
        stream: _dbService.getAllNotificationsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Hiç bildiriminiz yok.'));
          }

          final notifications = snapshot.data!;

          return ListView.builder(
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final notification = notifications[index];
              return ListTile(
                leading: Icon(
                  Icons.warning_amber_rounded,
                  color:
                      notification.isRead ? Colors.grey : Colors.orangeAccent,
                ),
                title: Text(
                  notification.title,
                  style: TextStyle(
                      fontWeight: notification.isRead
                          ? FontWeight.normal
                          : FontWeight.bold),
                ),
                subtitle: Text(notification.body),
                trailing: Text(
                    DateFormat('dd/MM\nHH:mm').format(notification.createdAt)),
              );
            },
          );
        },
      ),
    );
  }
}
