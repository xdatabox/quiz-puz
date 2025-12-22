import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart';
import 'dart:io' show Platform;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  /// Initialize notifications for all platforms
  Future<void> initialize() async {
    if (kIsWeb) {
      // Web notifications setup
      await _initializeWeb();
    } else if (Platform.isAndroid) {
      await _initializeAndroid();
    } else if (Platform.isIOS) {
      await _initializeIOS();
    } else if (Platform.isMacOS) {
      await _initializeMacOS();
    } else if (Platform.isWindows) {
      await _initializeWindows();
    }
  }

  Future<void> _initializeAndroid() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );
  }

  Future<void> _initializeIOS() async {
    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings =
        InitializationSettings(
      iOS: initializationSettingsIOS,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );
  }

  Future<void> _initializeMacOS() async {
    const DarwinInitializationSettings initializationSettingsMacOS =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings =
        InitializationSettings(
      macOS: initializationSettingsMacOS,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );
  }

  Future<void> _initializeWindows() async {
    // Windows notifications setup would go here
    // Note: flutter_local_notifications has limited Windows support
    // print('Windows notifications initialized');
  }

  Future<void> _initializeWeb() async {
    // Web notifications would use different approach
    // print('Web notifications initialized');
  }

  void _onNotificationTapped(NotificationResponse notificationResponse) {
    // print('Notification tapped: ${notificationResponse.payload}');
    // Handle notification tap
  }

  /// Show a basic notification across platforms
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    if (kIsWeb) {
      await _showWebNotification(title, body);
      return;
    }

    if (Platform.isAndroid) {
      await _showAndroidNotification(id, title, body, payload);
    } else if (Platform.isIOS || Platform.isMacOS) {
      await _showDarwinNotification(id, title, body, payload);
    } else if (Platform.isWindows) {
      await _showWindowsNotification(title, body);
    }
  }

  Future<void> _showAndroidNotification(
      int id, String title, String body, String? payload) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'client_app_channel',
      'Client App Notifications',
      channelDescription: 'General notifications for Client App',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: false,
    );

    const NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidPlatformChannelSpecifics);

    await _flutterLocalNotificationsPlugin.show(
      id,
      title,
      body,
      platformChannelSpecifics,
      payload: payload,
    );
  }

  Future<void> _showDarwinNotification(
      int id, String title, String body, String? payload) async {
    const DarwinNotificationDetails darwinPlatformChannelSpecifics =
        DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails platformChannelSpecifics =
        NotificationDetails(
      iOS: darwinPlatformChannelSpecifics,
      macOS: darwinPlatformChannelSpecifics,
    );

    await _flutterLocalNotificationsPlugin.show(
      id,
      title,
      body,
      platformChannelSpecifics,
      payload: payload,
    );
  }

  Future<void> _showWindowsNotification(String title, String body) async {
    // Windows-specific notification implementation
    // print('Windows notification: $title - $body');
  }

  Future<void> _showWebNotification(String title, String body) async {
    // Web-specific notification implementation
    // print('Web notification: $title - $body');
  }

  /// Check if notifications are supported on current platform
  bool get isSupported {
    if (kIsWeb) return true; // Web supports notifications
    try {
      return Platform.isAndroid || Platform.isIOS || Platform.isMacOS;
    } catch (e) {
      return false;
    }
  }

  /// Request notification permissions
  Future<bool> requestPermission() async {
    if (kIsWeb) {
      return true; // Handle web permissions separately
    }

    if (Platform.isIOS || Platform.isMacOS) {
      final bool? granted = await _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );
      return granted ?? false;
    }

    return true; // Android doesn't require explicit permission request for local notifications
  }
}