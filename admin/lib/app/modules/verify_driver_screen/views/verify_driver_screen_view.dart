// ignore_for_file: deprecated_member_use, use_build_context_synchronously
import 'package:admin/app/components/custom_button.dart';
import 'package:admin/app/components/menu_widget.dart';
import 'package:admin/app/components/network_image_widget.dart';
import 'package:admin/app/constant/constants.dart';
import 'package:admin/app/constant/show_toast.dart';
import 'package:admin/app/models/documents_model.dart';
import 'package:admin/app/utils/app_colors.dart';
import 'package:admin/app/utils/app_them_data.dart';
import 'package:admin/app/utils/dark_theme_provider.dart';
import 'package:admin/app/utils/fire_store_utils.dart';
import 'package:admin/app/utils/responsive.dart';
import 'package:admin/app/utils/screen_size.dart';
import 'package:admin/widget/common_ui.dart';
import 'package:admin/widget/container_custom.dart';
import 'package:admin/widget/global_widgets.dart';
import 'package:admin/widget/text_widget.dart';
import 'package:admin/widget/web_pagination.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import '../../../routes/app_pages.dart';
import '../controllers/verify_driver_screen_controller.dart';

class VerifyDriverScreenView extends GetView<VerifyDriverScreenController> {
  const VerifyDriverScreenView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<VerifyDriverScreenController>(
      init: VerifyDriverScreenController(),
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
                                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  TextCustom(title: controller.title.value, fontSize: 20, fontFamily: AppThemeData.bold),
                                  spaceH(height: 2),
                                  Row(children: [
                                    GestureDetector(
                                        onTap: () => Get.offAllNamed(Routes.DASHBOARD_SCREEN),
                                        child: TextCustom(title: 'Dashboard'.tr, fontSize: 14, fontFamily: AppThemeData.medium, color: AppThemData.greyShade500)),
                                    const TextCustom(title: ' / ', fontSize: 14, fontFamily: AppThemeData.medium, color: AppThemData.greyShade500),
                                    TextCustom(title: ' ${controller.title.value} ', fontSize: 14, fontFamily: AppThemeData.medium, color: AppThemData.primary500)
                                  ])
                                ]),
                                NumberOfRowsDropDown(
                                  controller: controller,
                                )
                              ],
                            ),
                            spaceH(height: 20),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minWidth:
                                      MediaQuery.of(context).size.width - (ResponsiveWidget.isDesktop(context) ? 320 : 0) - paddingEdgeInsets().left - paddingEdgeInsets().right,
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: controller.isLoading.value
                                      ? Padding(
                                          padding: paddingEdgeInsets(),
                                          child: Constant.loader(),
                                        )
                                      : controller.currentPageVerifyDriver.isEmpty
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
                                                  MaterialStateColor.resolveWith((states) => themeChange.isDarkTheme() ? AppThemData.greyShade800 : AppThemData.greyShade100),
                                              columns: [
                                                CommonUI.dataColumnWidget(context, columnTitle: "Name".tr, width: 150),
                                                CommonUI.dataColumnWidget(context, columnTitle: "Email".tr, width: 200),
                                                CommonUI.dataColumnWidget(context, columnTitle: "Phone Number".tr, width: 200),
                                                CommonUI.dataColumnWidget(context, columnTitle: "Gender".tr, width: 200),
                                                CommonUI.dataColumnWidget(context, columnTitle: "Created At".tr, width: 200),
                                                if (Constant.checkPermission("Approval Pending Driver", "isUpdate"))
                                                  CommonUI.dataColumnWidget(context, columnTitle: "Document Verify".tr, width: 200),
                                              ],
                                              rows: controller.currentPageVerifyDriver
                                                  .map((driverModel) => DataRow(cells: [
                                                        DataCell(TextCustom(title: driverModel.fullName!.isEmpty ? "N/A" : driverModel.fullName.toString())),
                                                        DataCell(TextCustom(title: driverModel.email!.isEmpty ? "N/A" : Constant.maskEmail(email: driverModel.email.toString()))),
                                                        DataCell(TextCustom(
                                                            title:
                                                                Constant.maskMobileNumber(countryCode: driverModel.countryCode.toString(), mobileNumber: driverModel.phoneNumber))),
                                                        DataCell(TextCustom(title: driverModel.gender == "" && driverModel.gender!.isEmpty ? "-" : driverModel.gender.toString())),
                                                        DataCell(TextCustom(title: Constant.timestampToDateTime(driverModel.createdAt!))),
                                                        if (Constant.checkPermission("Approval Pending Driver", "isUpdate"))
                                                          DataCell(
                                                            CustomButtonWidget(
                                                              buttonTitle: "Unverified".tr,
                                                              buttonColor: AppThemData.red500,
                                                              textColor: Colors.white,
                                                              height: 42,
                                                              width: 130,
                                                              onPress: () {
                                                                controller.getArgument(driverModel);
                                                                if (driverModel.verifyDocument != null && driverModel.verifyDocument!.isNotEmpty) {
                                                                  showDialog(context: context, builder: (context) => const VerifyDriverDialog());
                                                                } else {
                                                                  ShowToastDialog.errorToast("Driver has not upload document".tr);
                                                                }
                                                              },
                                                            ),
                                                          ),
                                                      ]))
                                                  .toList()),
                                ),
                              ),
                            ),
                            spaceH(),
                            ResponsiveWidget.isMobile(context)
                                ? SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Visibility(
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
                                        ),
                                      ],
                                    ),
                                  ),
                          ]),
                        )
                      ]),
                    )),
              ),
            ],
          ),
        );
      },
    );
  }
}

