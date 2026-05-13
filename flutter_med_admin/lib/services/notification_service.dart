import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// ต้องเป็น top-level function (นอก class)
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('Background message: ${message.notification?.title}');
}

class FirebaseMessagingService {
  final _messaging = FirebaseMessaging.instance;
 

static final FlutterLocalNotificationsPlugin _localNotifs = 
    FlutterLocalNotificationsPlugin();

static Future<void> show({
  required String title,
  required String body,
}) async {
  const androidDetails = AndroidNotificationDetails(
    'high_importance_channel',
    'High Importance Notifications',
    importance: Importance.high,
    priority: Priority.high,
  );
  const details = NotificationDetails(android: androidDetails);
  await _localNotifs.show(0, title, body, details);
}

  Future<void> init() async {
    // ขอ permission
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // ดึง token (ใช้ส่ง noti หา device นี้)
    final token = await _messaging.getToken();
    print('FCM Token: $token');

    // setup local notification
    await _setupLocalNotifications();

    // จัดการ noti แต่ละกรณี
    _handleForegroundMessages();   // แอปเปิดอยู่
    _handleBackgroundMessages();   // แอปปิดอยู่ / background
  }

  Future<void> _setupLocalNotifications() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);
    await _localNotifs.initialize(settings);

    // สร้าง channel สำหรับ Android
    const channel = AndroidNotificationChannel(
      'high_importance_channel',
      'High Importance Notifications',
      importance: Importance.high,
    );
    await _localNotifs
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  void _handleForegroundMessages() {
    FirebaseMessaging.onMessage.listen((message) {
      final notification = message.notification;
      if (notification == null) return;

      // แสดง local notification เพราะ Firebase ไม่แสดงเองตอนแอปเปิด
      _localNotifs.show(
        notification.hashCode,
        notification.title,
        notification.body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'high_importance_channel',
            'High Importance Notifications',
            importance: Importance.high,
          ),
        ),
      );
    });
  }

  void _handleBackgroundMessages() {
    // ตอน background/terminated Firebase จัดการให้เองอยู่แล้ว
    // แค่ดักตอน user แตะ notification
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      print('User tapped notification: ${message.data}');
      // navigate ไปหน้าที่ต้องการได้ที่นี่
    });
  }
}