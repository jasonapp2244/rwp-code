import 'package:admin/app/constant/collection_name.dart';
import 'package:admin/app/constant/constants.dart';
import 'package:admin/app/constant/show_toast.dart';
import 'package:admin/app/models/help_support_model.dart';
import 'package:admin/app/utils/fire_store_utils.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HelpReasonController extends GetxController {
  RxString title = "Help & Support Reason".tr.obs;

  RxBool isLoading = true.obs;
  RxBool isEditing = false.obs;
  RxBool isImageUpload = false.obs;

  RxList<HelpReasonModel> helpReasonList = <HelpReasonModel>[].obs;
  Rx<HelpReasonModel> helpReasonModel = HelpReasonModel().obs;
  Rx<TextEditingController> reasonController = TextEditingController().obs;
  Rx<TextEditingController> descriptionController = TextEditingController().obs;
  List<String> userType = ["Customer", "Driver"];
  RxString selectedUserType = "Customer".obs;

  @override
  void onInit() {
    getData();
    super.onInit();
  }

  Future<void> getData() async {
    helpReasonList.value = await FireStoreUtils.getHelpReason();
    isLoading.value = false;
  }

  Future<void> addReason() async {
    helpReasonModel.value.id = Constant.getRandomString(20);
    helpReasonModel.value.reason = reasonController.value.text.trim();
    helpReasonModel.value.description = descriptionController.value.text.trim();
    helpReasonModel.value.type = selectedUserType.value.toLowerCase();
    helpReasonModel.value.allowImageUpload = isImageUpload.value;

    await FireStoreUtils.addHelpReason(helpReasonModel.value);
    ShowToastDialog.successToast("Help reason Added.".tr);
    getData();
    setDefaultData();
  }

  Future<void> updateReason() async {
    helpReasonModel.value.reason = reasonController.value.text.trim();
    helpReasonModel.value.description = descriptionController.value.text.trim();
    helpReasonModel.value.type = selectedUserType.value.toLowerCase();
    helpReasonModel.value.allowImageUpload = isImageUpload.value;

    await FireStoreUtils.updateHelpReason(helpReasonModel.value);
    ShowToastDialog.successToast("Help reason Update.".tr);
    getData();
    setDefaultData();
  }

  Future<void> removeReason(HelpReasonModel reasonModel) async {
    await FirebaseFirestore.instance.collection(CollectionName.supportReason).doc(reasonModel.id).delete().then((value) {
      ShowToastDialog.successToast("Support Reason Deleted..".tr);
    }).catchError((error) {
      ShowToastDialog.errorToast("Something went wrong".tr);
    });
  }

  void setDefaultData() {
    reasonController.value.clear();
    descriptionController.value.clear();
    isEditing.value = false;
    selectedUserType.value = "Customer";
    isImageUpload.value = false;
  }
}
