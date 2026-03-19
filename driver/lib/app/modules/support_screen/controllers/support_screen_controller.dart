import 'dart:developer';

import 'package:driver/app/models/help_support_model.dart';
import 'package:driver/utils/fire_store_utils.dart';
import 'package:get/get.dart';

class SupportScreenController extends GetxController {
  RxBool isLoading = true.obs;
  RxList<HelpSupportModel> supportTickets = <HelpSupportModel>[].obs;

  @override
  void onInit() {
    getAllTickets();
    super.onInit();
  }

  Future<void> getAllTickets() async {
    try {
      isLoading.value = true;

      final tickets = await FireStoreUtils.getAllSupportTickets();
      if (tickets != null) {
        supportTickets.value = tickets;
        log("Fetched ${supportTickets.length} completed tickets.");
      }
    } catch (e) {
      log("Error fetching completed tickets: $e");
    } finally {
      isLoading.value = false;
    }
  }
// RxList<SupportTicketModel> supportTicketList = <SupportTicketModel>[].obs;
// RxBool isLoading = true.obs;
//
// @override
// void onInit() {
//   getData();
//   super.onInit();
// }
//
// Future<void> getData() async {
//   isLoading.value = true;
//   final tickets = await FireStoreUtils.getSupportTicket(FirebaseAuth.instance.currentUser!.uid);
//   supportTicketList.value = tickets;
//   isLoading.value = false;
// }
}
