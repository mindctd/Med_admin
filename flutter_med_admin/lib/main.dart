import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_med_admin/repositories/queue_repository.dart';
import 'package:flutter_med_admin/services/notification_service.dart';
import 'package:flutter_med_admin/services/queue_service.dart';
import 'package:flutter_med_admin/viewmodels/queue_viewmodel.dart';
import 'package:provider/provider.dart';
import 'package:flutter_med_admin/services/auth_service.dart';
import 'package:flutter_med_admin/services/user_service.dart';
import 'package:flutter_med_admin/repositories/auth_repository.dart';
import 'package:flutter_med_admin/viewmodels/auth_viewmodel.dart';
import 'package:flutter_med_admin/views/welcomescreen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await Firebase.initializeApp();

  // ลงทะเบียน background handler (ต้องทำก่อน runApp)
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // init service
  await FirebaseMessagingService().init();
  runApp(
    MultiProvider(
      providers: [
        // ===== Services =====
        Provider<AuthService>(create: (_) => AuthService()),
        Provider<UserService>(create: (_) => UserService()),
        Provider<QueueService>(create: (_) => QueueService()),

        // ===== Repositories =====
        ProxyProvider2<AuthService, UserService, AuthRepository>(
          update: (_, authService, userService, _) =>
              AuthRepository(authService, userService),
        ),

        ProxyProvider<QueueService, QueueRepository>(
          update: (_, service, _) => QueueRepository(service),
        ),

        // ===== ViewModels =====
        ChangeNotifierProxyProvider<AuthRepository, AuthViewModel>(
          create: (context) => AuthViewModel(context.read<AuthRepository>()),
          update: (_, repo, _) => AuthViewModel(repo),
        ),

        ChangeNotifierProxyProvider<QueueRepository, QueueViewModel>(
          create: (context) => QueueViewModel(context.read<QueueRepository>()),
          update: (_, repo, _) => QueueViewModel(repo),
        ),
      ],

      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Med Admin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const WelcomescreenView(),
    );
  }
}
