import 'package:admin/app/components/custom_button.dart';
import 'package:admin/app/components/custom_text_form_field.dart';
import 'package:admin/app/components/dialog_box.dart';
import 'package:admin/app/constant/constants.dart';
import 'package:admin/app/constant/show_toast.dart';
import 'package:admin/app/utils/app_colors.dart';
import 'package:admin/app/utils/app_them_data.dart';
import 'package:admin/app/utils/dark_theme_provider.dart';
import 'package:admin/app/utils/fire_store_utils.dart';
import 'package:admin/app/utils/responsive.dart';
import 'package:admin/widget/common_ui.dart';
import 'package:admin/widget/container_custom.dart';
import 'package:admin/widget/global_widgets.dart';
import 'package:admin/widget/text_widget.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../routes/app_pages.dart';
import '../controllers/help_reason_controller.dart';

class HelpReasonView extends GetView<HelpReasonController> {
  const HelpReasonView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<HelpReasonController>(
        init: HelpReasonController(),
        builder: (controller) {
          return ContainerCustom(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    ResponsiveWidget.isDesktop(context)
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TextCustom(title: controller.title.value.tr, fontSize: 20, fontFamily: AppThemeData.bold),
                              spaceH(height: 2),
                              Row(children: [
                                GestureDetector(
                                    onTap: () => Get.offAllNamed(Routes.DASHBOARD_SCREEN),
                                    child: TextCustom(title: 'Dashboard'.tr, fontSize: 14, fontFamily: AppThemeData.medium, color: AppThemData.greyShade500)),
                                TextCustom(title: ' / ', fontSize: 14, fontFamily: AppThemeData.medium, color: AppThemData.greyShade500),
                                TextCustom(title: 'Settings'.tr, fontSize: 14, fontFamily: AppThemeData.medium, color: AppThemData.greyShade500),
                                const TextCustom(title: ' / ', fontSize: 14, fontFamily: AppThemeData.medium, color: AppThemData.greyShade500),
                                TextCustom(title: ' ${controller.title.value} '.tr, fontSize: 14, fontFamily: AppThemeData.medium, color: AppThemData.primary500)
                              ])
                            ],
                          )
                        : TextCustom(title: ' ${controller.title.value} '.tr, fontSize: 14, fontFamily: AppThemeData.medium, color: AppThemData.primaryBlack),
                    CustomButtonWidget(
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      buttonTitle: "+ Add Reason".tr,
                      onPress: () {
                        controller.setDefaultData();
                        showDialog(context: context, builder: (context) => const ReasonDialog());
                      },
                    ),
                  ],
                ),
                spaceH(height: 20),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.vertical,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: controller.isLoading.value
                            ? Padding(
                                padding: paddingEdgeInsets(),
                                child: Constant.loader(),
                              )
                            : controller.helpReasonList.isEmpty
                                ? Center(child: TextCustom(title: "No Data available".tr))
                                : DataTable(
                                    horizontalMargin: 20,
                                    columnSpacing: 30,
                                    dataRowMaxHeight: 70,
                                    headingRowHeight: 65,
                                    border: TableBorder.all(
                                      color: themeChange.isDarkTheme() ? AppThemData.greyShade900 : AppThemData.greyShade100,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    headingRowColor: WidgetStateColor.resolveWith((states) => themeChange.isDarkTheme() ? AppThemData.greyShade900 : AppThemData.greyShade100),
                                    columns: [
                                      CommonUI.dataColumnWidget(context,
                                          columnTitle: "Id".tr, width: ResponsiveWidget.isMobile(context) ? 15 : MediaQuery.of(context).size.width * 0.05),
                                      CommonUI.dataColumnWidget(context,
                                          columnTitle: "Title".tr, width: ResponsiveWidget.isMobile(context) ? 220 : MediaQuery.of(context).size.width * 0.18),
                                      CommonUI.dataColumnWidget(context,
                                          columnTitle: "Description".tr, width: ResponsiveWidget.isMobile(context) ? 220 : MediaQuery.of(context).size.width * 0.3),
                                      CommonUI.dataColumnWidget(context, columnTitle: "Type".tr, width: 100),
                                      CommonUI.dataColumnWidget(context, columnTitle: "Allow Image Upload".tr, width: 100),
                                      CommonUI.dataColumnWidget(context,
                                          columnTitle: "Actions".tr, width: ResponsiveWidget.isMobile(context) ? 70 : MediaQuery.of(context).size.width * 0.10),
                                    ],
                                    rows: controller.helpReasonList
                                        .map((reason) => DataRow(cells: [
                                              DataCell(TextCustom(
                                                title: "${controller.helpReasonList.indexWhere((element) => element == reason) + 1}",
                                              )),
                                              DataCell(
                                                TextCustom(title: reason.reason.toString()),
                                              ),
                                              DataCell(
                                                Container(
                                                    width: ResponsiveWidget.isMobile(context) ? 220 : MediaQuery.of(context).size.width * 0.3,
                                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                    child: TextCustom(title: reason.description.toString(), maxLine: 3, textAlign: TextAlign.start)),
                                              ),
                                              DataCell(
                                                TextCustom(
                                                  title: reason.type == "customer"
                                                      ? "Customer"
                                                      : reason.type == "driver"
                                                          ? "Driver"
                                                          : "-",
                                                  textAlign: TextAlign.center,
                                                ),
                                              ),
                                              DataCell(
                                                Transform.scale(
                                                  scale: 0.8,
                                                  child: CupertinoSwitch(
                                                    activeTrackColor: AppThemData.primary500,
                                                    value: reason.allowImageUpload ?? false,
                                                    onChanged: (value) async {
                                                      if (Constant.isDemo) {
                                                        DialogBox.demoDialogBox();
                                                      } else {
                                                        Constant.waitingLoader();
                                                        reason.allowImageUpload = value;
                                                        await FireStoreUtils.updateHelpReason(reason);
                                                        Get.back();
                                                        controller.getData();
                                                      }
                                                    },
                                                  ),
                                                ),
                                              ),
                                              DataCell(
                                                Row(
                                                  children: [
                                                    InkWell(
                                                        onTap: () {
                                                          controller.isEditing.value = true;
                                                          controller.helpReasonModel.value.id = reason.id;
                                                          controller.reasonController.value.text = reason.reason ?? "";
                                                          controller.descriptionController.value.text = reason.description ?? "";
                                                          controller.selectedUserType.value = reason.type == "driver" ? "Driver" : "Customer";
                                                          controller.isImageUpload.value = reason.allowImageUpload ?? false;
                                                          showDialog(context: context, builder: (_) => const ReasonDialog());
                                                        },
                                                        child: SvgPicture.asset("assets/icons/ic_edit.svg", height: 16)),
                                                    spaceW(width: 20),
                                                    InkWell(
                                                      onTap: () async {
                                                        bool confirmDelete = await DialogBox.showConfirmationDeleteDialog(context);
                                                        if (confirmDelete) {
                                                          await controller.removeReason(reason);
                                                          controller.getData();
                                                        }
                                                      },
                                                      child: SvgPicture.asset("assets/icons/ic_delete.svg", height: 16),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ]))
                                        .toList(),
                                  ),
                      ),
                    ),
                  ),
                )
              ],
            ),
          );
        });
  }
}

