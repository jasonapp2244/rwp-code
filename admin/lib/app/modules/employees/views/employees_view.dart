import 'dart:io';

import 'package:admin/app/components/custom_button.dart';
import 'package:admin/app/components/custom_text_form_field.dart';
import 'package:admin/app/components/dialog_box.dart';
import 'package:admin/app/components/menu_widget.dart';
import 'package:admin/app/components/network_image_widget.dart';
import 'package:admin/app/constant/constants.dart';
import 'package:admin/app/constant/show_toast.dart';
import 'package:admin/app/models/employee_model.dart';
import 'package:admin/app/models/role_permission_model.dart';
import 'package:admin/app/utils/app_colors.dart';
import 'package:admin/app/utils/app_them_data.dart';
import 'package:admin/app/utils/dark_theme_provider.dart';
import 'package:admin/app/utils/fire_store_utils.dart';
import 'package:admin/app/utils/responsive.dart';
import 'package:admin/widget/common_ui.dart';
import 'package:admin/widget/container_custom.dart';
import 'package:admin/widget/global_widgets.dart';
import 'package:admin/widget/text_widget.dart';
import 'package:admin/widget/web_pagination.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:provider/provider.dart';

import '../../../routes/app_pages.dart';
import '../controllers/employees_controller.dart';

