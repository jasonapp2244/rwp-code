import 'dart:developer' as developer;

import 'package:admin/app/models/booking_model.dart';
import 'package:admin/app/models/driver_user_model.dart';
import 'package:admin/app/models/payment_method_model.dart';
import 'package:admin/app/models/user_model.dart';
import 'package:admin/app/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CabDetailController extends GetxController {
  RxString title = "Cab Detail".tr.obs;
  GlobalKey<ScaffoldState> scaffoldKeyDrawer = GlobalKey<ScaffoldState>();

  RxBool isLoading = true.obs;
  Rx<BookingModel> bookingModel = BookingModel().obs;
  Rx<DriverUserModel> driverModel = DriverUserModel().obs;
  Rx<UserModel> userModel = UserModel().obs;
  Rx<PaymentModel> paymentModel = PaymentModel().obs;

  @override
  void onInit() {
    super.onInit();
    getArgument();
  }

  Future<void> getArgument() async {
    try {
      String? bookingId = Get.parameters['bookingId']!;
      await FireStoreUtils.getBookingByBookingId(bookingId).then((value) async {
        if (value != null) {
          bookingModel.value = value;
        }
        await FireStoreUtils.getDriverByDriverID(bookingModel.value.driverId.toString()).then((driver) {
          if (driver != null) {
            driverModel.value = driver;
          }
        });
        await FireStoreUtils.getUserByUserID(bookingModel.value.customerId.toString()).then((user) {
          if (user != null) {
            userModel.value = user;
          }
        });
        await FireStoreUtils.getPayment().then((value) {
          if (value != null) {
            paymentModel.value = value;
          }
        });
        isLoading.value = false;
      });
    } catch (e) {
      isLoading.value = false;
      developer.log("Error in getArgument: $e");
    }
  }
}
