import 'dart:developer';

import 'package:driver/app/models/booking_model.dart';
import 'package:driver/app/models/help_support_model.dart';
import 'package:driver/app/models/intercity_model.dart';
import 'package:driver/app/models/parcel_model.dart';
import 'package:driver/app/models/rental_booking_model.dart';
import 'package:driver/constant/booking_status.dart';
import 'package:driver/constant/collection_name.dart';
import 'package:driver/constant/constant.dart';
import 'package:driver/utils/fire_store_utils.dart';
import 'package:get/get.dart';

class HelpSupportController extends GetxController {
  RxBool isLoading = true.obs;
  RxSet<int> expandedIndexes = <int>{}.obs;
  RxList<HelpReasonModel> supportReasonList = <HelpReasonModel>[].obs;
  RxList<HelpSupportModel> activeChats = <HelpSupportModel>[].obs;
  RxList<HelpSupportModel> pastChats = <HelpSupportModel>[].obs;
  Rx<BookingModel> bookingModel = BookingModel().obs;
  Rx<IntercityModel> intercityModel = IntercityModel().obs;
  Rx<ParcelModel> parcelModel = ParcelModel().obs;
  Rx<RentalBookingModel> rentalModel = RentalBookingModel().obs;
  RxString rideType = "".obs;
  RxBool isChatAlreadyOpen = false.obs;

  @override
  void onInit() {
    getArguments();
    getData();
    getActiveHelpSupportChats();
    getPastHelpSupportChats();
    super.onInit();
  }

  Future<void> getData() async {
    final value = await FireStoreUtils.getHelpReason();
    supportReasonList.value = value;
  }

  void getArguments() {
    dynamic argumentData = Get.arguments;
    if (argumentData != null) {
      rideType.value = argumentData["type"];
      log("=======> ${rideType.value}");
      if (rideType.value == "cab") {
        bookingModel.value = argumentData["bookingModel"];
      } else if (rideType.value == "intercity") {
        intercityModel.value = argumentData["intercityModel"];
      } else if (rideType.value == "parcel") {
        parcelModel.value = argumentData["parcelModel"];
      } else {
        rentalModel.value = argumentData["rentalModel"];
      }
    }
  }

  void getActiveHelpSupportChats() {
    FireStoreUtils.fireStore
        .collection(CollectionName.helpSupportTicket)
        .where("bookingId",
            isEqualTo: rideType.value == "cab"
                ? bookingModel.value.id.toString()
                : rideType.value == "intercity"
                    ? intercityModel.value.id.toString()
                    : rideType.value == "parcel"
                        ? parcelModel.value.id.toString()
                        : rentalModel.value.id.toString())
        .where("status", whereIn: [SupportTicketStatus.ticketPending, SupportTicketStatus.ticketActive])
        .where("type", isEqualTo: Constant.typeDriver)
        .snapshots()
        .listen((querySnapshot) {
          final list = querySnapshot.docs.map((doc) => HelpSupportModel.fromJson(doc.data())).toList();
          activeChats.value = list;
        });
  }

  void getPastHelpSupportChats() {
    FireStoreUtils.fireStore
        .collection(CollectionName.helpSupportTicket)
        .where("bookingId",
            isEqualTo: rideType.value == "cab"
                ? bookingModel.value.id.toString()
                : rideType.value == "intercity"
                    ? intercityModel.value.id.toString()
                    : rideType.value == "parcel"
                        ? parcelModel.value.id.toString()
                        : rentalModel.value.id.toString())
        .where("status", isEqualTo: SupportTicketStatus.ticketComplete)
        .where("type", isEqualTo: Constant.typeDriver)
        .snapshots()
        .listen((querySnapshot) {
      final list = querySnapshot.docs.map((doc) => HelpSupportModel.fromJson(doc.data())).toList();
      pastChats.value = list;
      log("ListPastChat : ${pastChats.length}");
    });
  }

  void toggleExpand(int index) {
    if (expandedIndexes.contains(index)) {
      expandedIndexes.remove(index);
    } else {
      expandedIndexes.add(index);
    }
  }
}
