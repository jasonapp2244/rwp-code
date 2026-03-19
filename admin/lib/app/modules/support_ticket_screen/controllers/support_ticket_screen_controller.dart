import 'dart:developer';

import 'package:admin/app/constant/booking_status.dart';
import 'package:admin/app/constant/collection_name.dart';
import 'package:admin/app/constant/constants.dart';
import 'package:admin/app/constant/send_notification.dart';
import 'package:admin/app/constant/show_toast.dart';
import 'package:admin/app/models/driver_user_model.dart';
import 'package:admin/app/models/employee_model.dart';
import 'package:admin/app/models/help_support_model.dart';
import 'package:admin/app/models/user_model.dart';
import 'package:admin/app/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SupportTicketScreenController extends GetxController {
  GlobalKey<ScaffoldState> scaffoldKeyDrawer = GlobalKey<ScaffoldState>();
  RxBool isLoading = true.obs;
  RxString titleDialog = "Support Ticket Details".obs;
  RxString title = "Support Ticket".obs;

  Rx<EmployeeModel> employeeModel = EmployeeModel().obs;
  Rx<HelpSupportModel> supportTicketModel = HelpSupportModel().obs;

  RxList<HelpSupportModel> supportTicketList = <HelpSupportModel>[].obs;
  RxList<HelpReasonModel> reasonList = <HelpReasonModel>[].obs;
  RxList<HelpSupportModel> currentPageTickets = <HelpSupportModel>[].obs;

  Rx<TextEditingController> messageController = TextEditingController().obs;

  RxInt currentPage = 1.obs;
  RxInt totalPage = 1.obs;
  RxInt startIndex = 0.obs;
  RxInt endIndex = 0.obs;
  RxString totalItemPerPage = '0'.obs;

  @override
  void onInit() {
    super.onInit();
    totalItemPerPage.value = Constant.numOfPageIemList.first;
    loadData();
  }

  Future<void> loadData() async {
    await getUserProfile();
    await fetchAllTickets();
    reasonList.value = await FireStoreUtils.getHelpReason();
    isLoading.value = false;
  }

  String getIssueDescription(String issueName) {
    try {
      final reason = reasonList.firstWhere((element) => element.reason == issueName);

      return reason.description ?? "";
    } catch (e) {
      return "";
    }
  }

  Future<void> getUserProfile() async {
    try {
      await FireStoreUtils.getAdminProfile(FireStoreUtils.getCurrentUid().toString()).then(
        (value) {
          if (value != null) {
            employeeModel.value = value;
          }
        },
      );
    } catch (e) {
      log("Error in get Employee Profile :$e");
    }
  }

  Future<void> fetchAllTickets() async {
    try {
      supportTicketList.clear();

      Query query = FirebaseFirestore.instance.collection(CollectionName.helpSupportTicket);

      if (employeeModel.value.roleId == Constant.supportRoleId) {
        query = query.where('employeeId', isEqualTo: employeeModel.value.id);
      }

      query.orderBy('openAt', descending: true).snapshots().listen((snapshot) {
        supportTicketList.value = snapshot.docs.map((e) => HelpSupportModel.fromJson(e.data() as Map<String, dynamic>)).toList();

        currentPage.value = 1;
        setPagination(totalItemPerPage.value);

        log("✅ Tickets updated: ${supportTicketList.length}");
      });
    } catch (e) {
      log("❌ Error fetching tickets: $e");
    }
  }

  bool get hasActiveTickets {
    return supportTicketList.any((t) => t.status == SupportTicketStatus.ticketActive);
  }

  bool hasOtherActiveTickets(String currentTicketId) {
    return supportTicketList.any((t) => t.status == SupportTicketStatus.ticketActive && t.id != currentTicketId);
  }

  void setPagination(String page) {
    totalItemPerPage.value = page;
    int items = (page == 'All') ? (supportTicketList.isEmpty ? 1 : supportTicketList.length) : int.parse(page);

    int start = (currentPage.value - 1) * items;
    if (start >= supportTicketList.length) {
      currentPage.value = 1;
      start = 0;
    }

    int end = (start + items) > supportTicketList.length ? supportTicketList.length : (start + items);

    if (supportTicketList.isNotEmpty) {
      currentPageTickets.value = supportTicketList.sublist(start, end);
    } else {
      currentPageTickets.clear();
    }
  }

  int pageValue(String data) {
    if (data == 'All') {
      return supportTicketList.length;
    } else {
      return int.parse(data);
    }
  }

  Future<void> removeTicket(HelpSupportModel supportModel) async {
    await FirebaseFirestore.instance.collection(CollectionName.helpSupportTicket).doc(supportModel.id).delete().then((value) {
      ShowToastDialog.successToast("Ticket deleted.".tr);
    }).catchError((error) {
      ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
    });
  }

  Future<void> sendMessage() async {
    if (Constant.checkPermission("Help & Support", "isUpdate") == false) {
      ShowToastDialog.errorToast("You don't have permission to perform this action".tr);
      return;
    }
    final ticket = supportTicketModel.value;

    if (messageController.value.text.trim().isEmpty || ticket.employeeId == null || ticket.id == null || ticket.userId == null) {
      debugPrint("❌ SendMessage failed → text/userId/ticketId/receiverId null");
      debugPrint("text: ${messageController.value.text.trim()}, userId: ${ticket.employeeId}, ticketId: ${ticket.id}, receiverId: ${ticket.userId}");
      return;
    }

    final data = {
      "message": messageController.value.text.trim(),
      "senderId": ticket.employeeId,
      "receiverId": ticket.userId,
      "type": "text",
      "timestamp": Timestamp.now(),
      "seen": false,
    };

    EmployeeModel? employee = await FireStoreUtils.getAdminProfile(ticket.employeeId.toString());
    await FireStoreUtils.fireStore.collection(CollectionName.helpSupportTicket).doc(ticket.id).collection("chats").add(data);

    if (ticket.type == Constant.typeCustomer) {
      UserModel? customer = await FireStoreUtils.getCustomerByCustomerID(ticket.userId.toString());
      if (customer != null && customer.fcmToken != null && customer.fcmToken!.isNotEmpty) {
        SendNotification.sendOneNotification(
          isSaveNotification: false,
          isBooking: false,
          token: customer.fcmToken!,
          title: employee!.fullNameString(),
          body: messageController.value.text.trim(),
          payload: {"bookingId": ticket.id, "customerId": customer.id, "senderId": FireStoreUtils.getCurrentUid(), "type": "support_message"},
        );
      }
    } else if (ticket.type == Constant.typeDriver) {
      DriverUserModel? driverUserModel = await FireStoreUtils.getDriverByDriverID(ticket.userId.toString());
      if (driverUserModel != null && driverUserModel.fcmToken != null && driverUserModel.fcmToken!.isNotEmpty) {
        SendNotification.sendOneNotification(
          isSaveNotification: false,
          isBooking: false,
          token: driverUserModel.fcmToken!,
          title: employee!.fullNameString(),
          body: messageController.value.text.trim(),
          payload: {"bookingId": ticket.id, "driverId": driverUserModel.id, "senderId": FireStoreUtils.getCurrentUid(), "type": "support_message"},
        );
      }
    } else {
      debugPrint("❌ Unknown ticket type: ${ticket.type}");
      return;
    }
    messageController.value.clear();
    debugPrint("✅ Message sent successfully");
  }
}
