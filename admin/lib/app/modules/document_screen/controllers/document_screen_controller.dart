import 'package:admin/app/constant/collection_name.dart';
import 'package:admin/app/constant/constants.dart';
import 'package:admin/app/constant/show_toast.dart';
import 'package:admin/app/models/documents_model.dart';
import 'package:admin/app/modules/document_screen/views/document_screen_view.dart';
import 'package:admin/app/utils/fire_store_utils.dart';
// ignore_for_file: depend_on_referenced_packages
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DocumentScreenController extends GetxController {
  GlobalKey<ScaffoldState> scaffoldKeyDrawer = GlobalKey<ScaffoldState>();
  RxString title = "Document".tr.obs;

  Rx<TextEditingController> documentNameController = TextEditingController().obs;
  Rx<SideAt> documentSide = SideAt.isOneSide.obs;
  RxBool isEditing = false.obs;
  RxBool isLoading = true.obs;
  RxBool isActive = false.obs;
  Rx<String> editingId = "".obs;
  RxList<DocumentsModel> documentsList = <DocumentsModel>[].obs;

  @override
  Future<void> onInit() async {
    super.onInit();
    await fetchDocuments();
  }

  Future<void> fetchDocuments() async {
    try {
      final data = await FireStoreUtils.getDocument();
      if (data.isNotEmpty) {
        documentsList.value = data;
      }
    } catch (e) {
      ShowToastDialog.errorToast('Failed to load documents');
    } finally {
      isLoading.value = false;
    }
  }

  void setDefaultData() {
    documentNameController.value.clear();
    editingId.value = "";
    documentSide.value = SideAt.isOneSide;
    isActive.value = false;
    isEditing.value = false;
  }

  Future<void> updateDocument() async {
    isEditing = true.obs;
    await FireStoreUtils.addDocument(DocumentsModel(
        id: editingId.value,
        isEnable: isActive.value,
        isTwoSide: documentSide.value == SideAt.isTwoSide ? true : false,
        title: documentNameController.value.text));
    await fetchDocuments();
    isEditing = false.obs;
  }

  Future<void> addDocument() async {
    await FireStoreUtils.addDocument(DocumentsModel(
        id: Constant.getRandomString(20),
        isEnable: isActive.value,
        isTwoSide: documentSide.value == SideAt.isTwoSide ? true : false,
        title: documentNameController.value.text));
    await fetchDocuments();
  }

  Future<void> removeDocument(DocumentsModel documentsModel) async {

    await FirebaseFirestore.instance.collection(CollectionName.documents).doc(documentsModel.id).delete().then((value) {
      ShowToastDialog.successToast("Document deleted...!".tr);
    }).catchError((error) {
      ShowToastDialog.errorToast("Something went wrong".tr);
    });
    await fetchDocuments();
  }
}
