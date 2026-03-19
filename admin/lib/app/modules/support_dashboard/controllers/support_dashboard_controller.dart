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

class SupportDashboardController extends GetxController {
  GlobalKey<ScaffoldState> scaffoldKeyDrawer = GlobalKey<ScaffoldState>();

  RxBool isLoading = true.obs;
  RxBool isOnline = true.obs;

  RxString title = "Support Dashboard".obs;
  RxString titleDialog = "Support Ticket Details".obs;

  RxInt allTickets = 0.obs;
  RxInt allPending = 0.obs;
  RxInt todayPending = 0.obs;
  RxInt todayActive = 0.obs;

  Rx<EmployeeModel> employeeModel = EmployeeModel().obs;
  Rx<HelpSupportModel> supportTicketModel = HelpSupportModel().obs;

  RxList<HelpSupportModel> supportTicketList = <HelpSupportModel>[].obs;
  RxList<HelpSupportModel> allSupportTicketList = <HelpSupportModel>[].obs;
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
    totalItemPerPage.value = Constant.numOfPageIemList.first;
    initData();
    super.onInit();
  }

  Future<void> initData() async {
    try {
      await getUserProfile();
      await fetchAllTickets();
      reasonList.value = await FireStoreUtils.getHelpReason();
    } catch (e) {
      log("Error during initData: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getUserProfile() async {
    try {
      await FireStoreUtils.getEmployeeByEmployeeId(FireStoreUtils.getCurrentUid().toString()).then(
        (value) {
          if (value != null) {
            employeeModel.value = value;
            isOnline.value = value.isOnline!;
          }
        },
      );
    } catch (e) {
      log("Error in get Employee Profile :$e");
    }
  }

  Future<void> fetchAllTickets() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);

    Query query = FirebaseFirestore.instance.collection(CollectionName.helpSupportTicket);

    if (employeeModel.value.roleId == Constant.supportRoleId) {
      query = query.where('employeeId', isEqualTo: employeeModel.value.id);
    }

    query.snapshots().listen((event) {
      final fetchedTickets = event.docs.map((e) => HelpSupportModel.fromJson(e.data() as Map<String, dynamic>)).toList();

      /// ✅ STORE ALL TICKETS
      allSupportTicketList.value = fetchedTickets;

      /// ✅ TOTAL COUNTS (ALL)
      allTickets.value = fetchedTickets.length;
      allPending.value = fetchedTickets.where((t) => t.status == SupportTicketStatus.ticketPending).length;

      /// ✅ FILTER ONLY TODAY FOR DASHBOARD
      supportTicketList.value = fetchedTickets.where((t) {
        bool isToday = t.openAt != null && t.openAt!.toDate().isAfter(startOfDay);
        bool isRelevantStatus = t.status == SupportTicketStatus.ticketPending || t.status == SupportTicketStatus.ticketActive;

        return isToday && isRelevantStatus;
      }).toList();

      todayPending.value = supportTicketList.where((t) => t.status == SupportTicketStatus.ticketPending).length;

      todayActive.value = supportTicketList.where((t) => t.status == SupportTicketStatus.ticketActive).length;

      supportTicketList.sort((a, b) => (b.openAt ?? Timestamp.now()).compareTo(a.openAt ?? Timestamp.now()));

      setPagination(totalItemPerPage.value);

      log("✅ Tickets refreshed");
    });
  }

  bool get hasActiveTickets {
    return allSupportTicketList.any((t) => t.status == SupportTicketStatus.ticketActive);
  }

  bool hasOtherActiveTickets(String currentTicketId) {
    return allSupportTicketList.any((t) => t.status == SupportTicketStatus.ticketActive && t.id != currentTicketId);
  }

  Future<void> toggleOnlineStatus() async {
    try {
      if (isOnline.value && hasActiveTickets) {
        ShowToastDialog.errorToast("You have active tickets. Please close them before going offline.".tr);
        return;
      }
      isOnline.toggle();
      if (Constant.employeeModel != null) {
        Constant.employeeModel!.isOnline = isOnline.value;
      }
      await FireStoreUtils.fireStore.collection(CollectionName.admin).doc(Constant.employeeModel!.id).update({'isOnline': isOnline.value});
      debugPrint("🟢 Agent online status: ${isOnline.value}");
    } catch (e) {
      debugPrint("❌ Failed to update online status: $e");
      ShowToastDialog.errorToast("Failed to update online status");
      isOnline.toggle();
    }
  }

  String getIssueDescription(String issueName) {
    try {
      final reason = reasonList.firstWhere((element) => element.reason == issueName);

      return reason.description ?? "";
    } catch (e) {
      return "";
    }
  }

  void setPagination(String page) {
    totalItemPerPage.value = page;
    int itemsPerPage = (page == 'All') ? (supportTicketList.isEmpty ? 1 : supportTicketList.length) : int.parse(page);

    totalPage.value = (supportTicketList.length / itemsPerPage).ceil();
    if (totalPage.value == 0) totalPage.value = 1;

    if (currentPage.value > totalPage.value) currentPage.value = 1;

    startIndex.value = (currentPage.value - 1) * itemsPerPage;
    endIndex.value = (startIndex.value + itemsPerPage) > supportTicketList.length ? supportTicketList.length : (startIndex.value + itemsPerPage);

    if (supportTicketList.isNotEmpty) {
      currentPageTickets.value = supportTicketList.sublist(startIndex.value, endIndex.value);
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

    EmployeeModel? employee = await FireStoreUtils.getEmployeeByEmployeeId(ticket.employeeId.toString());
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

  Future<void> removeTicket(HelpSupportModel bookingModel) async {
    await FireStoreUtils.fireStore.collection(CollectionName.helpSupportTicket).doc(bookingModel.id).delete().then((value) {
      ShowToastDialog.successToast("Ticket deleted.".tr);
      initData();
    }).catchError((error) {
      ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
    });
  }
}
