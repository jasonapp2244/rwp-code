// ignore_for_file: depend_on_referenced_packages

import 'dart:io';

import 'package:admin/app/constant/collection_name.dart';
import 'package:admin/app/constant/constants.dart';
import 'package:admin/app/constant/show_toast.dart';
import 'package:admin/app/models/vehicle_type_model.dart';
import 'package:admin/app/models/zone_model.dart';
import 'package:admin/app/utils/fire_store_utils.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class VehicleTypeScreenController extends GetxController {
  GlobalKey<ScaffoldState> scaffoldKeyDrawer = GlobalKey<ScaffoldState>();
  RxString title = "VehicleType".obs;
  RxBool isEnable = false.obs;
  Rx<File> imageFile = File('').obs;
  RxString mimeType = 'image/png'.obs;
  RxBool isLoading = true.obs;
  RxBool isEditing = false.obs;
  RxBool isImageUpdated = false.obs;
  RxString imageURL = "".obs;
  RxString editingId = "".obs;
  Rx<TextEditingController> vehicleTitle = TextEditingController().obs;
  Rx<TextEditingController> person = TextEditingController().obs;
  RxList<VehicleTypeModel> vehicleTypeList = <VehicleTypeModel>[].obs;
  Rx<TextEditingController> vehicleTypeImage = TextEditingController().obs;

  RxList<ZoneModel> zoneList = <ZoneModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    getData();
  }

  void getArgument(VehicleTypeModel vehicleModel) {
    isEditing.value = true;
    editingId.value = vehicleModel.id!;
    imageURL.value = vehicleModel.image!;
    editingId.value = vehicleModel.id!;
    isEnable.value = vehicleModel.isActive!;
    vehicleTitle.value.text = vehicleModel.title!;
    person.value.text = vehicleModel.persons!;
    vehicleTypeImage.value.text = vehicleModel.image!;

    debugPrint("Vehicle model zone charges count: ${vehicleModel.zoneCharges?.length ?? 0}");

    // Map each zone in zoneList
    zoneList.value = zoneList.map((element) {
      debugPrint("Mapping Zone ID: '${element.id}', Name: '${element.name}'");

      // Find corresponding charges by matching trimmed IDs
      ZoneChargesModel? match = vehicleModel.zoneCharges?.firstWhere(
        (zc) => zc.zoneId?.trim() == element.id?.trim(),
        orElse: () {
          debugPrint("No match found for Zone ID '${element.id}', creating default Charges.");
          return ZoneChargesModel(
            zoneId: element.id,
            zoneName: element.name,
            charges: Charges(
              fareMinimumChargesWithinKm: '0',
              farMinimumCharges: '0',
              farePerKm: '0',
              holdCharge: '0',
              minuteCharge: '0',
              incrementOfNightCharge: '0',
            ),
          );
        },
      );

      debugPrint("Matched ZoneChargesModel: ZoneID='${match!.zoneId}', Charges: ${match.charges?.toJson()}");

      // Initialize element.charges with string values (safe)
      element.charges = Charges(
        fareMinimumChargesWithinKm: match.charges?.fareMinimumChargesWithinKm?.toString() ?? '0',
        farMinimumCharges: match.charges?.farMinimumCharges?.toString() ?? '0',
        farePerKm: match.charges?.farePerKm?.toString() ?? '0',
        holdCharge: match.charges?.holdCharge?.toString() ?? '0',
        minuteCharge: match.charges?.minuteCharge?.toString() ?? '0',
        incrementOfNightCharge: match.charges?.incrementOfNightCharge?.toString() ?? '0',
      );

      element.minDistanceController ??= TextEditingController();
      element.minDistanceController!.text = element.charges?.fareMinimumChargesWithinKm ?? '';

      element.minFareController ??= TextEditingController();
      element.minFareController!.text = element.charges?.farMinimumCharges ?? '';

      element.perKmController ??= TextEditingController();
      element.perKmController!.text = element.charges?.farePerKm ?? '';

      element.holdChargeController ??= TextEditingController();
      element.holdChargeController!.text = element.charges?.holdCharge ?? '';

      element.minuteChargeController ??= TextEditingController();
      element.minuteChargeController!.text = element.charges?.minuteCharge ?? '';

      element.nightChargeController ??= TextEditingController();
      element.nightChargeController!.text = element.charges?.incrementOfNightCharge ?? '';

      return element;
    }).toList();

    debugPrint("Zone mapping complete. Total zones: ${zoneList.length}");
  }

  Future<void> getData() async {
    vehicleTypeList.clear();
    List<VehicleTypeModel> data = await FireStoreUtils.getVehicleType();
    vehicleTypeList.addAll(data);
    await getZoneList();
    isLoading.value = false;
  }

  Future<void> getZoneList() async {
    await FireStoreUtils.getActiveZones().then((value) {
      if (value != null) {
        zoneList.clear();
        for (var element in value) {
          element.charges ??= Charges();

          // attach controllers once
          element.minDistanceController = TextEditingController(text: element.charges?.fareMinimumChargesWithinKm ?? '');
          element.minFareController = TextEditingController(text: element.charges?.farMinimumCharges ?? '');
          element.perKmController = TextEditingController(text: element.charges?.farePerKm ?? '');
          element.holdChargeController = TextEditingController(text: element.charges?.holdCharge ?? '');
          element.minuteChargeController = TextEditingController(text: element.charges?.minuteCharge ?? '');
          element.nightChargeController = TextEditingController(text: element.charges?.incrementOfNightCharge ?? '');

          zoneList.add(element);
        }
      }
    });
  }

  Future<void> updateVehicleType() async {
    String docId = editingId.value;
    String vehicleUrl = imageURL.value;
    if (isImageUpdated.value && imageFile.value.path.isNotEmpty) {
      vehicleUrl = await FireStoreUtils.uploadPic(PickedFile(imageFile.value.path), "vehicleTyepImage", docId, mimeType.value);
    }
    List<ZoneChargesModel> updatedZoneCharges = zoneList.map((zone) {
      return ZoneChargesModel(
        zoneId: zone.id,
        zoneName: zone.name,
        charges: zone.charges, // already updated via controllers
      );
    }).toList();

    await FireStoreUtils.updateVehicleType(VehicleTypeModel(
      id: docId,
      image: vehicleUrl,
      isActive: isEnable.value,
      title: vehicleTitle.value.text,
      persons: person.value.text,
      zoneCharges: updatedZoneCharges,
    ));
    await getData();
  }

  Future<void> addVehicleType() async {
    String docId = Constant.getRandomString(20);
    String url = '';
    if (imageFile.value.path.isNotEmpty) {
      url = await FireStoreUtils.uploadPic(PickedFile(imageFile.value.path), "vehicleTyepImage", docId, mimeType.value);
    }
    List<ZoneChargesModel> zoneChargesList = zoneList.map((zone) {
      return ZoneChargesModel(
        zoneId: zone.id,
        zoneName: zone.name,
        charges: zone.charges, // already updated via controllers
      );
    }).toList();

    await FireStoreUtils.addVehicleType(VehicleTypeModel(
      id: docId,
      image: url,
      isActive: isEnable.value,
      title: vehicleTitle.value.text,
      persons: person.value.text,
      zoneCharges: zoneChargesList,
    ));
    await getData();
  }

  Future<void> removeVehicleTypeModel(VehicleTypeModel vehicleTypeModel) async {
    await FirebaseFirestore.instance.collection(CollectionName.vehicleType).doc(vehicleTypeModel.id).delete().then((value) {
      ShowToastDialog.successToast("VehicleType deleted...!".tr);
    }).catchError((error) {
      ShowToastDialog.errorToast("Something went wrong".tr);
    });
    await getData();
  }

  void setDefaultData() {
    vehicleTitle.value.text = "";
    vehicleTypeImage.value.clear();
    person.value.text = "";
    imageFile.value = File('');
    mimeType.value = 'image/png';
    imageURL.value = '';
    editingId.value = '';
    isEditing.value = false;
    isEnable.value = false;
    isImageUpdated.value = false;
    for (var zone in zoneList) {
      zone.charges = Charges();
      zone.minDistanceController?.text = '';
      zone.minFareController?.text = '';
      zone.perKmController?.text = '';
      zone.holdChargeController?.text = '';
      zone.minuteChargeController?.text = '';
      zone.nightChargeController?.text = '';
    }
  }
}