class ReasonDialog extends StatelessWidget {
  const ReasonDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    HelpReasonController controller = Get.find<HelpReasonController>();
    return CustomDialog(
      controller: controller,
      title: controller.title.value,
      widgetList: [
        CustomTextFormField(
          title: "Title *".tr,
          controller: controller.reasonController.value,
          hintText: 'Enter Title',
        ),
        spaceH(),
        CustomTextFormField(
          title: "Description *".tr,
          controller: controller.descriptionController.value,
          hintText: 'Enter Description',
          maxLine: 3,
        ),
        spaceH(),
        Row(
          children: [
            Expanded(
                child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextCustom(
                  title: "User Type".tr,
                  fontSize: 14,
                ),
                spaceH(height: 10),
                Obx(
                  () => DropdownButtonFormField(
                    isExpanded: true,
                    dropdownColor: themeChange.isDarkTheme() ? AppThemData.greyShade950 : AppThemData.greyShade50,
                    style: TextStyle(
                      fontFamily: AppThemeData.medium,
                      color: themeChange.isDarkTheme() ? AppThemData.textBlack : AppThemData.textGrey,
                    ),
                    hint: TextCustom(title: "Select User Type".tr),
                    onChanged: (String? userType) {
                      controller.selectedUserType.value = userType ?? "Customer";
                    },
                    initialValue: controller.selectedUserType.value,
                    icon: const Icon(Icons.keyboard_arrow_down_outlined),
                    items: controller.userType.map<DropdownMenuItem<String>>((String value) {
                      return DropdownMenuItem(
                          value: value,
                          child: TextCustom(
                            title: value,
                            fontFamily: AppThemeData.regular,
                            fontSize: 16,
                            color: themeChange.isDarkTheme() ? AppThemData.greyShade100 : AppThemData.greyShade800,
                          ));
                    }).toList(),
                    decoration: Constant.DefaultInputDecoration(context),
                  ),
                ),
              ],
            )),
            spaceW(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextCustom(
                    title: "Allow Image Upload".tr,
                    fontSize: 14,
                  ),
                  Obx(
                    () => Transform.scale(
                      scale: 0.8,
                      child: CupertinoSwitch(
                        activeTrackColor: AppThemData.primary500,
                        value: controller.isImageUpload.value,
                        onChanged: (value) {
                          controller.isImageUpload.value = value;
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        )
      ],
      bottomWidgetList: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            CustomButtonWidget(
              buttonTitle: "Close".tr,
              buttonColor: themeChange.isDarkTheme() ? AppThemData.greyShade900 : AppThemData.greyShade100,
              onPress: () {
                controller.setDefaultData();
                Navigator.pop(context);
              },
            ),
            spaceW(),
            CustomButtonWidget(
              buttonTitle: "Save".tr,
              onPress: () {
                if (Constant.isDemo) {
                  DialogBox.demoDialogBox();
                } else {
                  if (controller.reasonController.value.text.trim().isEmpty) {
                    ShowToastDialog.errorToast("Reason is Required.".tr);
                    return;
                  }
                  if (controller.descriptionController.value.text.trim().isEmpty) {
                    ShowToastDialog.errorToast("Description is Required.".tr);
                    return;
                  }
                  controller.isEditing.value ? controller.updateReason() : controller.addReason();
                  Navigator.pop(context);
                }
              },
            ),
          ],
        ),
      ],
    );
  }
}
