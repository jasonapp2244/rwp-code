import 'package:admin/app/components/custom_button.dart';
import 'package:admin/app/components/custom_text_form_field.dart';
import 'package:admin/app/components/dialog_box.dart';
import 'package:admin/app/components/menu_widget.dart';
import 'package:admin/app/constant/constants.dart';
import 'package:admin/app/constant/show_toast.dart';
import 'package:admin/app/modules/roles/controllers/roles_controller.dart';
import 'package:admin/app/utils/app_colors.dart';
import 'package:admin/app/utils/app_them_data.dart';
import 'package:admin/app/utils/dark_theme_provider.dart';
import 'package:admin/app/utils/responsive.dart';
import 'package:admin/widget/common_ui.dart';
import 'package:admin/widget/container_custom.dart';
import 'package:admin/widget/global_widgets.dart';
import 'package:admin/widget/text_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:provider/provider.dart';

import '../../../routes/app_pages.dart';

class RolesView extends GetView<RolesController> {
  const RolesView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<RolesController>(
      init: RolesController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: themeChange.isDarkTheme() ? AppThemData.greyShade950 : AppThemData.greyShade50,
          appBar: CommonUI.appBarCustom(themeChange: themeChange, scaffoldKey: controller.scaffoldKeyDrawer, context: context),
          drawer: Drawer(
            width: 270,
            backgroundColor: themeChange.isDarkTheme() ? AppThemData.primaryBlack : AppThemData.primaryWhite,
            child: const MenuWidget(),
          ),
          body: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (ResponsiveWidget.isDesktop(context)) ...{const MenuWidget()},
              Expanded(
                child: Padding(
                  padding: paddingEdgeInsets(),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.start, crossAxisAlignment: CrossAxisAlignment.start, children: [
                      ContainerCustom(
                        child: Column(children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  TextCustom(title: controller.title.value.tr, fontSize: 20, fontFamily: AppThemeData.bold),
                                  spaceH(height: 2),
                                  Row(children: [
                                    InkWell(
                                        onTap: () => Get.offAllNamed(Routes.DASHBOARD_SCREEN),
                                        child: TextCustom(title: "Dashboard".tr, fontSize: 14, fontFamily: AppThemeData.medium, color: AppThemData.greyShade500)),
                                    const TextCustom(title: ' / ', fontSize: 14, fontFamily: AppThemeData.medium, color: AppThemData.greyShade500),
                                    TextCustom(title: ' ${controller.title.value.tr} ', fontSize: 14, fontFamily: AppThemeData.medium, color: AppThemData.primary500)
                                  ])
                                ],
                              ),
                              if (Constant.checkPermission("Roles", "isCreate"))
                                CustomButtonWidget(
                                  padding: const EdgeInsets.symmetric(horizontal: 22),
                                  buttonTitle: "+ Add Role".tr,
                                  onPress: () {
                                    controller.setDefaultData();
                                    showDialog(context: context, builder: (context) => const RoleDialog());
                                  },
                                ),
                            ],
                          ),
                          spaceH(height: 20),
                          controller.isLoading.value
                              ? Padding(
                                  padding: paddingEdgeInsets(),
                                  child: Constant.loader(),
                                )
                              : SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                        minWidth: MediaQuery.of(context).size.width -
                                            (ResponsiveWidget.isDesktop(context) ? 320 : 0) -
                                            paddingEdgeInsets().left -
                                            paddingEdgeInsets().right),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: controller.roleList.isEmpty
                                          ? Center(child: TextCustom(title: "No Data available".tr))
                                          : DataTable(
                                              horizontalMargin: 20,
                                              columnSpacing: 30,
                                              dataRowMaxHeight: 65,
                                              headingRowHeight: 65,
                                              border: TableBorder.all(
                                                color: themeChange.isDarkTheme() ? AppThemData.greyShade900 : AppThemData.greyShade100,
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              headingRowColor:
                                                  WidgetStateColor.resolveWith((states) => themeChange.isDarkTheme() ? AppThemData.greyShade900 : AppThemData.greyShade100),
                                              columns: [
                                                CommonUI.dataColumnWidget(context,
                                                    columnTitle: "Id".tr, width: ResponsiveWidget.isMobile(context) ? 15 : MediaQuery.of(context).size.width * 0.07),
                                                CommonUI.dataColumnWidget(context,
                                                    columnTitle: "Role".tr, width: ResponsiveWidget.isMobile(context) ? 220 : MediaQuery.of(context).size.width * 0.40),
                                                if (Constant.checkPermission("Roles", "isView") ||
                                                    Constant.checkPermission("Roles", "isUpdate") ||
                                                    Constant.checkPermission("Roles", "isDelete"))
                                                  CommonUI.dataColumnWidget(context,
                                                      columnTitle: "Actions".tr, width: ResponsiveWidget.isMobile(context) ? 70 : MediaQuery.of(context).size.width * 0.10),
                                              ],
                                              rows: controller.roleList
                                                  .map((role) => DataRow(cells: [
                                                        DataCell(TextCustom(title: "${controller.roleList.indexWhere((element) => element == role) + 1}")),
                                                        DataCell(TextCustom(title: role.roleTitle.toString())),
                                                        if (Constant.checkPermission("Roles", "isView") ||
                                                            Constant.checkPermission("Roles", "isUpdate") ||
                                                            Constant.checkPermission("Roles", "isDelete"))
                                                          DataCell(
                                                            Container(
                                                              alignment: Alignment.center,
                                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                              child: Row(
                                                                mainAxisAlignment: MainAxisAlignment.start,
                                                                children: [
                                                                  if (Constant.checkPermission("Roles", "isView"))
                                                                    InkWell(
                                                                      onTap: () async {
                                                                        controller.loadExistingPermissions(role);
                                                                        showDialog(
                                                                          context: context,
                                                                          builder: (_) => const ViewRoleDialog(),
                                                                        );
                                                                      },
                                                                      child: TextCustom(
                                                                        title: "Permissions",
                                                                        fontSize: 16,
                                                                        color: AppThemData.primary500,
                                                                        isUnderLine: true,
                                                                      ),
                                                                    ).paddingOnly(right: 20),
                                                                  if (role.isEdit == true && role.roleTitle!.toLowerCase() != "support") ...[
                                                                    if (Constant.checkPermission("Roles", "isUpdate"))
                                                                      InkWell(
                                                                        onTap: () {
                                                                          controller.isEditing.value = true;
                                                                          controller.selectedRole.value = role;
                                                                          controller.roleNameController.value.text = role.roleTitle ?? "";

                                                                          showDialog(context: context, builder: (context) => const RoleDialog());
                                                                        },
                                                                        child: SvgPicture.asset("assets/icons/ic_edit.svg", color: AppThemData.greyShade400, height: 16, width: 16),
                                                                      ).paddingOnly(right: 20),
                                                                    if (Constant.checkPermission("Roles", "isDelete"))
                                                                      InkWell(
                                                                        onTap: () {
                                                                          if (Constant.isDemo) {
                                                                            DialogBox.demoDialogBox();
                                                                          } else {
                                                                            controller.removeRole(role);
                                                                            controller.getData();
                                                                          }
                                                                        },
                                                                        child: SvgPicture.asset("assets/icons/ic_delete.svg", height: 16, width: 16),
                                                                      ),
                                                                  ]
                                                                ],
                                                              ),
                                                            ),
                                                          ),
                                                      ]))
                                                  .toList()),
                                    ),
                                  ),
                                )
                        ]),
                      )
                    ]),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class RoleDialog extends StatelessWidget {
  const RoleDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);

    return GetX<RolesController>(
      init: RolesController(),
      builder: (controller) {
        return CustomDialog(
          title: controller.title.value,
          widgetList: [
            Row(
              children: [
                Expanded(child: CustomTextFormField(hintText: "Enter Role Name".tr, controller: controller.roleNameController.value, title: "Reason *".tr)),
              ],
            ),
          ],
          bottomWidgetList: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CustomButtonWidget(
                  buttonTitle: "Close".tr,
                  buttonColor: themeChange.isDarkTheme() ? AppThemData.greyShade700 : AppThemData.greyShade300,
                  textColor: themeChange.isDarkTheme() ? AppThemData.primaryWhite : AppThemData.primaryBlack,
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
                      if (controller.roleNameController.value.text.trim().isNotEmpty) {
                        controller.isEditing.value ? controller.updateRole() : controller.addRole();
                        controller.setDefaultData();
                        Navigator.pop(context);
                      } else {
                        ShowToastDialog.errorToast("All fields are required.".tr);
                      }
                    }
                  },
                ),
              ],
            ),
          ],
          controller: controller,
        );
      },
    );
  }
}

