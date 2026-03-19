// ignore_for_file: depend_on_referenced_packages
import 'dart:developer';

import 'package:admin/app/constant/collection_name.dart';
import 'package:admin/app/constant/constants.dart';
import 'package:admin/app/constant/show_toast.dart';
import 'package:admin/app/models/subscription_model.dart';
import 'package:admin/app/models/subscription_plan_history.dart';
import 'package:admin/app/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SubscriptionPlanController extends GetxController {
  GlobalKey<ScaffoldState> scaffoldKeyDrawer = GlobalKey<ScaffoldState>();
  RxString title = 'Subscription Plan'.tr.obs;

  RxBool isLoading = true.obs;
  RxBool isEditing = false.obs;
  RxString editingId = "".obs;

  Rx<SubscriptionModel> subscriptionModel = SubscriptionModel().obs;
  RxList<SubscriptionModel> subscriptionList = <SubscriptionModel>[].obs;

  Rx<TextEditingController> subscriptionNameController = TextEditingController().obs;
  Rx<TextEditingController> subscriptionDescriptionController = TextEditingController().obs;
  Rx<TextEditingController> subscriptionPriceController = TextEditingController().obs;
  Rx<TextEditingController> expireDaysController = TextEditingController().obs;
  Rx<TextEditingController> subscriptionBookingsController = TextEditingController().obs;
  RxString subscriptionType = "free".obs;
  RxBool isEnable = false.obs;

  @override
  void onInit() {
    getSubscriptionPlan();
    super.onInit();
  }

  Future<void> getSubscriptionPlan() async {
    try {
      List<SubscriptionModel> data = await FireStoreUtils.getSubscription();
      subscriptionList.value = data;
      calculateSubscriptionUserAndRevenue();
    } catch (e) {
      isLoading.value = false;
    } finally {
      isLoading.value = false;
    }
  }

  RxMap<String, int> totalUsersPerPlan = <String, int>{}.obs;
  RxMap<String, double> totalRevenuePerPlan = <String, double>{}.obs;

  Future<void> calculateSubscriptionUserAndRevenue() async {
    try {
      List<SubscriptionHistoryModel> history = await FireStoreUtils.getAllSubscriptionHistory();

      Map<String, int> users = {};
      Map<String, double> revenue = {};

      for (var item in history) {
        if (item.subscriptionPlan != null) {
          String planId = item.subscriptionPlan!.id ?? "";
          double price = double.tryParse(item.subscriptionPlan!.price ?? "0") ?? 0;

          users[planId] = (users[planId] ?? 0) + 1;
          revenue[planId] = (revenue[planId] ?? 0) + price;
        }
      }

      totalUsersPerPlan.value = users;
      totalRevenuePerPlan.value = revenue;
      log("=================> ${totalUsersPerPlan.value}, ${totalRevenuePerPlan.value}");
    } catch (e) {
      log("Error calculating subscription stats: $e");
    }
  }

  bool _validateInputs() {
    if (subscriptionNameController.value.text.trim().isEmpty ||
        subscriptionDescriptionController.value.text.trim().isEmpty ||
        subscriptionPriceController.value.text.trim().isEmpty ||
        expireDaysController.value.text.trim().isEmpty ||
        subscriptionBookingsController.value.text.trim().isEmpty) {
      ShowToastDialog.errorToast('All fields are required.');
      return false;
    }
    if (double.tryParse(subscriptionPriceController.value.text) == null) {
      ShowToastDialog.errorToast('Price must be a valid number.');
      return false;
    }
    if (int.tryParse(expireDaysController.value.text) == null) {
      ShowToastDialog.errorToast('Expire days must be a valid integer.');
      return false;
    }
    if (int.tryParse(subscriptionBookingsController.value.text) == null) {
      ShowToastDialog.errorToast('Bookings must be a valid integer.');
      return false;
    }
    return true;
  }

  Future<void> addSubscriptionPlan() async {
    if (!_validateInputs()) return;
    Constant.waitingLoader();
    subscriptionModel.value.id = Constant.getRandomString(20);
    subscriptionModel.value.title = subscriptionNameController.value.text.trim();
    subscriptionModel.value.description = subscriptionDescriptionController.value.text.trim();
    subscriptionModel.value.price = subscriptionPriceController.value.text.trim();
    subscriptionModel.value.expireDays = expireDaysController.value.text.trim();
    subscriptionModel.value.features = SubscriptionFeatures(
      bookings: subscriptionBookingsController.value.text.trim(),
    );
    subscriptionModel.value.isEnable = isEnable.value;
    subscriptionModel.value.type = subscriptionType.value;
    subscriptionModel.value.createdAt = Timestamp.now();

    bool isSaved = await FireStoreUtils.addSubscription(subscriptionModel.value);
    if (isSaved) {
      await getSubscriptionPlan();
      Get.back();
      Get.back();
      ShowToastDialog.successToast("Subscription Plan Added Successfully");
    } else {
      ShowToastDialog.errorToast("Something went wrong, Please try later!");
    }
  }

  Future<void> updateSubscriptionPlan(SubscriptionModel subscriptionModel) async {
    Constant.waitingLoader();
    subscriptionModel.id = editingId.value;
    subscriptionModel.title = subscriptionNameController.value.text;
    subscriptionModel.description = subscriptionDescriptionController.value.text;
    subscriptionModel.price = subscriptionPriceController.value.text;
    subscriptionModel.expireDays = expireDaysController.value.text;
    subscriptionModel.features = SubscriptionFeatures(
      bookings: subscriptionBookingsController.value.text,
    );
    subscriptionModel.isEnable = isEnable.value;
    subscriptionModel.type = subscriptionType.value;

    bool isSaved = await FireStoreUtils.updateSubscription(subscriptionModel);
    if (isSaved) {
      await getSubscriptionPlan();
      Get.back();
      Get.back();
      ShowToastDialog.successToast("Subscription Plan Updated Successfully".tr);
    } else {
      ShowToastDialog.errorToast("Something went wrong, Please try later!");
    }
  }

  void setDefaultData() {
    subscriptionNameController.value.clear();
    subscriptionDescriptionController.value.clear();
    subscriptionPriceController.value.clear();
    expireDaysController.value.clear();
    subscriptionBookingsController.value.clear();
    isEnable.value = false;
    subscriptionType.value = "free";
    isEditing.value = false;
    editingId.value = "";
  }

  Future<bool> removeSubscription(String docId) {
    Constant.waitingLoader();
    return FirebaseFirestore.instance.collection(CollectionName.subscriptionPlans).doc(docId).delete().then((value) async {
      await getSubscriptionPlan();
      Get.back();
      return true;
    }).catchError((error) {
      return false;
    });
  }
}