class EmployeesView extends GetView<EmployeesController> {
  const EmployeesView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<EmployeesController>(
      init: EmployeesController(),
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
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  TextCustom(title: controller.title.value.tr, fontSize: 20, fontFamily: AppThemeData.bold),
                                  spaceH(height: 2),
                                  Row(children: [
                                    InkWell(
                                        onTap: () => Get.offAllNamed(Routes.DASHBOARD_SCREEN),
                                        child: TextCustom(title: "Dashboard".tr, fontSize: 14, fontFamily: AppThemeData.medium, color: AppThemData.greyShade500)),
                                    const TextCustom(title: ' / ', fontSize: 14, fontFamily: AppThemeData.medium, color: AppThemData.greyShade500),
                                    TextCustom(title: ' ${controller.title.value.tr} ', fontSize: 14, fontFamily: AppThemeData.medium, color: AppThemData.primary500)
                                  ])
                                ]),
                                Row(
                                  children: [
                                    SizedBox(
                                      width: 120,
                                      child: Obx(
                                        () => DropdownButtonFormField(
                                          borderRadius: BorderRadius.circular(15),
                                          isExpanded: true,
                                          style: TextStyle(
                                            fontFamily: AppThemeData.medium,
                                            color: themeChange.isDarkTheme() ? AppThemData.greyShade100 : AppThemData.greyShade800,
                                          ),
                                          dropdownColor: themeChange.isDarkTheme() ? AppThemData.greyShade900 : AppThemData.greyShade50,
                                          onChanged: (String? searchType) {
                                            controller.selectedSearchType.value = searchType ?? "Name".tr;
                                            controller.getSearchType();
                                          },
                                          initialValue: controller.selectedSearchType.value,
                                          items: controller.searchType.map<DropdownMenuItem<String>>((String value) {
                                            return DropdownMenuItem(
                                              value: value,
                                              child: TextCustom(
                                                title: value.tr,
                                                fontFamily: AppThemeData.regular,
                                                fontSize: 16,
                                                color: themeChange.isDarkTheme() ? AppThemData.greyShade100 : AppThemData.greyShade800,
                                              ),
                                            );
                                          }).toList(),
                                          decoration: Constant.DefaultInputDecoration(context),
                                        ),
                                      ),
                                    ),
                                    spaceW(),
                                    SizedBox(
                                      height: 41,
                                      width: ResponsiveWidget.isDesktop(context) ? MediaQuery.of(context).size.width * 0.15 : 200,
                                      child: CustomTextFormField(
                                        hintText: "Search here".tr,
                                        controller: controller.searchController.value,
                                        onSubmit: (value) async {
                                          if (controller.isSearchEnable.value) {
                                            await FireStoreUtils.countSearchEmployee(controller.searchController.value.text, controller.selectedSearchTypeForData.value);
                                            controller.setPagination(controller.totalItemPerPage.value);
                                            controller.isSearchEnable.value = false;
                                          } else {
                                            controller.searchController.value.text = "";
                                            controller.getEmployee();
                                            controller.isSearchEnable.value = true;
                                          }
                                        },
                                        suffix: IconButton(
                                          onPressed: () async {
                                            if (controller.isSearchEnable.value) {
                                              await FireStoreUtils.countSearchEmployee(controller.searchController.value.text, controller.selectedSearchTypeForData.value);
                                              controller.setPagination(controller.totalItemPerPage.value);
                                              controller.isSearchEnable.value = false;
                                            } else {
                                              controller.searchController.value.text = "";
                                              controller.getEmployee();
                                              controller.isSearchEnable.value = true;
                                            }
                                          },
                                          icon: Icon(
                                            controller.isSearchEnable.value ? Icons.search : Icons.clear,
                                          ),
                                        ),
                                      ),
                                    ),
                                    spaceW(),
                                    NumberOfRowsDropDown(
                                      controller: controller,
                                    ),
                                    if (Constant.checkPermission("Employees", "isCreate"))
                                      CustomButtonWidget(
                                          buttonTitle: "+ Add Employee".tr,
                                          onPress: () {
                                            controller.setDefaultData();
                                            showDialog(context: context, builder: (context) => const AddEmployee());
                                          }),
                                  ],
                                )
                              ],
                            ),
                            spaceH(height: 20),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: controller.isLoading.value
                                    ? Padding(
                                        padding: paddingEdgeInsets(),
                                        child: Constant.loader(),
                                      )
                                    : controller.currentPageUser.isEmpty
                                        ? Center(child: TextCustom(title: "No Data available".tr))
                                        : DataTable(
                                            horizontalMargin: 20,
                                            columnSpacing: 30,
                                            dataRowMaxHeight: 65,
                                            headingRowHeight: 65,
                                            border: TableBorder.all(
                                              color: themeChange.isDarkTheme() ? AppThemData.greyShade800 : AppThemData.greyShade100,
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            headingRowColor:
                                                WidgetStateColor.resolveWith((states) => themeChange.isDarkTheme() ? AppThemData.greyShade800 : AppThemData.greyShade100),
                                            columns: [
                                              CommonUI.dataColumnWidget(context, columnTitle: "Profile Image".tr, width: 150),
                                              CommonUI.dataColumnWidget(context,
                                                  columnTitle: "Name".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.12),
                                              CommonUI.dataColumnWidget(context,
                                                  columnTitle: "Email".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.15),
                                              CommonUI.dataColumnWidget(context,
                                                  columnTitle: "Mobile Number".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.12),
                                              CommonUI.dataColumnWidget(context,
                                                  columnTitle: "Role".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.12),
                                              CommonUI.dataColumnWidget(context, columnTitle: "Created At".tr, width: 220),
                                              CommonUI.dataColumnWidget(context,
                                                  columnTitle: "Status".tr, width: ResponsiveWidget.isMobile(context) ? 100 : MediaQuery.of(context).size.width * 0.06),
                                              if (Constant.checkPermission("Employees", "isView") ||
                                                  Constant.checkPermission("Employees", "isUpdate") ||
                                                  Constant.checkPermission("Employees", "isDelete"))
                                                CommonUI.dataColumnWidget(context,
                                                    columnTitle: "Action".tr, width: ResponsiveWidget.isMobile(context) ? 100 : MediaQuery.of(context).size.width * 0.08)
                                            ],
                                            rows: controller.currentPageUser
                                                .map((employeeModel) => DataRow(cells: [
                                                      DataCell(
                                                        Container(
                                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                          child: NetworkImageWidget(
                                                            imageUrl: '${employeeModel.profilePic}',
                                                            height: 37,
                                                            width: 37,
                                                          ),
                                                        ),
                                                      ),
                                                      DataCell(InkWell(
                                                          onTap: () async {
                                                            if (Constant.checkPermission("Employees", "isView") == false) {
                                                              ShowToastDialog.errorToast("You don't have permission to perform this action".tr);
                                                              return;
                                                            }
                                                            showDialog(
                                                              context: context,
                                                              builder: (context) => employeeDetailsDialog(context, employeeModel, controller),
                                                            );
                                                          },
                                                          child: TextCustom(title: employeeModel.fullNameString()))),
                                                      DataCell(
                                                        TextCustom(
                                                          title: Constant.isDemo == true
                                                              ? Constant.maskEmail(email: employeeModel.email.toString())
                                                              : (employeeModel.email == null || employeeModel.email!.isEmpty)
                                                                  ? "N/A"
                                                                  : employeeModel.email.toString(),
                                                        ),
                                                      ),
                                                      DataCell(TextCustom(
                                                        title: Constant.maskMobileNumber(
                                                            countryCode: employeeModel.countryCode.toString(), mobileNumber: employeeModel.phoneNumber.toString()),
                                                      )),
                                                      DataCell(FutureBuilder(
                                                        future: FireStoreUtils.getRoleByRoleId(employeeModel.roleId.toString()),
                                                        builder: (context, snapshot) {
                                                          if (!snapshot.hasData) {
                                                            return Container();
                                                          }
                                                          RolePermissionModel role = snapshot.data ?? RolePermissionModel();
                                                          return Row(
                                                            mainAxisSize: MainAxisSize.min,
                                                            children: [
                                                              TextCustom(
                                                                title: role.roleTitle != null && role.roleTitle!.isNotEmpty ? role.roleTitle.toString() : "N/A".tr,
                                                              ),
                                                            ],
                                                          );
                                                        },
                                                      )),
                                                      DataCell(TextCustom(title: employeeModel.createdAt == null ? '' : Constant.timestampToDateTime(employeeModel.createdAt!))),
                                                      DataCell(
                                                        Transform.scale(
                                                          scale: 0.8,
                                                          child: CupertinoSwitch(
                                                            activeTrackColor: AppThemData.primary500,
                                                            value: employeeModel.isActive ?? false,
                                                            onChanged: (value) async {
                                                              if (Constant.isDemo) {
                                                                DialogBox.demoDialogBox();
                                                              } else {
                                                                Constant.waitingLoader();
                                                                if (Constant.checkPermission("Employees", "isUpdate") == false) {
                                                                  ShowToastDialog.errorToast("You don't have permission to perform this action".tr);
                                                                  return;
                                                                }
                                                                employeeModel.isActive = value;
                                                                await FireStoreUtils.updateEmployee(employeeModel);
                                                                Get.back();
                                                                controller.getEmployee();
                                                              }
                                                            },
                                                          ),
                                                        ),
                                                      ),
                                                      if (Constant.checkPermission("Employees", "isView") ||
                                                          Constant.checkPermission("Employees", "isUpdate") ||
                                                          Constant.checkPermission("Employees", "isDelete"))
                                                        DataCell(Container(
                                                          alignment: Alignment.center,
                                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                          child: Row(
                                                            mainAxisAlignment: MainAxisAlignment.start,
                                                            children: [
                                                              if (Constant.checkPermission("Employees", "isView"))
                                                                InkWell(
                                                                  onTap: () async {
                                                                    showDialog(
                                                                      context: context,
                                                                      builder: (context) => employeeDetailsDialog(context, employeeModel, controller),
                                                                    );
                                                                  },
                                                                  child: SvgPicture.asset(
                                                                    "assets/icons/ic_eye.svg",
                                                                    color: AppThemData.greyShade400,
                                                                    height: 16,
                                                                    width: 16,
                                                                  ),
                                                                ).paddingOnly(right: 20),
                                                              if (Constant.checkPermission("Employees", "isUpdate"))
                                                                InkWell(
                                                                  onTap: () {
                                                                    showDialog(context: context, builder: (context) => AddEmployee(userModel: employeeModel, isEditing: true));
                                                                  },
                                                                  child: SvgPicture.asset("assets/icons/ic_edit.svg",
                                                                      color: themeChange.isDarkTheme() ? AppThemData.greyShade400 : AppThemData.greyShade500,
                                                                      height: 16,
                                                                      width: 16),
                                                                ).paddingOnly(right: 20),
                                                              if (Constant.checkPermission("Employees", "isDelete"))
                                                                InkWell(
                                                                  onTap: () async {
                                                                    if (Constant.isDemo) {
                                                                      DialogBox.demoDialogBox();
                                                                    } else {
                                                                      bool confirmDelete = await DialogBox.showConfirmationDeleteDialog(context);
                                                                      if (confirmDelete) {
                                                                        await controller.removeEmployee(employeeModel);
                                                                        controller.getEmployee();
                                                                      }
                                                                    }
                                                                  },
                                                                  child: SvgPicture.asset("assets/icons/ic_delete.svg", height: 16, width: 16),
                                                                ),
                                                            ],
                                                          ),
                                                        )),
                                                    ]))
                                                .toList()),
                              ),
                            ),
                            spaceH(),
                            ResponsiveWidget.isMobile(context)
                                ? Visibility(
                                    visible: controller.totalPage.value > 1,
                                    child: SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: [
                                          WebPagination(
                                            currentPage: controller.currentPage.value,
                                            totalPage: controller.totalPage.value,
                                            displayItemCount: controller.pageValue("5"),
                                            onPageChanged: (page) {
                                              controller.currentPage.value = page;
                                              controller.setPagination(controller.totalItemPerPage.value);
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                : Visibility(
                                    visible: controller.totalPage.value > 1,
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        Align(
                                          alignment: Alignment.centerRight,
                                          child: WebPagination(
                                              currentPage: controller.currentPage.value,
                                              totalPage: controller.totalPage.value,
                                              displayItemCount: controller.pageValue("5"),
                                              onPageChanged: (page) {
                                                controller.currentPage.value = page;
                                                controller.setPagination(controller.totalItemPerPage.value);
                                              }),
                                        )
                                      ],
                                    ),
                                  ),
                          ],
                        ),
                      )
                    ]),
                  ),
                ))
              ],
            ));
      },
    );
  }

  Dialog employeeDetailsDialog(BuildContext context, EmployeeModel employee, EmployeesController controller) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return Dialog(
      backgroundColor: themeChange.isDarkTheme() ? AppThemData.greyShade950 : AppThemData.greyShade50,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8.0))),
      alignment: Alignment.topCenter,
      child: SizedBox(
        width: 600,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.only(topLeft: Radius.circular(8.0), topRight: Radius.circular(8.0)),
                      color: themeChange.isDarkTheme() ? AppThemData.greyShade900 : AppThemData.greyShade100,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextCustom(title: 'Employee Details'.tr, fontSize: 18),
                        InkWell(
                          onTap: () {
                            Navigator.pop(context);
                          },
                          child: Icon(
                            Icons.close,
                            size: 25,
                            color: themeChange.isDarkTheme() ? AppThemData.primaryWhite : AppThemData.primaryBlack,
                          ),
                        )
                      ],
                    )).expand(),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                      child: NetworkImageWidget(
                    imageUrl: employee.profilePic.toString(),
                    height: 150.h,
                    width: 100.w,
                    fit: BoxFit.fill,
                  )),
                  12.height,
                  Container(
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8), border: Border.all(color: themeChange.isDarkTheme() ? AppThemData.greyShade700 : AppThemData.greyShade200)),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                          child: Row(
                            children: [
                              Text(
                                "Id".tr,
                                style: TextStyle(
                                    fontSize: 14, color: themeChange.isDarkTheme() ? AppThemData.greyShade300 : AppThemData.greyShade600, fontFamily: AppThemeData.medium),
                              ).expand(),
                              TextCustom(
                                title: "# ${employee.id}",
                                color: themeChange.isDarkTheme() ? AppThemData.greyShade25 : AppThemData.greyShade950,
                                fontSize: 16,
                                fontFamily: AppThemeData.medium,
                              )
                            ],
                          ),
                        ),
                        Divider(
                          color: themeChange.isDarkTheme() ? AppThemData.greyShade700 : AppThemData.greyShade200,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          child: Row(
                            children: [
                              Text(
                                "Name".tr,
                                style: TextStyle(
                                    fontSize: 14, color: themeChange.isDarkTheme() ? AppThemData.greyShade300 : AppThemData.greyShade600, fontFamily: AppThemeData.medium),
                              ).expand(),
                              TextCustom(
                                title: employee.fullNameString(),
                                color: themeChange.isDarkTheme() ? AppThemData.greyShade50 : AppThemData.greyShade950,
                                fontSize: 16,
                                fontFamily: AppThemeData.medium,
                              ),
                            ],
                          ),
                        ),
                        Divider(
                          color: themeChange.isDarkTheme() ? AppThemData.greyShade700 : AppThemData.greyShade200,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          child: Row(
                            children: [
                              Text(
                                "Email".tr,
                                style: TextStyle(
                                    fontSize: 14, color: themeChange.isDarkTheme() ? AppThemData.greyShade300 : AppThemData.greyShade600, fontFamily: AppThemeData.medium),
                              ).expand(),
                              TextCustom(
                                title: employee.email.toString(),
                                color: themeChange.isDarkTheme() ? AppThemData.greyShade50 : AppThemData.greyShade950,
                                fontSize: 16,
                                fontFamily: AppThemeData.medium,
                              ),
                            ],
                          ),
                        ),
                        Divider(
                          color: themeChange.isDarkTheme() ? AppThemData.greyShade700 : AppThemData.greyShade200,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          child: Row(
                            children: [
                              Text(
                                "Phone Number".tr,
                                style: TextStyle(
                                    fontSize: 14, color: themeChange.isDarkTheme() ? AppThemData.greyShade300 : AppThemData.greyShade600, fontFamily: AppThemeData.medium),
                              ).expand(),
                              TextCustom(
                                title: "${employee.countryCode} ${employee.phoneNumber}",
                                color: themeChange.isDarkTheme() ? AppThemData.greyShade50 : AppThemData.greyShade950,
                                fontSize: 16,
                                fontFamily: AppThemeData.medium,
                              ),
                            ],
                          ),
                        ),
                        Divider(
                          color: themeChange.isDarkTheme() ? AppThemData.greyShade700 : AppThemData.greyShade200,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          child: Row(
                            children: [
                              Text(
                                "Role".tr,
                                style: TextStyle(
                                    fontSize: 14, color: themeChange.isDarkTheme() ? AppThemData.greyShade300 : AppThemData.greyShade600, fontFamily: AppThemeData.medium),
                              ).expand(),
                              TextCustom(
                                title: controller.getRoleName(employee.roleId),
                                color: themeChange.isDarkTheme() ? AppThemData.greyShade50 : AppThemData.greyShade950,
                                fontSize: 16,
                                fontFamily: AppThemeData.medium,
                              ),
                            ],
                          ),
                        ),
                        Divider(
                          color: themeChange.isDarkTheme() ? AppThemData.greyShade700 : AppThemData.greyShade200,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          child: Row(
                            children: [
                              Text(
                                "Created At".tr,
                                style: TextStyle(
                                    fontSize: 14, color: themeChange.isDarkTheme() ? AppThemData.greyShade300 : AppThemData.greyShade600, fontFamily: AppThemeData.medium),
                              ).expand(),
                              TextCustom(
                                title: Constant.timestampToDateTime(employee.createdAt!),
                                color: themeChange.isDarkTheme() ? AppThemData.greyShade50 : AppThemData.greyShade950,
                                fontSize: 16,
                                fontFamily: AppThemeData.medium,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8)
                      ],
                    ),
                  ),
                  12.height,
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

