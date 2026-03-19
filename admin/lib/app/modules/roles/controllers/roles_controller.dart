import 'package:admin/app/constant/collection_name.dart';
import 'package:admin/app/constant/constants.dart';
import 'package:admin/app/constant/show_toast.dart';
import 'package:admin/app/models/role_permission_model.dart';
import 'package:admin/app/utils/fire_store_utils.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class RolesController extends GetxController {
  GlobalKey<ScaffoldState> scaffoldKeyDrawer = GlobalKey<ScaffoldState>();

  RxBool isLoading = true.obs;
  RxString title = "All Role".tr.obs;
  RxBool isEditing = false.obs;
  RxString editingValue = "".obs;
  Rx<RolePermissionModel?> selectedRole = Rx<RolePermissionModel?>(null);
  RxList<RolePermissionModel> roleList = <RolePermissionModel>[].obs;
  Rx<TextEditingController> roleNameController = TextEditingController().obs;

  RxList<String> pages = [
    "Dashboard",
    "Customer",
    "Driver",
    "Approval Pending Driver",
    "Online Drivers",
    "Roles",
    "Employees",
    "SOS Alerts",
    "Services",
    "Cab Booking History",
    "InterCity Ride History",
    "Parcel Ride History",
    "Rental Ride History",
    "Rental Packages",
    "Zones",
    "OnBoarding Screens",
    "Push Notifications",
    "Vehicle Types",
    "Vehicle Brands",
    "Vehicle Models",
    "Subscription Plans",
    "Help & Support",
    "Payout Requests",
    "Banners",
    "Offers",
    "Documents",
    "Email Templates",
    "Settings",
  ].obs;
  var permissionMap = <String, PermissionModel>{}.obs;

  @override
  void onInit() {
    getData();
    resetToDefault();
    super.onInit();
  }

  Future<void> getData() async {
    await FireStoreUtils.fireStore.collection(CollectionName.rolePermissions).get().then((value) {
      roleList.clear();
      for (var doc in value.docs) {
        roleList.add(RolePermissionModel.fromJson(doc.data()));
      }
    });
    isLoading.value = false;
  }

  void setDefaultData() {
    roleNameController.value.text = "";
    editingValue.value = "";
    isEditing.value = false;
    title.value = "Role Settings".tr;
  }

  Future<void> addRole() async {
    try {
      String id = Constant.getUuid();

      RolePermissionModel model = RolePermissionModel(
        id: id,
        roleTitle: roleNameController.value.text.trim(),
        permissions: _defaultPermissions(),
      );

      await FireStoreUtils.addRole(model);
      ShowToastDialog.successToast("Role added".tr);
    } finally {
      clearForm();
      getData();
    }
  }

  Future<void> updateRole() async {
    if (selectedRole.value == null) return;

    selectedRole.value!.roleTitle = roleNameController.value.text.trim();

    await FireStoreUtils.addRole(selectedRole.value!);

    ShowToastDialog.successToast("Role updated".tr);
    clearForm();
    getData();
  }

  List<PermissionModel> _defaultPermissions() {
    return pages
        .map((e) => PermissionModel(
              title: e,
              isCreate: false,
              isUpdate: false,
              isDelete: false,
              isView: false,
            ))
        .toList();
  }

  void clearForm() {
    roleNameController.value.clear();
    selectedRole.value = null;
    isEditing.value = false;
  }

  void resetToDefault() {
    for (var page in pages) {
      permissionMap[page] = PermissionModel(
        title: page,
        isCreate: false,
        isUpdate: false,
        isDelete: false,
        isView: false,
      );
    }
  }

  bool isAdminRole(String roleName) {
    return roleName.toLowerCase() == "admin";
  }

  void loadExistingPermissions(RolePermissionModel role) {
    selectedRole.value = role;
    permissionMap.clear();
    for (var page in pages) {
      permissionMap[page] = PermissionModel(
        title: page,
        isCreate: false,
        isUpdate: false,
        isDelete: false,
        isView: false,
      );
    }

    if (isAdminRole(role.roleTitle ?? "")) {
      for (var page in pages) {
        permissionMap[page] = PermissionModel(
          title: page,
          isCreate: true,
          isUpdate: true,
          isDelete: true,
          isView: true,
        );
      }
      permissionMap.refresh();
      return;
    }
    for (var perm in role.permissions ?? []) {
      if (perm.title != null && pages.contains(perm.title)) {
        permissionMap[perm.title!] = perm;
      }
    }

    permissionMap.refresh();
  }

  void togglePermission(String page, String type, bool value) {
    var model = permissionMap[page];
    if (model != null) {
      if (type == 'create') model.isCreate = value;
      if (type == 'update') model.isUpdate = value;
      if (type == 'delete') model.isDelete = value;
      if (type == 'view') model.isView = value;
      permissionMap.refresh();
    }
  }

  Future<void> savePermissions() async {
    if (selectedRole.value == null) return;
    if (isAdminRole(selectedRole.value!.roleTitle ?? "")) {
      ShowToastDialog.errorToast("Admin permissions cannot be modified".tr);
      return;
    }

    try {
      selectedRole.value!.permissions = permissionMap.values.toList();

      await FirebaseFirestore.instance.collection(CollectionName.rolePermissions).doc(selectedRole.value!.id).set(selectedRole.value!.toJson(), SetOptions(merge: true));

      ShowToastDialog.successToast("Permissions updated successfully".tr);
    } catch (e) {
      ShowToastDialog.errorToast("Error: $e");
    }
  }

  Future<void> removeRole(RolePermissionModel permissionModel) async {
    await FirebaseFirestore.instance.collection(CollectionName.rolePermissions).doc(permissionModel.id).delete().then((value) {
      ShowToastDialog.successToast("${permissionModel.roleTitle} is deleted...!".tr);
    }).catchError((error) {
      ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
    });
    getData();
  }
}