class ViewRoleDialog extends StatelessWidget {
  const ViewRoleDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<RolesController>(
        init: RolesController(),
        builder: (controller) {
          return Dialog(
            backgroundColor: themeChange.isDarkTheme() ? AppThemData.greyShade950 : AppThemData.greyShade50,
            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8.0))),
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: MediaQuery.of(context).size.width * .6,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                borderRadius: const BorderRadius.only(topLeft: Radius.circular(8.0), topRight: Radius.circular(8.0)),
                                color: themeChange.isDarkTheme() ? AppThemData.greyShade900 : AppThemData.greyShade100,
                              ),
                              child: TextCustom(title: "Role & Permissions ( ${controller.selectedRole.value!.roleTitle} )", textAlign: TextAlign.start, fontSize: 18))
                          .expand(),
                    ],
                  ),
                  spaceH(height: 16),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.vertical,
                        child: Center(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: DataTable(
                                horizontalMargin: 20,
                                columnSpacing: 30,
                                dataRowMaxHeight: 65,
                                headingRowHeight: 65,
                                border: TableBorder.all(
                                  color: themeChange.isDarkTheme() ? AppThemData.greyShade800 : AppThemData.greyShade100,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                columns: [
                                  CommonUI.dataColumnWidget(context,
                                      columnTitle: "PAGE".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.14),
                                  CommonUI.dataColumnWidget(context,
                                      columnTitle: "Create".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.08),
                                  CommonUI.dataColumnWidget(context,
                                      columnTitle: "Update".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.08),
                                  CommonUI.dataColumnWidget(context,
                                      columnTitle: "Delete".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.08),
                                  CommonUI.dataColumnWidget(context,
                                      columnTitle: "View".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.08),
                                ],
                                rows: controller.pages.map((page) {
                                  final perm = controller.permissionMap[page];

                                  return DataRow(cells: [
                                    DataCell(TextCustom(title: page, fontSize: 14)),
                                    DataCell(Center(
                                      child: Checkbox(
                                        activeColor: AppThemData.primary500,
                                        value: perm!.isCreate ?? false,
                                        onChanged: (val) {
                                          if (Constant.checkPermission("Roles", "isUpdate") == false) {
                                            ShowToastDialog.errorToast("You don't have permission to perform this action".tr);
                                            return;
                                          }
                                          controller.togglePermission(page, 'create', val!);
                                        },
                                      ),
                                    )),
                                    DataCell(Center(
                                      child: Checkbox(
                                        activeColor: AppThemData.primary500,
                                        value: perm.isUpdate ?? false,
                                        onChanged: (val) => controller.togglePermission(page, 'update', val!),
                                      ),
                                    )),
                                    DataCell(Center(
                                      child: Checkbox(
                                          activeColor: AppThemData.primary500,
                                          value: perm.isDelete ?? false,
                                          onChanged: (val) {
                                            if (Constant.checkPermission("Roles", "isUpdate") == false) {
                                              ShowToastDialog.errorToast("You don't have permission to perform this action".tr);
                                              return;
                                            }
                                            controller.togglePermission(page, 'delete', val!);
                                          }),
                                    )),
                                    DataCell(Center(
                                      child: Checkbox(
                                          activeColor: AppThemData.primary500,
                                          value: perm.isView ?? false,
                                          onChanged: (val) {
                                            if (Constant.checkPermission("Roles", "isUpdate") == false) {
                                              ShowToastDialog.errorToast("You don't have permission to perform this action".tr);
                                              return;
                                            }
                                            controller.togglePermission(page, 'view', val!);
                                          }),
                                    )),
                                  ]);
                                }).toList(),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      CustomButtonWidget(
                        buttonTitle: "Close".tr,
                        buttonColor: themeChange.isDarkTheme() ? AppThemData.greyShade700 : AppThemData.greyShade300,
                        textColor: themeChange.isDarkTheme() ? AppThemData.primaryWhite : AppThemData.primaryBlack,
                        onPress: () {
                          Navigator.pop(context);
                        },
                      ),
                      if (controller.selectedRole.value!.isEdit == true) ...[
                        spaceW(),
                        if (Constant.checkPermission("Roles", "isUpdate"))
                          CustomButtonWidget(
                            buttonTitle: "Save".tr,
                            onPress: () {
                              if (Constant.isDemo) {
                                DialogBox.demoDialogBox();
                              } else {
                                controller.savePermissions();
                                Navigator.pop(context);
                              }
                            },
                          ),
                      ],
                    ],
                  ).paddingOnly(bottom: 24, right: 24),
                ],
              ),
            ),
          );
        });
  }
}
