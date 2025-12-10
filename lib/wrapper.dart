

import 'dart:async';
import 'package:depom_cepte/core/services/fcm_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:depom_cepte/core/models/user_model.dart';
import 'package:depom_cepte/core/providers/user_provider.dart';
import 'package:depom_cepte/features/authentication/screens/change_password_screen.dart';
import 'package:depom_cepte/features/authentication/screens/login_screen.dart';
import 'package:depom_cepte/features/dashboard/screens/admin_shell.dart';
import 'package:depom_cepte/features/dashboard/screens/counter_staff_dashboard.dart';
import 'package:depom_cepte/features/dashboard/screens/warehouse_staff_dashboard.dart';
import 'package:depom_cepte/features/home/screens/dashboard_screen.dart';
import 'package:depom_cepte/widgets/loading_widget.dart';

class Wrapper extends StatefulWidget {
  const Wrapper({super.key});

  @override
  State<Wrapper> createState() => _WrapperState();
}

class _WrapperState extends State<Wrapper> {
  final FcmService _fcmService = FcmService();
  late final StreamSubscription<AuthState> _authSubscription;

  @override
  void initState() {
    super.initState();

    _authSubscription =
        Supabase.instance.client.auth.onAuthStateChange.listen((data) {
          final user = data.session?.user;
          if (mounted) {
            final userProvider = context.read<UserProvider>();
            if (user != null) {
              
              _fcmService.initNotifications();
              _fcmService.setupForegroundMessageHandler();
              userProvider.loadUser(user);
            } else {
              userProvider.clearUser();
            }
          }
        });
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authUser = context.watch<User?>();
    final userProvider = context.watch<UserProvider>();
    final userModel = userProvider.user;

    if (authUser == null) {
      return const LoginScreen();
    }

    if (userModel == null) {
      return const Scaffold(
        body: LoadingWidget(message: 'Profiliniz yükleniyor...'),
      );
    }

    if (userModel.mustChangePassword == true) {
      return const ChangePasswordScreen();
    }

    
    
    
    
    

    switch (userModel.role) {
      case UserRole.admin:
      
        return kIsWeb ? const AdminShell() : const DashboardScreen();
      case UserRole.depo:
        return const WarehouseStaffDashboard();
      case UserRole.tezgah:
        return const CounterStaffDashboard();
    }
  }
}