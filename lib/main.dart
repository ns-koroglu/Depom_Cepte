

import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:depom_cepte/core/services/fcm_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:depom_cepte/core/models/category_model.dart';
import 'package:depom_cepte/core/models/notification_model.dart';
import 'package:depom_cepte/core/models/product_model.dart';
import 'package:depom_cepte/core/models/requisition_model.dart';
import 'package:depom_cepte/core/models/transaction_model.dart';
import 'package:depom_cepte/core/models/user_model.dart';
import 'package:depom_cepte/core/models/warehouse_model.dart';
import 'package:depom_cepte/core/providers/notification_provider.dart';
import 'package:depom_cepte/core/providers/theme_provider.dart';
import 'package:depom_cepte/core/providers/user_provider.dart';
import 'package:depom_cepte/core/repositories/stock_repository.dart';
import 'package:depom_cepte/core/services/analytics_service.dart';
import 'package:depom_cepte/core/services/auth_service.dart';
import 'package:depom_cepte/core/services/notification_navigation_service.dart';
import 'package:depom_cepte/core/theme/app_theme.dart';
import 'package:depom_cepte/firebase_options.dart';
import 'package:depom_cepte/wrapper.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('tr_TR', null);

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint("Firebase başlatılamadı: $e");
    // Firebase olmadan devam et
  }
  await Hive.initFlutter();
  Hive.registerAdapter(UserModelAdapter());
  Hive.registerAdapter(ProductModelAdapter());
  Hive.registerAdapter(CategoryModelAdapter());
  Hive.registerAdapter(WarehouseModelAdapter());
  Hive.registerAdapter(TransactionModelAdapter());
  Hive.registerAdapter(RequisitionModelAdapter());
  Hive.registerAdapter(NotificationModelAdapter());

  await Hive.openBox<UserModel>('userBox');
  await Hive.openBox<ProductModel>('products');
  await Hive.openBox<CategoryModel>('categories');
  await Hive.openBox<WarehouseModel>('warehouses');
  await Hive.openBox<TransactionModel>('transactions');
  await Hive.openBox<RequisitionModel>('requisitions');
  await Hive.openBox<NotificationModel>('notifications');

  runApp(const MyApp());

  _listenForAuthChanges();
}

void _listenForAuthChanges() {
  if (Firebase.apps.isNotEmpty) {
    FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        debugPrint("Kullanıcı doğrulandı, bildirimler başlatılıyor...");
        FcmService().initNotifications();
      } else {
        debugPrint("Kullanıcı oturumu kapattı.");
      }
    });
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    
    final stockRepository = StockRepository();

    final analyticsService = AnalyticsService();
    final notificationNavigationService = NotificationNavigationService();

    return MultiProvider(
      providers: [
        Provider<AuthService>(create: (_) => AuthService()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        Provider<StockRepository>.value(value: stockRepository),
        StreamProvider<User?>.value(
          value: Firebase.apps.isNotEmpty 
              ? FirebaseAuth.instance.authStateChanges()
              : const Stream.empty(),
          initialData: Firebase.apps.isNotEmpty 
              ? FirebaseAuth.instance.currentUser 
              : null,
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'Depom Cepte',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            navigatorKey: notificationNavigationService.navigatorKey,
            home: const Wrapper(),
            navigatorObservers: [
              analyticsService.getAnalyticsObserver(),
            ],
            locale: const Locale('tr', 'TR'),
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('tr', 'TR'),
              Locale('en', 'US'),
            ],
          );
        },
      ),
    );
  }
}
