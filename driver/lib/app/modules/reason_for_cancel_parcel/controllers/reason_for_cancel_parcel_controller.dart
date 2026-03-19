// ignore_for_file: unnecessary_overrides
// ignore_for_file: depend_on_referenced_packages
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:driver/app/models/parcel_model.dart';
import 'package:driver/app/models/user_model.dart';
import 'package:driver/constant/send_notification.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:driver/constant/booking_status.dart';
import 'package:driver/constant/constant.dart';
import 'package:driver/utils/fire_store_utils.dart';

class ReasonForCancelParcelController extends GetxController {
  Rx<ParcelModel> parcelModel = ParcelModel().obs;
  Rx<TextEditingController> otherReasonController = TextEditingController().obs;

  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    super.onClose();
  }

  RxInt selectedIndex = 0.obs;

  List<dynamic> reasons = Constant.cancellationReason;

  Future<bool> cancelBooking(ParcelModel parcelModels) async {
    ParcelModel bookingParcelModel = parcelModels;
    bookingParcelModel.bookingStatus = BookingStatus.bookingRejected;
    bookingParcelModel.cancelledBy = FireStoreUtils.getCurrentUid();
    bookingParcelModel.driverId = FireStoreUtils.getCurrentUid();
    bookingParcelModel.cancelledReason =
        reasons[selectedIndex.value] != "Other" ? reasons[selectedIndex.value].toString() : "${reasons[selectedIndex.value].toString()} : ${otherReasonController.value.text}";
    List rejectedId = bookingParcelModel.rejectedDriverId ?? [];
    rejectedId.add(FireStoreUtils.getCurrentUid());
    bookingParcelModel.rejectedDriverId = rejectedId;
    bookingParcelModel.updateAt = Timestamp.now();
    bool? isCancelled = await FireStoreUtils.setParcelBooking(bookingParcelModel);
    sendNotification(parcelModels);
    return (isCancelled);
  }

  Future<void> sendNotification(ParcelModel parcelModel) async {
    UserModel? receiverUserModel = await FireStoreUtils.getUserProfile(parcelModel.customerId.toString());

    await SendNotification.sendOneNotification(
        isSaveNotification: true,
        token: receiverUserModel!.fcmToken.toString(),
        title: 'Your Parcel Ride is Rejected',
        body: 'Your ride #${parcelModel.id.toString().substring(0, 5)} has been Rejected by Driver.',
        isBooking: false,
        payload: {
          "type": "parcel",
          "customerId": receiverUserModel.id,
          "senderId": FireStoreUtils.getCurrentUid(),
          "bookingId": parcelModel.id.toString(),
        });
  }
}
