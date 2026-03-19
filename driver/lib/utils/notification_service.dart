// ignore_for_file: empty_catches

import 'dart:convert';
import 'dart:developer';

import 'package:driver/app/models/booking_model.dart';
import 'package:driver/app/models/help_support_model.dart';
import 'package:driver/app/models/intercity_model.dart';
import 'package:driver/app/models/parcel_model.dart';
import 'package:driver/app/models/rental_booking_model.dart';
import 'package:driver/app/modules/booking_details/views/booking_details_view.dart';
import 'package:driver/app/modules/chat_screen/views/chat_screen_view.dart';
import 'package:driver/app/modules/help_chat_screen/views/help_chat_screen_view.dart';
import 'package:driver/app/modules/help_support/views/help_support_view.dart';
import 'package:driver/app/modules/intercity_booking_details/views/intercity_booking_details_view.dart';
import 'package:driver/app/modules/parcel_detail_details/views/parcel_booking_details_view.dart';
import 'package:driver/app/modules/rental_ride_details/views/rental_ride_details_view.dart';
import 'package:driver/app/routes/app_pages.dart';
import 'package:driver/constant/collection_name.dart';
import 'package:driver/utils/fire_store_utils.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';

Future<void> firebaseMessageBackgroundHandle(RemoteMessage message) async {
  log("BackGround Message :: ${message.messageId}");
  NotificationService().handleMessageClick(payload: message.data);
}

class NotificationService {
  FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  Future<void> initInfo() async {
    await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
    var request = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    if (request.authorizationStatus == AuthorizationStatus.authorized || request.authorizationStatus == AuthorizationStatus.provisional) {
      const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
      var iosInitializationSettings = const DarwinInitializationSettings();
      final InitializationSettings initializationSettings = InitializationSettings(android: initializationSettingsAndroid, iOS: iosInitializationSettings);
      await flutterLocalNotificationsPlugin.initialize(
        settings: initializationSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          if (response.payload != null) {
            Map<String, dynamic> data = jsonDecode(response.payload!);
            handleMessageClick(payload: data);
          }
        },
      );
      const AndroidNotificationChannel orderChannel = AndroidNotificationChannel(
        'booking_channel',
        'Bookings',
        description: 'Channel for new booking notifications',
        importance: Importance.high,
        playSound: true,
        sound: RawResourceAndroidNotificationSound('booking_notification'),
      );

      const AndroidNotificationChannel defaultChannel = AndroidNotificationChannel(
        'default_channel',
        'General',
        description: 'General notifications',
        importance: Importance.high,
        playSound: true,
      );

      final androidPlugin = flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

      await androidPlugin?.createNotificationChannel(orderChannel);
      await androidPlugin?.createNotificationChannel(defaultChannel);

      // Background handler
      FirebaseMessaging.onBackgroundMessage(firebaseMessageBackgroundHandle);

      setupInteractedMessage();
    }