class AddEmployee extends StatelessWidget {
  final EmployeeModel? userModel;
  final bool isEditing;

  const AddEmployee({super.key, this.userModel, this.isEditing = false});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    final controller = Get.put(EmployeesController());
    if (isEditing == true && userModel != null) {
      controller.getArgument(userModel!);
    }
    return GetX<EmployeesController>(builder: (_) {
      return CustomDialog(
        width: MediaQuery.of(context).size.width * 0.6,
        title: controller.isEditing.value == true ? "Edit User".tr : "Add User".tr,
        widgetList: [
          spaceH(height: 24),
          Center(
            child: controller.isEditing.value == true
                ? InkWell(
                    onTap: () async {
                      if (Constant.isDemo) {
                        DialogBox.demoDialogBox();
                      } else {
                        ImagePicker picker = ImagePicker();
                        final img = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
                        if (img != null) {
                          final allowedExtensions = ['jpg', 'jpeg', 'png'];
                          String fileExtension = img.name.split('.').last.toLowerCase();

                          if (!allowedExtensions.contains(fileExtension)) {
                            ShowToastDialog.errorToast("Invalid file type. Please select a .jpg, .jpeg, or .png image.".tr);
                            return;
                          }
                          File imageFile = File(img.path);
                          controller.imageController.value.text = img.name;
                          controller.imagePath.value = imageFile;
                          controller.mimeType.value = "${img.mimeType}";
                        }
                      }
                    },
                    child: Container(
                        height: 0.18.sh,
                        width: 0.30.sw,
                        decoration: BoxDecoration(
                          color: themeChange.isDarkTheme() ? AppThemData.greyShade900 : AppThemData.greyShade100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: NetworkImageWidget(
                            imageUrl: controller.imagePath.value.path.isEmpty ? controller.imageURL.value : controller.imagePath.value.path,
                            height: 124.h,
                            fit: BoxFit.contain,
                          ),
                        )))
                : InkWell(
                    onTap: () async {
                      if (Constant.isDemo) {
                        DialogBox.demoDialogBox();
                      } else {
                        ImagePicker picker = ImagePicker();
                        final img = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
                        if (img != null) {
                          final allowedExtensions = ['jpg', 'jpeg', 'png'];
                          String fileExtension = img.name.split('.').last.toLowerCase();

                          if (!allowedExtensions.contains(fileExtension)) {
                            ShowToastDialog.errorToast("Invalid file type. Please select a .jpg, .jpeg, or .png image.".tr);
                            return;
                          }
                          File imageFile = File(img.path);
                          controller.imageController.value.text = img.name;
                          controller.imagePath.value = imageFile;
                          controller.mimeType.value = "${img.mimeType}";
                        }
                      }
                    },
                    child: Container(
                        height: 0.18.sh,
                        width: 0.30.sw,
                        decoration: BoxDecoration(
                          color: themeChange.isDarkTheme() ? AppThemData.greyShade900 : AppThemData.greyShade100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: controller.imagePath.value.path.isNotEmpty
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: CachedNetworkImage(
                                  imageUrl: controller.imagePath.value.path,
                                  height: 124.h,
                                  fit: BoxFit.contain,
                                ),
                              )
                            : Padding(
                                padding: paddingEdgeInsets(),
                                child: Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.file_upload_outlined,
                                        color: AppThemData.greyShade500,
                                      ),
                                      spaceH(height: 16),
                                      TextCustom(
                                        title: "Upload the Employee Profile".tr,
                                        maxLine: 2,
                                        color: themeChange.isDarkTheme() ? AppThemData.primaryWhite : AppThemData.primaryBlack,
                                        fontFamily: AppThemeData.regular,
                                      ),
                                      TextCustom(
                                        title: "image must be a .jpg, .jpeg".tr,
                                        maxLine: 1,
                                        fontSize: 12,
                                        color: AppThemData.primary500,
                                        fontFamily: AppThemeData.regular,
                                      ),
                                    ],
                                  ),
                                ),
                              ))),
          ),
          spaceH(height: 16),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextFormField(hintText: "Enter First Name".tr, title: "First Name".tr, controller: controller.firstNameController.value).expand(),
              spaceW(width: 20),
              CustomTextFormField(hintText: "Enter Last Name".tr, title: "Last Name".tr, controller: controller.lastNameController.value).expand(),
            ],
          ),
          spaceH(height: 16),
          Row(
            children: [
              MobileNumberTextField(
                controller: controller.phoneNumberController.value,
                countryCode: controller.countryCode.value,
                onPress: () {},
                title: "Phone Number".tr,
                readOnly: controller.isEditing.value == true ? true : false,
                countyPickerEnabled: controller.isEditing.value == true ? false : true,
                onCountryCodeChanged: (value) {
                  controller.countryCode.value = value;
                },
              ).expand(),
              spaceW(width: 20),
              CustomTextFormField(
                hintText: "Enter Email".tr,
                title: "Email".tr,
                controller: controller.emailController.value,
                validator: (value) => Constant.validateEmail(value),
                isReadOnly: controller.isEditing.value == true ? true : false,
              ).expand(),
            ],
          ),
          controller.isEditing.value != true
              ? Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomTextFormField(
                        hintText: "Enter Password".tr,
                        title: "Password".tr,
                        isReadOnly: controller.isEditing.value == true ? true : false,
                        controller: controller.passwordController.value,
                        validator: (value) => Constant.validatePassword(value),
                        obscureText: controller.isPasswordVisible.value,
                        suffix: Icon(
                          controller.isPasswordVisible.value ? Icons.visibility_off : Icons.visibility,
                          color: AppThemData.greyShade500,
                        ).onTap(() {
                          controller.isPasswordVisible.value = !controller.isPasswordVisible.value;
                        }),
                      ).expand(),
                      spaceW(width: 20),
                      CustomTextFormField(
                        hintText: "Enter Confirm Password".tr,
                        title: "Confirm Password".tr,
                        isReadOnly: controller.isEditing.value == true ? true : false,
                        controller: controller.confirmPasswordController.value,
                        validator: (value) => Constant.validatePassword(value),
                        obscureText: controller.isConfirmPasswordVisible.value,
                        suffix: Icon(
                          controller.isConfirmPasswordVisible.value ? Icons.visibility_off : Icons.visibility,
                          color: AppThemData.greyShade500,
                        ).onTap(() {
                          controller.isConfirmPasswordVisible.value = !controller.isConfirmPasswordVisible.value;
                        }),
                      ).expand(),
                    ],
                  ),
                )
              : SizedBox(),
          spaceH(height: 16),
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextCustom(
                    title: "Role".tr,
                    fontSize: 14,
                  ),
                  spaceH(height: 10),
                  Obx(
                    () => DropdownButtonFormField<RolePermissionModel>(
                      isExpanded: true,
                      onChanged: (value) {
                        controller.selectedRole.value = value!;
                      },
                      initialValue: controller.selectedRole.value.id == null ? null : controller.selectedRole.value,
                      items: controller.roleList.map((item) {
                        return DropdownMenuItem<RolePermissionModel>(
                          value: item,
                          child: Text(
                            item.roleTitle.toString(),
                            style: TextStyle(
                              fontFamily: AppThemeData.regular,
                              fontSize: 14,
                              color: themeChange.isDarkTheme() ? AppThemData.greyShade200 : AppThemData.greyShade800,
                            ),
                          ),
                        );
                      }).toList(),
                      validator: (value) => value != null ? null : "This field required".tr,
                      icon: const Icon(Icons.keyboard_arrow_down_outlined),
                      elevation: 0,
                      hint: TextCustom(title: "Select Role".tr, fontSize: 14, fontFamily: AppThemeData.regular),
                      dropdownColor: themeChange.isDarkTheme() ? AppThemData.primaryBlack : AppThemData.greyShade100,
                      decoration: Constant.DefaultInputDecoration(context),
                    ),
                  ),
                ],
              ).expand(),
              spaceW(width: 20),
              SizedBox().expand()
            ],
          ),
          spaceH(height: 16),
        ],
        bottomWidgetList: [
          CustomButtonWidget(
            buttonTitle: "Close".tr,
            buttonColor: themeChange.isDarkTheme() ? AppThemData.greyShade700 : AppThemData.greyShade400,
            onPress: () {
              Navigator.pop(context);
            },
          ),
          spaceW(),
          CustomButtonWidget(
            buttonTitle: "Save".tr,
            buttonColor: AppThemData.primary500,
            onPress: () {
              if (Constant.isDemo) {
                DialogBox.demoDialogBox();
              } else {
                if (controller.firstNameController.value.text.trim().isEmpty) {
                  return ShowToastDialog.errorToast("Please Enter First Name..".tr);
                }
                if (controller.lastNameController.value.text.trim().isEmpty) {
                  return ShowToastDialog.errorToast("Please Enter Last Name..".tr);
                }
                if (controller.isEditing.value != true && controller.phoneNumberController.value.text.trim().isEmpty) {
                  return ShowToastDialog.errorToast("Please Enter Phone Number..".tr);
                }
                if (controller.isEditing.value != true && controller.emailController.value.text.trim().isEmpty) {
                  return ShowToastDialog.errorToast("Please Enter Email..".tr);
                }
                if (controller.isEditing.value != true && controller.passwordController.value.text.trim().isEmpty) {
                  return ShowToastDialog.errorToast("Please Enter Password..".tr);
                }
                if (controller.isEditing.value != true && controller.passwordController.value.text.trim().length < 6) {
                  return ShowToastDialog.errorToast("Password must be at least 6 characters".tr);
                }

                if (controller.isEditing.value != true && controller.passwordController.value.text.trim() != controller.confirmPasswordController.value.text.trim()) {
                  return ShowToastDialog.errorToast("Passwords do not match. Please Enter Same Password.".tr);
                }

                if (controller.selectedRole.value.id == null) {
                  return ShowToastDialog.errorToast("Please Select Role..".tr);
                }

                Navigator.pop(context);
                controller.isEditing.value == true ? controller.updateEmployee() : controller.addEmployee();
              }
            },
          ),
        ],
      );
    });
  }
}
