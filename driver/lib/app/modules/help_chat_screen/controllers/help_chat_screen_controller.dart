// ignore_for_file: depend_on_referenced_packages

import 'package:driver/app/models/employee_model.dart';
import 'package:driver/app/models/help_support_model.dart';
import 'package:driver/constant/collection_name.dart';
import 'package:driver/constant/constant.dart';
import 'package:driver/constant/send_notification.dart';
import 'package:driver/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HelpChatScreenController extends GetxController {
  RxBool isLoading = true.obs;
  RxBool canChat = false.obs;

  Rx<HelpSupportModel> helpSupportChatModel = HelpSupportModel().obs;
  Rx<EmployeeModel> receiverUserModel = EmployeeModel().obs;

  Rx<TextEditingController> messageController = TextEditingController().obs;

  @override
  void onInit() {
    getArguments();
    super.onInit();
  }

  Future<void> getArguments() async {
    dynamic argument = Get.arguments;
    if (argument != null) {
      helpSupportChatModel.value = argument["supportModel"];
      canChat.value = helpSupportChatModel.value.employeeId != null && helpSupportChatModel.value.closeAt == null;
      if (canChat.value) {
        await getEmployee(helpSupportChatModel.value.employeeId!);
      }
      await sendStaticIssueIfNotExists();
    }
    isLoading.value = false;
  }

  Future<void> sendStaticIssueIfNotExists() async {
    if (helpSupportChatModel.value.issue!.trim().isEmpty) return;

    final chatRef = FireStoreUtils.fireStore.collection(CollectionName.helpSupportTicket).doc(helpSupportChatModel.value.id).collection("chats");

    final existing = await chatRef.where("type", isEqualTo: "issue").limit(1).get();

    if (existing.docs.isNotEmpty) return;

    await chatRef.add({
      "message": helpSupportChatModel.value.issue,
      "senderId": Constant.userModel!.id,
      "receiverId": "support",
      "type": "issue",
      "timestamp": Timestamp.now(),
      "seen": true,
    });
  }

  Future<void> getEmployee(String employeeId) async {
    final emp = await FireStoreUtils.getEmployeeProfile(employeeId);
    if (emp != null) receiverUserModel.value = emp;
  }

  Future<void> sendMessage() async {
    if (!canChat.value) return;

    final text = messageController.value.text.trim();
    if (text.isEmpty) return;

    final data = {
      "message": text,
      "senderId": Constant.userModel!.id,
      "receiverId": receiverUserModel.value.id,
      "type": "text",
      "timestamp": Timestamp.now(),
      "seen": false,
    };

    messageController.value.clear();

    await FireStoreUtils.fireStore.collection(CollectionName.helpSupportTicket).doc(helpSupportChatModel.value.id.toString()).collection("chats").add(data);

    EmployeeModel? employeeModel = await FireStoreUtils.getEmployeeProfile(helpSupportChatModel.value.employeeId!);
    if (employeeModel != null && employeeModel.fcmToken != null && employeeModel.fcmToken!.isNotEmpty) {
      await SendNotification.sendOneNotification(
        isSaveNotification: false,
        isBooking: false,
        token: employeeModel.fcmToken!,
        title: Constant.userModel!.fullName.toString(),
        body: text,
        payload: {
          "orderId": helpSupportChatModel.value.id,
          "employeeId": employeeModel.id,
          "senderId": FireStoreUtils.getCurrentUid(),
          "type": "support_message",
        },
      );
    }
  }
}