class VerifyDriverDialog extends StatelessWidget {
  const VerifyDriverDialog({super.key, data});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetBuilder(
      init: VerifyDriverScreenController(),
      builder: (controller) {
        return SingleChildScrollView(
          child: CustomDialog(
            title: controller.title.value,
            widgetList: [
              SizedBox(
                height: ScreenSize.height(70, context),
                child: ListView(
                  children: [
                    ContainerCustom(
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Container(
                                  alignment: Alignment.center,
                                  padding: const EdgeInsets.symmetric(horizontal: 8),
                                  decoration: const BoxDecoration(shape: BoxShape.circle),
                                  child: NetworkImageWidget(
                                    imageUrl: '${controller.driverUserModel.value.profilePic}',
                                    height: 80,
                                    width: 80,
                                  ),
                                ),
                                TextCustom(title: controller.driverUserModel.value.fullName.toString(), fontSize: 14, fontFamily: AppThemeData.bold),
                                TextCustom(title: Constant.maskEmail(email: controller.driverUserModel.value.email.toString()), fontSize: 14, fontFamily: AppThemeData.bold),
                                TextCustom(
                                    title: Constant.maskMobileNumber(
                                        mobileNumber: controller.driverUserModel.value.phoneNumber.toString(),
                                        countryCode: controller.driverUserModel.value.countryCode.toString()),
                                    fontSize: 14,
                                    fontFamily: AppThemeData.bold),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    spaceH(),
                    if (controller.verifyDocumentList.isNotEmpty) ...{
                      ListView.builder(
                        shrinkWrap: true,
                        itemCount: controller.verifyDocumentList.length,
                        itemBuilder: (context, index) {
                          final verifyDocument = controller.verifyDocumentList[index];
                          return Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: themeChange.isDarkTheme() ? AppThemData.primaryBlack : AppThemData.primaryWhite,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    FutureBuilder<DocumentsModel?>(
                                      future: FireStoreUtils.getDocumentByDocumentId(
                                        verifyDocument.documentId.toString(),
                                      ),
                                      builder: (
                                        BuildContext context,
                                        AsyncSnapshot<DocumentsModel?> snapshot,
                                      ) {
                                        switch (snapshot.connectionState) {
                                          case ConnectionState.waiting:
                                            return const SizedBox();
                                          default:
                                            if (snapshot.hasError) {
                                              return TextCustom(
                                                title: 'Error: ${snapshot.error}',
                                              );
                                            } else {
                                              DocumentsModel documentModel = snapshot.data!;
                                              return TextCustom(
                                                title: documentModel.title.isEmpty ? "N/A".tr : documentModel.title.toString(),
                                                fontSize: 16,
                                                fontFamily: AppThemeData.medium,
                                              );
                                            }
                                        }
                                      },
                                    ),
                                    Obx(
                                      () => SizedBox(
                                        height: 10,
                                        child: Transform.scale(
                                          scale: 0.8,
                                          child: CupertinoSwitch(
                                            activeColor: AppThemData.primary500,
                                            value: controller.verifyDocumentList[index].isVerify ?? false,
                                            onChanged: (value) async {
                                              Constant.waitingLoader();
                                              if (Constant.checkPermission("Approval Pending Driver", "isUpdate") == false) {
                                                ShowToastDialog.errorToast("You don't have permission to perform this action".tr);
                                                return;
                                              }
                                              controller.verifyDocumentList[index] = controller.verifyDocumentList[index].copyWith(
                                                isVerify: value,
                                              );
                                              controller.verifyDocumentList.refresh();
                                              Get.back();
                                            },
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                spaceH(height: 10),
                                Row(
                                  children: [
                                    if (verifyDocument.documentImage != null && verifyDocument.documentImage!.isNotEmpty)
                                      Expanded(
                                        child: InkWell(
                                          onTap: () {
                                            viewURLImage(
                                              verifyDocument.documentImage![0].toString(),
                                            );
                                          },
                                          child: NetworkImageWidget(
                                            imageUrl: verifyDocument.documentImage![0],
                                            borderRadius: 10,
                                            height: 100,
                                          ),
                                        ),
                                      ),
                                    if (verifyDocument.documentImage != null && verifyDocument.documentImage!.length > 1) const SizedBox(width: 12),
                                    if (verifyDocument.documentImage != null && verifyDocument.documentImage!.length > 1)
                                      Expanded(
                                        child: InkWell(
                                          onTap: () {
                                            viewURLImage(
                                              verifyDocument.documentImage![1].toString(),
                                            );
                                          },
                                          child: NetworkImageWidget(
                                            imageUrl: verifyDocument.documentImage![1],
                                            borderRadius: 10,
                                            height: 100,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ]));
                        },
                      )
                      // ContainerCustom(
                      //     child:
                      //
                      //     // SingleChildScrollView(
                      //     //   scrollDirection: Axis.horizontal,
                      //     //   child: ConstrainedBox(
                      //     //     constraints: BoxConstraints(
                      //     //       minWidth: MediaQuery.of(context).size.width - (ResponsiveWidget.isDesktop(context) ? 320 : 0) - paddingEdgeInsets().left - paddingEdgeInsets().right,
                      //     //     ),
                      //     //     child: ClipRRect(
                      //     //       borderRadius: BorderRadius.circular(12),
                      //     //       child: DataTable(
                      //     //         horizontalMargin: 20,
                      //     //         columnSpacing: 30,
                      //     //         dataRowMaxHeight: 65,
                      //     //         headingRowHeight: 65,
                      //     //         border: TableBorder.all(
                      //     //           color: themeChange.isDarkTheme() ? AppThemData.greyShade900 : AppThemData.greyShade100,
                      //     //           borderRadius: BorderRadius.circular(12),
                      //     //         ),
                      //     //         headingRowColor: MaterialStateColor.resolveWith(
                      //     //           (states) => themeChange.isDarkTheme() ? AppThemData.greyShade900 : AppThemData.greyShade100,
                      //     //         ),
                      //     //         columns: [
                      //     //           CommonUI.dataColumnWidget(context, columnTitle: "Name".tr, width: 150),
                      //     //           CommonUI.dataColumnWidget(context, columnTitle: "Document".tr, width: 150),
                      //     //           CommonUI.dataColumnWidget(context, columnTitle: "Verify".tr, width: 100),
                      //     //         ],
                      //     //         rows: controller.verifyDocumentList.asMap().entries.map(
                      //     //           (entry) {
                      //     //             final index = entry.key;
                      //     //             final verifyDocumentModel = entry.value;
                      //     //
                      //     //             return DataRow(
                      //     //               cells: [
                      //     //                 DataCell(
                      //     //                   FutureBuilder<DocumentsModel?>(
                      //     //                     future: FireStoreUtils.getDocumentByDocumentId(
                      //     //                       verifyDocumentModel.documentId.toString(),
                      //     //                     ),
                      //     //                     builder: (
                      //     //                       BuildContext context,
                      //     //                       AsyncSnapshot<DocumentsModel?> snapshot,
                      //     //                     ) {
                      //     //                       switch (snapshot.connectionState) {
                      //     //                         case ConnectionState.waiting:
                      //     //                           return const SizedBox();
                      //     //                         default:
                      //     //                           if (snapshot.hasError) {
                      //     //                             return TextCustom(
                      //     //                               title: 'Error: ${snapshot.error}',
                      //     //                             );
                      //     //                           } else {
                      //     //                             DocumentsModel documentModel = snapshot.data!;
                      //     //                             return Container(
                      //     //                               alignment: Alignment.centerLeft,
                      //     //                               padding: const EdgeInsets.symmetric(
                      //     //                                 horizontal: 8,
                      //     //                                 vertical: 8,
                      //     //                               ),
                      //     //                               child: TextButton(
                      //     //                                 onPressed: () {},
                      //     //                                 child: TextCustom(
                      //     //                                   title: documentModel.title.isEmpty ? "N/A".tr : documentModel.title.toString(),
                      //     //                                 ),
                      //     //                               ),
                      //     //                             );
                      //     //                           }
                      //     //                       }
                      //     //                     },
                      //     //                   ),
                      //     //                 ),
                      //     //                 DataCell(
                      //     //                   GestureDetector(
                      //     //                     onTap: () {
                      //     //                       viewURLImage(
                      //     //                         verifyDocumentModel.documentImage!.first.toString(),
                      //     //                       );
                      //     //                     },
                      //     //                     child: Container(
                      //     //                       alignment: Alignment.centerLeft,
                      //     //                       padding: const EdgeInsets.symmetric(
                      //     //                         horizontal: 8,
                      //     //                         vertical: 8,
                      //     //                       ),
                      //     //                       child: NetworkImageWidget(
                      //     //                         imageUrl: verifyDocumentModel.documentImage!.isEmpty ? Constant.userPlaceHolder : '${verifyDocumentModel.documentImage!.first}',
                      //     //                         borderRadius: 10,
                      //     //                         height: 40,
                      //     //                         width: 100,
                      //     //                       ),
                      //     //                     ),
                      //     //                   ),
                      //     //                 ),
                      //     //                 DataCell(
                      //     //                   Obx(
                      //     //                     () => SizedBox(
                      //     //                       height: 10,
                      //     //                       child: Transform.scale(
                      //     //                         scale: 0.8,
                      //     //                         child: CupertinoSwitch(
                      //     //                           activeColor: AppThemData.primary500,
                      //     //                           value: controller.verifyDocumentList[index].isVerify ?? false,
                      //     //                           onChanged: (value) async {
                      //     //                             Constant.waitingLoader();
                      //     //                             if (Constant.checkPermission("Approval Pending Driver", "isUpdate") == false) {
                      //     //                               ShowToastDialog.errorToast("You don't have permission to perform this action".tr);
                      //     //                               return;
                      //     //                             }
                      //     //                             controller.verifyDocumentList[index] = controller.verifyDocumentList[index].copyWith(
                      //     //                               isVerify: value,
                      //     //                             );
                      //     //                             controller.verifyDocumentList.refresh();
                      //     //                             Get.back();
                      //     //                           },
                      //     //                         ),
                      //     //                       ),
                      //     //                     ),
                      //     //                   ),
                      //     //                 ),
                      //     //               ],
                      //     //             );
                      //     //           },
                      //     //         ).toList(),
                      //     //       ),
                      //     //     ),
                      //     //   ),
                      //     // ),
                      //     )
                    } else ...{
                      // Data is not available
                      ContainerCustom(
                          child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Text(
                            'Drive has not upload document',
                            style: TextStyle(
                              color: themeChange.isDarkTheme() ? AppThemData.primaryWhite : AppThemData.primaryBlack,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ))
                    },
                  ],
                ),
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
                      Navigator.pop(context);
                    },
                  ),
                  if (Constant.checkPermission("Approval Pending Driver", "isUpdate")) spaceW(),
                  CustomButtonWidget(
                    buttonTitle: "Save".tr,
                    buttonColor: AppThemData.primary500,
                    onPress: () {
                      controller.saveData();
                      Navigator.pop(context);
                    },
                  ).paddingOnly(left: 16),
                ],
              ),
            ],
            controller: controller,
          ),
        );
      },
    );
  }
}

Row rowDataWidget({required String name, required String value, required themeChange}) {
  return Row(
    children: [
      TextCustom(
        title: "${name.tr}  : ",
        fontSize: 14,
        fontFamily: AppThemeData.regular,
      ),
      TextCustom(
        title: value,
        fontSize: 14,
        fontFamily: AppThemeData.bold,
      ),
    ],
  );
}

void viewURLImage(String image) {
  showDialog(
    context: Get.context!,
    builder: (BuildContext context) {
      return Dialog(
        backgroundColor: Colors.transparent,
        child: SizedBox(
          height: 300,
          width: 400,
          child: Stack(
            alignment: Alignment.center,
            children: [
              NetworkImageWidget(
                borderRadius: 12,
                height: 300,
                width: 400,
                imageUrl: image,
                fit: BoxFit.fill,
              ),
              Align(
                alignment: Alignment.topRight,
                child: GestureDetector(
                  onTap: () {
                    Get.back();
                  },
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    margin: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: AppThemData.greyShade500),
                    child: const Icon(Icons.close),
                  ),
                ),
              )
            ],
          ),
        ),
      );
    },
  );
}
