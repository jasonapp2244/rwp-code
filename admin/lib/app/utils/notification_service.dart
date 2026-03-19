import 'dart:convert';
import 'dart:js' as js;
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import '../routes/app_pages.dart';

class NotificationService {
  static final FirebaseMessaging firebaseMessaging = FirebaseMessaging.instance;

  static Future<void> initialize() async {
    await firebaseMessaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      log(":::::::::::: On Message Opened App ::::::::::::: ${message.data}");
      handleMessageClick(payload: message.data);
    });

    RemoteMessage? initialMessage = await firebaseMessaging.getInitialMessage();
    if (initialMessage != null) {
      log(":::::::::::: Initial Message ::::::::::::: ${initialMessage.data}");
      handleMessageClick(payload: initialMessage.data);
    }

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      log(":::::::::::: Foreground Message ::::::::::::: ${message.data}");

      final data = message.data;

      final String title = data['title'] ?? 'RWP';
      final String body = data['body'] ?? '';

      _showWebNotification(title: title, body: body, payload: data);
    });

    final uri = Uri.base;

    if (uri.queryParameters.isNotEmpty) {
      Future.delayed(const Duration(seconds: 2), () {
        handleMessageClick(payload: uri.queryParameters);
      });
    }
  }

  /// Gets FCM token for web. If you see "missing required authentication credential":
  /// 1. In Firebase Console → Project Settings → Cloud Messaging, ensure "Web configuration" has a key pair (VAPID).
  /// 2. Use that key's "Key pair" value as vapidKey here, or leave vapidKey null to use default.
  /// 3. Enable "Firebase Cloud Messaging API" in Google Cloud Console for this project.
  static Future<String?> getToken() async {
    try {
      NotificationSettings settings = await firebaseMessaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        // Use VAPID key from Firebase Console → Project Settings → Cloud Messaging → Web configuration
        const vapidKey = "BAsBMI9ddTWHlQk74bjwBIsQc2MzXNrrZHtM9MK9WWvcnRZ1ZJyLEYhAzRYCsf7-bLBQaFQjQRvWIMlefNhCG2U";
        String? token = await firebaseMessaging.getToken(vapidKey: vapidKey);
        return token;
      } else {
        debugPrint('User declined or has not accepted permission');
        return null;
      }
    } catch (e) {
      final msg = e.toString();
      if (msg.contains('token-subscribe-failed') || msg.contains('authentication credential')) {
        debugPrint('FCM token failed: enable Cloud Messaging API and set the correct VAPID key in Firebase Console (Project Settings → Cloud Messaging).');
      } else {
        debugPrint("Error getting FCM token: $e");
      }
      return null;
    }
  }

  static Future<void> handleMessageClick({required dynamic payload}) async {
    try {
      final Map<String, dynamic> data = Map<String, dynamic>.from(payload);
      String type = data['type']?.toString() ?? "";

      log("Notification Payload Type: $type");

      BuildContext? context = navigatorKey.currentContext;
      if (context == null) return;

      switch (type) {
        case "support":
          Get.toNamed(Routes.SUPPORT_TICKET_SCREEN);
          break;

        case "support_message":
          Get.toNamed(Routes.SUPPORT_TICKET_SCREEN);
          break;

        case "document":
          Get.toNamed(Routes.VERIFY_DRIVER_SCREEN);
          break;

        case "withdraw":
          Get.toNamed(Routes.PAYOUT_REQUEST);
          break;

        case "sos-alert":
          Get.toNamed(Routes.SOS_ALERTS);
          break;

        default:
          log("No route, just open app");
      }
    } catch (e) {
      log("Error handling redirection: $e");
    }
  }

  static void _showWebNotification({
    required String title,
    required String body,
    required Map<String, dynamic> payload,
  }) {
    final payloadJson = jsonEncode(payload);

    js.context.callMethod('eval', [
      '''
if (Notification.permission === "granted") {

 const data = $payloadJson;

 const n = new Notification("$title", {
   body: "$body",
   icon: "/icons/favicon-96x96.png",
   data: data
 });

 n.onclick = function () {
   const params = new URLSearchParams(data).toString();
   window.location.href = "/?" + params;
 };
}
'''
    ]);
  }
}
