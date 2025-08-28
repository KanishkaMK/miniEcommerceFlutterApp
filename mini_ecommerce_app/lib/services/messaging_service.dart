// services/messaging_service.dart
// Service for Firebase Cloud Messaging (FCM) functionality.
// This handles push notifications.
//-----------------------------------------------------------------------------
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'dart:io';

// Create a channel for Android notifications to display when the app is in the foreground.
const AndroidNotificationChannel channel = AndroidNotificationChannel(
  'high_importance_channel', // id
  'High Importance Notifications', // title
  description: 'This channel is used for important notifications.', // description
  importance: Importance.high,
);

// Initialize the FlutterLocalNotificationsPlugin for handling notifications on the device.
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

// This handler is executed when a message is received while the app is in the background or terminated.
// It must be a top-level function.
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('Handling a background message: ${message.messageId}');
}

class MessagingService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  // Initialize the messaging service.
  static Future<void> init() async {
    // Set up the background message handler.
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Get an instance of the class to call instance methods.
    final messagingService = MessagingService();
    await messagingService._requestPermissionsAndToken();
    messagingService._listenForForegroundMessages();
  }

  // Request notification permissions and get the device token.
  Future<void> _requestPermissionsAndToken() async {
    // Request permission from the user for notifications.
    NotificationSettings settings = await _fcm.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    print('User granted permission: ${settings.authorizationStatus}');

    // Get the FCM token for the device. This is used to send notifications to this specific device.
    String? token = await _fcm.getToken();
    print('FCM Token: $token');

    // For Android, set up the notification channel and initialize local notifications.
    if (Platform.isAndroid) {
      await flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);
    }
    
    // Initialize the local notification plugin.
    await flutterLocalNotificationsPlugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
    );
  }

  // Listen for messages received while the app is in the foreground.
  void _listenForForegroundMessages() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Got a message whilst in the foreground!');
      print('Message data: ${message.data}');

      // Extract notification details to display a local notification.
      RemoteNotification? notification = message.notification;
      AndroidNotification? android = message.notification?.android;

      // If the message contains a notification, and we're on Android, show a local notification.
      if (notification != null && android != null) {
        flutterLocalNotificationsPlugin.show(
          notification.hashCode,
          notification.title,
          notification.body,
          NotificationDetails(
            android: AndroidNotificationDetails(
              channel.id,
              channel.name,
              channelDescription: channel.description,
              icon: 'ic_launcher',
            ),
          ),
        );
      }
    });
  }
}