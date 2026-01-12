import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    // Android initialization settings with custom sound
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS initialization settings with custom sound
    const DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
    );

    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        // Handle notification tap
        print('Notification tapped: ${response.payload}');
      },
    );

    // Request permissions for iOS
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );

    // Request permissions for Android (Android 13+)
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    print("NotificationService: Initialized with custom sound");
  }

  Future<void> showNotification(String title, String body) async {
    // Android notification details with custom sound
    const AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails(
      'coinvert_alerts', // Channel ID
      'Rate Alerts', // Channel name
      channelDescription: 'Notifications for currency rate alerts',
      importance: Importance.high,
      priority: Priority.high,
      sound: RawResourceAndroidNotificationSound('ringing'), // Custom sound (without extension)
      playSound: true,
      enableVibration: true,
      icon: '@mipmap/ic_launcher',
      color: Color(0xFFFFD700), // Gold color
    );

    // iOS notification details with custom sound
    const DarwinNotificationDetails iosNotificationDetails =
        DarwinNotificationDetails(
      sound: 'ringing.mp3', // Custom sound for iOS
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidNotificationDetails,
      iOS: iosNotificationDetails,
    );

    await flutterLocalNotificationsPlugin.show(
      DateTime.now().millisecond, // Unique notification ID
      title,
      body,
      notificationDetails,
      payload: 'rate_alert',
    );

    print("NotificationService: Notification shown with sound - $title: $body");
  }
}
