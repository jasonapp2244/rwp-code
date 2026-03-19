import 'dart:convert';
import 'dart:developer';

// ignore_for_file: depend_on_referenced_packages
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:customer/app/models/notification_model.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/utils/fire_store_utils.dart';
import 'package:googleapis_auth/auth_io.dart'; // For OAuth 2.0
import 'package:http/http.dart' as http;

class SendNotification {
  static final _scopes = ['https://www.googleapis.com/auth/firebase.messaging'];

  static Future getCharacters() {
    return http.get(Uri.parse(Constant.jsonFileURL.toString()));
  }

  static Future<String> getAccessToken() async {
    Map<String, dynamic> jsonData = {};

    await getCharacters().then((response) {
      jsonData = json.decode(response.body);
    });
    final serviceAccountCredentials = ServiceAccountCredentials.fromJson(jsonData);

    final client = await clientViaServiceAccount(serviceAccountCredentials, _scopes);
    return client.credentials.accessToken.data;
  }

  static Future<void> sendOneNotification({
    required String token,
    required String title,
    required String body,
    required Map<String, dynamic> payload,
    bool isBooking = false,
    required bool isSaveNotification,
  }) async {
    NotificationModel notificationModel = NotificationModel();

    notificationModel.id = Constant.getUuid();
    notificationModel.type = payload['type'] ?? 'general';
    notificationModel.title = title;
    notificationModel.description = body;
    notificationModel.bookingId = payload['bookingId'];
    notificationModel.customerId = payload['customerId'];
    notificationModel.driverId = payload['driverId'];
    notificationModel.employeeId = payload['employeeId'] ?? '';
    notificationModel.senderId = payload['senderId'];
    notificationModel.isRead = false;
    notificationModel.createdAt = Timestamp.now();
    if (isSaveNotification) {
      await FireStoreUtils.setNotification(notificationModel);
    }

    final String accessToken = await getAccessToken();

    log("_____________________________________________________________________");
    log("token--->$token");
    log("jsonFileURL--->${Constant.jsonFileURL.toString()}");
    log("AccessToken--->$accessToken");
    log("_____________________________________________________________________");

    Map<String, dynamic> mergedPayload = {
      ...payload,
      'isBooking': isBooking == true ? 'true' : 'false',
    };

    Map<String, dynamic> message = {
      'token': token,
      'data': {
        ...mergedPayload,
        'title': title,
        'body': body,
        'click_action': 'FLUTTER_NOTIFICATION_CLICK',
      },
      'android': {
        'notification': {
          'channel_id': isBooking ? 'booking_channel' : 'default_channel',
          'title': title,
          'body': body,
          'sound': isBooking ? 'booking_notification' : 'default',
        },
      },
      'apns': {
        'headers': {'apns-priority': '10'},
        'payload': {
          'aps': {
            'alert': {'title': title, 'body': body}, // Required for iOS display
            'sound': isBooking ? 'booking_notification.wav' : 'default',
            'content-available': 1,
          },
        },
      },
    };

    final response = await http.post(
      Uri.parse('https://fcm.googleapis.com/v1/projects/${Constant.senderId}/messages:send'),
      headers: <String, String>{
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
      body: jsonEncode({'message': message}),
    );
    log('✅ Notification Response: ${response.body}');
  }
}
