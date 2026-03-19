import 'dart:developer';
import 'dart:io';

// ignore_for_file: depend_on_referenced_packages
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:driver/app/models/booking_model.dart';
import 'package:driver/app/models/help_support_model.dart';
import 'package:driver/app/models/intercity_model.dart';
import 'package:driver/app/models/parcel_model.dart';
import 'package:driver/app/models/rental_booking_model.dart';
import 'package:driver/constant/booking_status.dart';
import 'package:driver/constant/constant.dart';
import 'package:driver/constant_widgets/show_toast_dialog.dart';
import 'package:driver/utils/fire_store_utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class CreateSupportTicketController extends GetxController {
  RxBool isLoading = true.obs;

  Rx<TextEditingController> issueController = TextEditingController().obs;
  Rx<HelpSupportModel> supportModel = HelpSupportModel().obs;
  Rx<BookingModel> bookingModel = BookingModel().obs;
  Rx<IntercityModel> intercityModel = IntercityModel().obs;
  Rx<ParcelModel> parcelModel = ParcelModel().obs;
  Rx<RentalBookingModel> rentalModel = RentalBookingModel().obs;
  RxString rideType = "".obs;

  RxList<String> supportImages = <String>[].obs;
  final ImagePicker imagePicker = ImagePicker();

  @override
  void onInit() {
    getArguments();
    super.onInit();
  }

  Future<void> getArguments() async {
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
      final issueTitle = argumentData["issueTitle"] ?? "";
      issueController.value.text = issueTitle;
    }
  }

  Future<void> saveHelpSupportChat() async {
    ShowToastDialog.showLoader("Please wait".tr);
    if (supportImages.isNotEmpty && !Constant.hasValidUrl(supportImages[0])) {
      supportImages.value = await Constant.uploadSupportImage(supportImages);
    }

    supportModel.value.id = Constant.getUuid();
    supportModel.value.issue = issueController.value.text;
    supportModel.value.bookingId = rideType.value == "cab"
        ? bookingModel.value.id.toString()
        : rideType.value == "intercity"
            ? intercityModel.value.id.toString()
            : rideType.value == "parcel"
                ? parcelModel.value.id.toString()
                : rentalModel.value.id.toString();
    supportModel.value.userId = FireStoreUtils.getCurrentUid();
    supportModel.value.rideType = rideType.value;
    supportModel.value.photo = supportImages;
    supportModel.value.status = SupportTicketStatus.ticketPending;
    supportModel.value.openAt = Timestamp.now();
    supportModel.value.type = Constant.typeDriver;

    try {
      await FireStoreUtils.addHelpSupportTicket(supportModel.value);
      ShowToastDialog.closeLoader();
      ShowToastDialog.showToast("Support Ticket Saved".tr);
      Get.back(result: true);
    } catch (error) {
      ShowToastDialog.closeLoader();
      ShowToastDialog.showToast("Something Went Wrong!".tr);
    }
  }

  Future pickMultipleImages({String? source}) async {
    try {
      if (source == "Camera") {
        XFile? image = await imagePicker.pickImage(source: ImageSource.camera, imageQuality: 80);
        if (image == null) return;
        Get.back();

        Uint8List? compressedBytes = await FlutterImageCompress.compressWithFile(
          image.path,
          quality: 50,
        );
        File compressedFile = File(image.path);
        await compressedFile.writeAsBytes(compressedBytes!);
        Get.back();

        supportImages.add(compressedFile.path);
      } else {
        List<XFile>? images = await imagePicker.pickMultiImage();
        if (images.isEmpty) return;

        for (var image in images) {
          Uint8List? compressedBytes = await FlutterImageCompress.compressWithFile(
            image.path,
            quality: 50,
          );
          File compressedFile = File(image.path);
          await compressedFile.writeAsBytes(compressedBytes!);
          supportImages.add(compressedFile.path);
        }
      }
    } on PlatformException catch (e) {
      ShowToastDialog.showToast("Failed to Pick : \n $e");
    }
  }
// Rx<GlobalKey<FormState>> formKey = GlobalKey<FormState>().obs;
//
// RxList<SupportReasonModel> supportReasonList = <SupportReasonModel>[].obs;
// Rx<SupportReasonModel> selectedSupportTitle = SupportReasonModel().obs;
//
// Rx<TextEditingController> subjectController = TextEditingController().obs;
// Rx<TextEditingController> descriptionController = TextEditingController().obs;
//
// @override
// void onInit() {
//   getData();
//   super.onInit();
// }
//
// Future<void> getData() async {
//   supportReasonList.value = await FireStoreUtils.getSupportReason();
// }
//
// Rx<SupportTicketModel> supportTicketModel = SupportTicketModel().obs;
//
// Future<void> saveSupportTicket() async {
//   if (formKey.value.currentState!.validate()) {
//     ShowToastDialog.showLoader("Please Wait..".tr);
//     if (supportImages.isNotEmpty && !Constant.hasValidUrl(supportImages[0])) {
//       supportImages.value = await Constant.uploadSupportImage(supportImages);
//     }
//     supportTicketModel.value.id = Constant.getRandomString(16);
//     supportTicketModel.value.title = selectedSupportTitle.value.reason;
//     supportTicketModel.value.subject = subjectController.value.text;
//     supportTicketModel.value.description = descriptionController.value.text;
//     supportTicketModel.value.userId = FirebaseAuth.instance.currentUser!.uid;
//     supportTicketModel.value.attachments = supportImages;
//     supportTicketModel.value.status = "pending";
//     supportTicketModel.value.createAt = Timestamp.now();
//     supportTicketModel.value.updateAt = Timestamp.now();
//     supportTicketModel.value.type = "driver";
//     try {
//       await FireStoreUtils.addSupportTicket(supportTicketModel.value);
//       Get.back(result: true);
//       ShowToastDialog.closeLoader();
//       ShowToastDialog.showToast("Support Ticket Saved".tr);
//     } catch (error) {
//       ShowToastDialog.closeLoader();
//       ShowToastDialog.showToast("Something went wrong!".tr);
//     }
//   }
// }
//
// RxList<String> supportImages = <String>[].obs;
// final ImagePicker imagePicker = ImagePicker();
//
// Future pickMultipleImages({String? source}) async {
//   try {
//     if (source == "Camera") {
//       XFile? image = await imagePicker.pickImage(source: ImageSource.camera, imageQuality: 80);
//       if (image == null) return;
//       Get.back();
//
//       // Compress the image using flutter_image_compress
//       Uint8List? compressedBytes = await FlutterImageCompress.compressWithFile(
//         image.path,
//         quality: 50,
//       );
//       File compressedFile = File(image.path);
//       await compressedFile.writeAsBytes(compressedBytes!);
//       supportImages.add(compressedFile.path);
//     } else {
//       List<XFile>? images = await imagePicker.pickMultiImage();
//       if (images.isEmpty) return;
//       for (var image in images) {
//         Uint8List? compressedBytes = await FlutterImageCompress.compressWithFile(
//           image.path,
//           quality: 50,
//         );
//         File compressedFile = File(image.path);
//         await compressedFile.writeAsBytes(compressedBytes!);
//         supportImages.add(compressedFile.path);
//       }
//     }
//   } on PlatformException catch (e) {
//     ShowToastDialog.showToast("Failed to Pick : \n $e");
//   }
// }
}