    await FirebaseMessaging.instance.subscribeToTopic("mytaxi-driver");
  }

  Future<void> setupInteractedMessage() async {
    RemoteMessage? initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      log("TERMINATED DATA: ${initialMessage.data}");
      Future.delayed(const Duration(seconds: 4), () async {
        await handleMessageClick(payload: initialMessage.data);
      });
    }

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      log("::::::::::::onMessage:::::::::::::::::");
      if (message.notification != null) {
        log(message.notification.toString());
        display(message);
      }
    });
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      log("::::::::::::onMessageOpenedApp:::::::::::::::::");
      handleMessageClick(payload: message.data);
    });
    log("::::::::::::Permission authorized:::::::::::::::::");
  }

  static Future<String> getToken() async {
    String? token;
    try {
      token = await FirebaseMessaging.instance.getToken();
    } catch (e) {}
    return token ?? '';
  }

  void display(RemoteMessage message) async {
    log('Got a message whilst in the foreground!');
    log('Message data: ${message.notification!.body.toString()}');
    try {
      bool isBooking = message.data['isBooking'] == 'true';
      AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        isBooking ? 'booking_channel' : 'default_channel',
        isBooking ? 'Bookings' : 'General',
        channelDescription: 'Booking Notifications',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        sound: isBooking ? const RawResourceAndroidNotificationSound('booking_notification') : null,
      );

      DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentSound: true,
        sound: isBooking ? 'booking_notification.wav' : null,
      );

      NotificationDetails notificationDetailsBoth = NotificationDetails(android: androidDetails, iOS: iosDetails);
      await flutterLocalNotificationsPlugin.show(
        id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title: message.notification?.title ?? message.data['title'],
        body: message.notification?.body ?? message.data['body'],
        notificationDetails: notificationDetailsBoth,
        payload: jsonEncode(message.data),
      );
    } on Exception catch (e) {
      log(e.toString());
    }
  }

  Future<void> handleMessageClick({required dynamic payload}) async {
    try {
      final Map<String, dynamic> data = Map<String, dynamic>.from(payload);
      String type = data['type']?.toString() ?? "";

      log("Redirection Triggered. Type: $type");

      BookingModel? booking;
      await FireStoreUtils.fireStore.collection(CollectionName.bookings).doc(data['bookingId']).get().then((value) {
        booking = BookingModel.fromJson(value.data()!);
      });

      IntercityModel? intercityModel = await FireStoreUtils.getInterCityRideDetails(data['bookingId']).first;
      ParcelModel? parcelModel = await FireStoreUtils.getParcelRideDetails(data['bookingId']).first;

      RentalBookingModel? rentalModel;
      FireStoreUtils.fireStore.collection(CollectionName.rentalRide).doc(data['bookingId']).get().then((value) {
        rentalModel = RentalBookingModel.fromJson(value.data()!);
      });

      switch (type) {
        case "cab":
          if (booking != null) {
            Get.to(() => const BookingDetailsView(), arguments: {"bookingModel": booking});
          }
          break;

        case "intercity":
          if (intercityModel != null) {
            Get.to(InterCityBookingDetailsView(), arguments: {"bookingId": intercityModel.id ?? ''});
          }
          break;

        case "parcel":
          if (parcelModel != null) {
            Get.to(ParcelBookingDetailsView(), arguments: {"bookingId": parcelModel.id ?? ''});
          }
          break;

        case "rental":
          if (rentalModel != null) {
            Get.to(() => RentalRideDetailsView(), arguments: {"rentalBookingModel": rentalModel});
          }
          break;

        case "wallet":
        case "wallet-topup":
          Get.toNamed(Routes.HOME, arguments: {"initialIndex": 4});
          break;

        case "chat":
          String receiverId = data['senderId'] == FireStoreUtils.getCurrentUid() ? data['receiverId'] : data['senderId'];
          await FireStoreUtils.getUserProfile(receiverId).then((value) {
            Get.to(ChatScreenView(receiverId: receiverId));
          });
          break;

        case "support":
          String bookingId = data['bookingId'] ?? "";
          String rideType = data['rideType'] ?? "";
          if (bookingId.isEmpty || rideType.isEmpty) return;
          log("Redirecting to HelpSupportView, orderId: $bookingId");
          if (rideType == "cab") {
            Get.to(() => HelpSupportView(), arguments: {"bookingModel": booking, "type": "cab"});
          } else if (rideType == "intercity") {
            Get.to(() => HelpSupportView(), arguments: {"intercityModel": intercityModel, "type": "intercity"});
          } else if (rideType == "parcel") {
            Get.to(() => HelpSupportView(), arguments: {"parcelModel": parcelModel, "type": "parcel"});
          } else if (rideType == "rental") {
            Get.to(() => HelpSupportView(), arguments: {"rentalModel": rentalModel, "type": "cab"});
          } else {
            log("No Ride Type Found..");
          }
          break;

        case "support_message":
          String? orderId = data['bookingId'] ?? "";
          log("Redirecting to ChatScreenSupportView, orderId: $orderId");
          if (orderId == null && orderId!.isEmpty) return;
          HelpSupportModel? model = await FireStoreUtils.getHelpSupportById(orderId);
          if (model != null) {
            Get.to(() => HelpChatScreenView(), arguments: {"supportModel": model});
          }
          break;

        case "sos-alert":
          Get.toNamed(Routes.HOME, arguments: {"initialIndex": 18});
          break;

        default:
          log("Unknown notification type: $type");
          break;
      }
    } catch (e) {
      log("Error handling redirection: $e");
    }
  }
}
