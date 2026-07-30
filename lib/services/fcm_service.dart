import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Receives Firebase Cloud Messaging pushes (sent from the Firebase Console
/// or a future server-side sender) and displays them — including while the
/// app is open in the foreground, which FCM doesn't do automatically.
class FCMService {
  FCMService._();

  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'alamein_laundry_default',
    'Alamein Laundry Notifications',
    description: 'Order updates and announcements',
    importance: Importance.high,
  );

  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    try {
      await _messaging.requestPermission();
      await _messaging.subscribeToTopic('all_users');

      final androidPlugin = _localNotifications.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.createNotificationChannel(_channel);

      await _localNotifications.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
      );

      FirebaseMessaging.onMessage.listen(_showForegroundNotification);
      _messaging.onTokenRefresh.listen(_saveTokenToFirestore);

      await refreshToken();
    } catch (error, stackTrace) {
      debugPrint('FCMService.initialize failed: $error\n$stackTrace');
    }
  }

  /// FCM only auto-displays a system notification when the app is
  /// backgrounded/closed — while it's open, we have to show it ourselves.
  static Future<void> _showForegroundNotification(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;

    StyleInformation? style;
    final imageUrl = notification.android?.imageUrl;
    if (imageUrl != null) {
      final imageBytes = await _downloadImage(imageUrl);
      if (imageBytes != null) {
        style = BigPictureStyleInformation(
          ByteArrayAndroidBitmap(imageBytes),
          largeIcon: ByteArrayAndroidBitmap(imageBytes),
          contentTitle: notification.title,
          summaryText: notification.body,
        );
      }
    }

    await _localNotifications.show(
      id: notification.hashCode,
      title: notification.title,
      body: notification.body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          styleInformation: style,
        ),
      ),
    );
  }

  static Future<Uint8List?> _downloadImage(String url) async {
    try {
      final client = HttpClient();
      final request = await client.getUrl(Uri.parse(url));
      final response = await request.close();
      final bytes = await consolidateHttpClientResponseBytes(response);
      client.close();
      return bytes;
    } catch (error) {
      debugPrint('FCMService._downloadImage failed: $error');
      return null;
    }
  }

  /// Saves this device's push token to the signed-in user's profile so a
  /// future server-side sender can target one specific customer, not just
  /// everyone via the "all_users" topic. Best-effort: push still works via
  /// the topic subscription even if this fails or nobody's signed in yet.
  static Future<void> refreshToken() async {
    try {
      final token = await _messaging.getToken();
      if (token != null) await _saveTokenToFirestore(token);
    } catch (error) {
      debugPrint('FCMService.refreshToken failed: $error');
    }
  }

  static Future<void> _saveTokenToFirestore(String token) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .set({'fcmToken': token}, SetOptions(merge: true));
    } catch (error) {
      debugPrint('Failed to save FCM token: $error');
    }
  }
}
