import 'package:admin/app/components/custom_button.dart';
import 'package:admin/app/components/custom_text_form_field.dart';
import 'package:admin/app/components/dialog_box.dart';
import 'package:admin/app/components/menu_widget.dart';
import 'package:admin/app/components/network_image_widget.dart';
import 'package:admin/app/constant/booking_status.dart';
import 'package:admin/app/constant/collection_name.dart';
import 'package:admin/app/constant/constants.dart';
import 'package:admin/app/constant/send_notification.dart';
import 'package:admin/app/constant/show_toast.dart';
import 'package:admin/app/models/chat_model.dart';
import 'package:admin/app/models/driver_user_model.dart';
import 'package:admin/app/models/employee_model.dart';
import 'package:admin/app/models/help_support_model.dart';
import 'package:admin/app/models/user_model.dart';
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
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutterflow_paginate_firestore/paginate_firestore.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:provider/provider.dart';

import '../../../routes/app_pages.dart';
import '../controllers/support_dashboard_controller.dart';

class SupportDashboardView extends GetView<SupportDashboardController> {
  const SupportDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX(
      init: SupportDashboardController(),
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
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ContainerCustom(
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    TextCustom(title: controller.title.value.tr, fontSize: 20, fontFamily: AppThemeData.bold),
                                    spaceH(height: 2),
                                    Row(
                                      children: [
                                        InkWell(
                                          onTap: () => Get.offAllNamed(Routes.DASHBOARD_SCREEN),
                                          child: TextCustom(title: "Dashboard".tr, fontSize: 14, fontFamily: AppThemeData.medium, color: AppThemData.greyShade500),
                                        ),
                                        const TextCustom(title: ' / ', fontSize: 14, fontFamily: AppThemeData.medium, color: AppThemData.greyShade500),
                                        TextCustom(title: ' ${controller.title.value.tr} ', fontSize: 14, fontFamily: AppThemeData.medium, color: AppThemData.primary500),
                                      ],
                                    ),
                                  ],
                                ),
                                if (controller.employeeModel.value.roleId == Constant.supportRoleId)
                                  Obx(
                                    () => GestureDetector(
                                      onTap: () {
                                        if (Constant.isDemo) {
                                          DialogBox.demoDialogBox();
                                        } else {
                                          controller.toggleOnlineStatus();
                                        }
                                      },
                                      child: AnimatedContainer(
                                        duration: const Duration(milliseconds: 300),
                                        width: 90,
                                        height: 36,
                                        padding: const EdgeInsets.symmetric(horizontal: 8),
                                        decoration: BoxDecoration(
                                          color: controller.isOnline.value ? AppThemData.success500 : AppThemData.red500,
                                          borderRadius: BorderRadius.circular(30),
                                        ),
                                        child: Stack(
                                          alignment: Alignment.center,
                                          children: [
                                            Align(
                                              alignment: controller.isOnline.value ? Alignment.centerLeft : Alignment.centerRight,
                                              child: TextCustom(
                                                title: controller.isOnline.value ? "Online".tr : "Offline".tr,
                                                fontSize: 14,
                                                fontFamily: AppThemeData.bold,
                                                color: AppThemData.primaryWhite,
                                              ),
                                            ),
                                            Align(
                                              alignment: controller.isOnline.value ? Alignment.centerRight : Alignment.centerLeft,
                                              child: Container(
                                                width: 28,
                                                height: 28,
                                                decoration: BoxDecoration(
                                                  color: AppThemData.primaryWhite,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 16, right: 16, top: 24),
                              child: Obx(
                                () {
                                  return Wrap(
                                    runSpacing: 24,
                                    spacing: 24,
                                    children: [
                                      commonView(
                                        context: context,
                                        title: "All Tickets".tr,
                                        value: controller.allTickets.value.toString(),
                                        imageAssets: "assets/icons/ic_all_tickets.svg",
                                        bgColor: themeChange.isDarkTheme() ? const Color(0xff032426) : const Color(0xffE7FCFD),
                                        textColor: const Color(0xff0CB9C1),
                                      ),
                                      commonView(
                                        context: context,
                                        title: "All Pending".tr,
                                        value: controller.allPending.value.toString(),
                                        imageAssets: "assets/icons/ic_all_pending.svg",
                                        bgColor: themeChange.isDarkTheme() ? const Color(0xff200F2F) : const Color(0xffF2ECF9),
                                        textColor: const Color(0xff7338B3),
                                      ),
                                      commonView(
                                        context: context,
                                        title: "Today's Pending".tr,
                                        value: controller.todayPending.value.toString(),
                                        imageAssets: "assets/icons/ic_today_pending.svg",
                                        bgColor: themeChange.isDarkTheme() ? const Color(0xff021827) : const Color(0xffE6F5FE),
                                        textColor: const Color(0xff0479C7),
                                      ),
                                      commonView(
                                        context: context,
                                        title: "Today's Active".tr,
                                        value: controller.todayActive.value.toString(),
                                        imageAssets: "assets/icons/ic_today_active.svg",
                                        bgColor: themeChange.isDarkTheme() ? const Color(0xff270602) : const Color(0xffFEEAE6),
                                        textColor: const Color(0xffF85A40),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      spaceH(height: 10),
                      Obx(() => controller.supportTicketList.isNotEmpty
                          ? ContainerCustom(
                              child: Obx(() => Visibility(
                                    visible: controller.supportTicketList.isNotEmpty,
                                    child: ContainerCustom(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              TextCustom(
                                                title: "Today's Tickets".tr,
                                                fontSize: 16,
                                                fontFamily: AppThemeData.bold,
                                                color: themeChange.isDarkTheme() ? AppThemData.greyShade25 : AppThemData.greyShade950,
                                              ),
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
                                                  minWidth: MediaQuery.of(context).size.width -
                                                      (ResponsiveWidget.isDesktop(context) ? 320 : 0) -
                                                      paddingEdgeInsets().left -
                                                      paddingEdgeInsets().right),
                                              child: ClipRRect(
                                                borderRadius: BorderRadius.circular(12),
                                                child: controller.isLoading.value
                                                    ? Padding(
                                                        padding: paddingEdgeInsets(),
                                                        child: Constant.loader(),
                                                      )
                                                    : controller.currentPageTickets.isEmpty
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
                                                            headingRowColor: WidgetStateColor.resolveWith(
                                                                (states) => themeChange.isDarkTheme() ? AppThemData.greyShade900 : AppThemData.greyShade100),
                                                            columns: [
                                                              CommonUI.dataColumnWidget(context, columnTitle: "Ticket Id".tr, width: 150),
                                                              CommonUI.dataColumnWidget(context,
                                                                  columnTitle: "User Name".tr,
                                                                  width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.08),
                                                              CommonUI.dataColumnWidget(context,
                                                                  columnTitle: "Employee Name".tr,
                                                                  width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.08),
                                                              CommonUI.dataColumnWidget(context,
                                                                  columnTitle: "Type".tr,
                                                                  width: ResponsiveWidget.isMobile(context) ? 100 : MediaQuery.of(context).size.width * 0.03),
                                                              CommonUI.dataColumnWidget(context,
                                                                  columnTitle: "Issue".tr,
                                                                  width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.10),
                                                              CommonUI.dataColumnWidget(context,
                                                                  columnTitle: "CreatedAt".tr,
                                                                  width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.08),
                                                              CommonUI.dataColumnWidget(context,
                                                                  columnTitle: "Status".tr,
                                                                  width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.08),
                                                              CommonUI.dataColumnWidget(context,
                                                                  columnTitle: "Actions".tr,
                                                                  width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.08),
                                                            ],
                                                            rows: controller.currentPageTickets
                                                                .map((ticket) => DataRow(cells: [
                                                                      DataCell(TextCustom(title: "#${ticket.id?.substring(ticket.id!.length - 8)}")),
                                                                      DataCell(FutureBuilder(
                                                                        future: ticket.type == Constant.typeCustomer
                                                                            ? FireStoreUtils.getCustomerByCustomerID(ticket.userId.toString())
                                                                            : FireStoreUtils.getDriverByDriverID(ticket.userId.toString()),
                                                                        builder: (BuildContext context, AsyncSnapshot<Object?> snapshot) {
                                                                          switch (snapshot.connectionState) {
                                                                            case ConnectionState.waiting:
                                                                              return const SizedBox();
                                                                            default:
                                                                              if (snapshot.hasError) {
                                                                                return Text("Error ; ${snapshot.error}");
                                                                              } else {
                                                                                var userName = (ticket.type == Constant.typeCustomer
                                                                                    ? (snapshot.data as UserModel).fullName
                                                                                    : (snapshot.data as DriverUserModel).fullName);
                                                                                return TextCustom(title: userName!.isEmpty ? "N/A" : userName.toString());
                                                                              }
                                                                          }
                                                                        },
                                                                      )),
                                                                      DataCell(
                                                                        ticket.status == SupportTicketStatus.ticketPending
                                                                            ? TextCustom(title: "-")
                                                                            : FutureBuilder<EmployeeModel?>(
                                                                                future: FireStoreUtils.getEmployeeByEmployeeId(ticket.employeeId.toString()),
                                                                                builder: (context, snapshot) {
                                                                                  if (snapshot.connectionState == ConnectionState.waiting) {
                                                                                    return TextCustom(title: "Loading...".tr);
                                                                                  } else if (snapshot.hasError) {
                                                                                    return TextCustom(title: "Error");
                                                                                  } else {
                                                                                    return InkWell(
                                                                                        onTap: () {
                                                                                          showDialog(
                                                                                            context: context,
                                                                                            builder: (context) => ticketDetailsDialog(context, ticket, controller),
                                                                                          );
                                                                                        },
                                                                                        child: TextCustom(title: snapshot.data?.fullNameString() ?? "Unknown"));
                                                                                  }
                                                                                },
                                                                              ),
                                                                      ),
                                                                      DataCell(Container(
                                                                          width: 250,
                                                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                                          child: TextCustom(
                                                                              title: ticket.type == Constant.typeCustomer
                                                                                  ? "Customer".tr
                                                                                  : ticket.type == Constant.typeDriver
                                                                                      ? "Driver"
                                                                                      : "",
                                                                              textAlign: TextAlign.start))),
                                                                      DataCell(Container(
                                                                          width: 250,
                                                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                                          child: TextCustom(title: ticket.issue.toString(), maxLine: 3, textAlign: TextAlign.start))),
                                                                      DataCell(TextCustom(
                                                                        title: ticket.openAt == null ? "-" : Constant.timestampToDateTime(ticket.openAt!),
                                                                      )),
                                                                      DataCell(Container(
                                                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                                                        decoration: BoxDecoration(
                                                                          color: SupportTicketStatus.getStatusContainerColor(ticket.status, themeChange.isDarkTheme()),
                                                                          borderRadius: BorderRadius.circular(20),
                                                                        ),
                                                                        child: TextCustom(
                                                                          title: SupportTicketStatus.getStatusText(ticket.status),
                                                                          fontSize: 12,
                                                                          fontFamily: AppThemeData.medium,
                                                                          color: SupportTicketStatus.getStatusColor(ticket.status),
                                                                        ),
                                                                      )),
                                                                      DataCell(ticket.status == SupportTicketStatus.ticketPending
                                                                          ? CustomButtonWidget(
                                                                              buttonTitle: "Accept".tr,
                                                                              onPress: () async {
                                                                                if (Constant.isDemo) {
                                                                                  DialogBox.demoDialogBox();
                                                                                } else {
                                                                                  if (Constant.checkPermission("Help & Support", "isUpdate") == false) {
                                                                                    ShowToastDialog.errorToast("You don't have permission to perform this action".tr);
                                                                                    return;
                                                                                  }
                                                                                  if (controller.hasOtherActiveTickets(ticket.id!)) {
                                                                                    ShowToastDialog.errorToast("You can handle only one active ticket at a time.".tr);
                                                                                    return;
                                                                                  }
                                                                                  try {
                                                                                    ShowToastDialog.showLoader("Please Wait..".tr);
                                                                                    ticket.status = SupportTicketStatus.ticketActive;
                                                                                    ticket.employeeId = FireStoreUtils.getCurrentUid();
                                                                                    await FireStoreUtils.updateSupportTicket(ticket);
                                                                                    if (ticket.type == Constant.typeCustomer) {
                                                                                      UserModel? customer = await FireStoreUtils.getCustomerByCustomerID(ticket.userId!);
                                                                                      if (customer != null && customer.fcmToken != null && customer.fcmToken!.isNotEmpty) {
                                                                                        await SendNotification.sendOneNotification(
                                                                                          isSaveNotification: true,
                                                                                          isBooking: false,
                                                                                          token: customer.fcmToken!,
                                                                                          title: "Support Ticket Accepted",
                                                                                          body: "Your support ticket has been accepted by our team.",
                                                                                          payload: {
                                                                                            "ticketId": ticket.id,
                                                                                            "bookingId": ticket.bookingId,
                                                                                            "customerId": customer.id,
                                                                                            "senderId": FireStoreUtils.getCurrentUid(),
                                                                                            "type": "support",
                                                                                            "rideType": ticket.rideType
                                                                                          },
                                                                                        );
                                                                                      }
                                                                                    } else if (ticket.type == Constant.typeDriver) {
                                                                                      DriverUserModel? driver = await FireStoreUtils.getDriverByDriverID(ticket.userId!);
                                                                                      if (driver != null && driver.fcmToken != null && driver.fcmToken!.isNotEmpty) {
                                                                                        await SendNotification.sendOneNotification(
                                                                                          isSaveNotification: true,
                                                                                          isBooking: false,
                                                                                          token: driver.fcmToken!,
                                                                                          title: "Support Ticket Accepted",
                                                                                          body: "Your support ticket has been accepted by our team.",
                                                                                          payload: {
                                                                                            "ticketId": ticket.id,
                                                                                            "bookingId": ticket.bookingId,
                                                                                            "driverId": driver.id.toString(),
                                                                                            "senderId": FireStoreUtils.getCurrentUid(),
                                                                                            "type": "support",
                                                                                            "rideType": ticket.rideType
                                                                                          },
                                                                                        );
                                                                                      }
                                                                                    } else {}
                                                                                    controller.supportTicketList.refresh();
                                                                                    ShowToastDialog.closeLoader();
                                                                                    showDialog(
                                                                                        context: context, builder: (context) => helpSupportChatDialog(context, ticket, controller));
                                                                                  } catch (e) {
                                                                                    ShowToastDialog.closeLoader();
                                                                                    ShowToastDialog.errorToast("Failed to accept ticket".tr);
                                                                                  }
                                                                                }
                                                                              },
                                                                            )
                                                                          : Row(
                                                                              children: [
                                                                                if (Constant.checkPermission("Help & Support", "isView"))
                                                                                  InkWell(
                                                                                    onTap: () {
                                                                                      showDialog(
                                                                                        context: context,
                                                                                        builder: (context) => ticketDetailsDialog(context, ticket, controller),
                                                                                      );
                                                                                    },
                                                                                    child: SvgPicture.asset(
                                                                                      "assets/icons/ic_eye.svg",
                                                                                      height: 16,
                                                                                      width: 16,
                                                                                      color: AppThemData.greyShade400,
                                                                                    ),
                                                                                  ).paddingOnly(right: 10),
                                                                                InkWell(
                                                                                  onTap: () async {
                                                                                    if (Constant.isDemo) {
                                                                                      DialogBox.demoDialogBox();
                                                                                    } else {
                                                                                      showDialog(
                                                                                        context: context,
                                                                                        builder: (context) => helpSupportChatDialog(context, ticket, controller),
                                                                                      );
                                                                                    }
                                                                                  },
                                                                                  child: SvgPicture.asset(
                                                                                    "assets/icons/ic_chat.svg",
                                                                                    height: 18,
                                                                                    width: 18,
                                                                                    color: AppThemData.greyShade400,
                                                                                  ),
                                                                                ).paddingOnly(right: 10),
                                                                                if (Constant.checkPermission("Help & Support", "isDelete"))
                                                                                  InkWell(
                                                                                    onTap: () async {
                                                                                      if (Constant.isDemo) {
                                                                                        DialogBox.demoDialogBox();
                                                                                      } else {
                                                                                        bool confirmDelete = await DialogBox.showConfirmationDeleteDialog(context);
                                                                                        if (confirmDelete) {
                                                                                          await controller.removeTicket(ticket);
                                                                                        }
                                                                                      }
                                                                                    },
                                                                                    child: SvgPicture.asset(
                                                                                      "assets/icons/ic_delete.svg",
                                                                                      color: AppThemData.red500,
                                                                                      height: 16,
                                                                                      width: 16,
                                                                                    ),
                                                                                  )
                                                                              ],
                                                                            )),
                                                                    ]))
                                                                .toList(),
                                                          ),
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
                                        ],
                                      ),
                                    ),
                                  )),
                            )
                          : SizedBox.shrink())
                    ],
                  ),
                ),
              ))
            ],
          ),
        );
      },
    );
  }
}

Dialog ticketDetailsDialog(BuildContext context, HelpSupportModel ticketModel, SupportDashboardController controller) {
  final themeChange = Provider.of<DarkThemeProvider>(context);
  bool isPending = ticketModel.status == SupportTicketStatus.ticketPending;
  return Dialog(
    backgroundColor: themeChange.isDarkTheme() ? AppThemData.greyShade950 : AppThemData.greyShade50,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8.0))),
    alignment: Alignment.topCenter,
    child: SizedBox(
      width: 500,
      child: Column(
        mainAxisSize: MainAxisSize.min,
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
                TextCustom(title: '${controller.titleDialog}'.tr, fontSize: 18),
                InkWell(
                  onTap: () => Navigator.pop(context),
                  child: Icon(
                    Icons.close,
                    size: 25,
                    color: themeChange.isDarkTheme() ? AppThemData.primaryWhite : AppThemData.primaryBlack,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 10),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: themeChange.isDarkTheme() ? AppThemData.primaryBlack : AppThemData.primaryWhite,
                          border: Border.all(color: themeChange.isDarkTheme() ? AppThemData.greyShade700 : AppThemData.greyShade200)),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                                child: TextCustom(
                                  title: ticketModel.type == Constant.typeCustomer ? "Customer Details".tr : "Driver Details",
                                  fontSize: 16,
                                  textAlign: TextAlign.start,
                                  fontFamily: AppThemeData.bold,
                                  color: themeChange.isDarkTheme() ? AppThemData.primaryWhite : AppThemData.primaryBlack,
                                ),
                              ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                            child: Row(
                              children: [
                                TextCustom(
                                        textAlign: TextAlign.start,
                                        title: "Name :".tr,
                                        fontSize: 14,
                                        color: themeChange.isDarkTheme() ? AppThemData.greyShade300 : AppThemData.greyShade600,
                                        fontFamily: AppThemeData.medium)
                                    .expand(),
                                FutureBuilder(
                                  future: ticketModel.type == Constant.typeCustomer
                                      ? FireStoreUtils.getCustomerByCustomerID(ticketModel.userId.toString())
                                      : FireStoreUtils.getDriverByDriverID(ticketModel.userId.toString()),
                                  builder: (BuildContext context, AsyncSnapshot<Object?> snapshot) {
                                    switch (snapshot.connectionState) {
                                      case ConnectionState.waiting:
                                        return const SizedBox();
                                      default:
                                        if (snapshot.hasError) {
                                          return Text("Error ; ${snapshot.error}");
                                        } else {
                                          var userName =
                                              (ticketModel.type == Constant.typeCustomer ? (snapshot.data as UserModel).fullName : (snapshot.data as DriverUserModel).fullName);
                                          return TextCustom(title: userName!.isEmpty ? "N/A" : userName.toString());
                                        }
                                    }
                                  },
                                )
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                            child: Row(
                              children: [
                                TextCustom(
                                        textAlign: TextAlign.start,
                                        title: "Email :".tr,
                                        fontSize: 14,
                                        color: themeChange.isDarkTheme() ? AppThemData.greyShade300 : AppThemData.greyShade600,
                                        fontFamily: AppThemeData.medium)
                                    .expand(),
                                FutureBuilder(
                                  future: ticketModel.type == Constant.typeCustomer
                                      ? FireStoreUtils.getCustomerByCustomerID(ticketModel.userId.toString())
                                      : FireStoreUtils.getDriverByDriverID(ticketModel.userId.toString()),
                                  builder: (BuildContext context, AsyncSnapshot<Object?> snapshot) {
                                    switch (snapshot.connectionState) {
                                      case ConnectionState.waiting:
                                        return const SizedBox();
                                      default:
                                        if (snapshot.hasError) {
                                          return Text("Error ; ${snapshot.error}");
                                        } else {
                                          var email = (ticketModel.type == Constant.typeCustomer ? (snapshot.data as UserModel).email : (snapshot.data as DriverUserModel).email);
                                          return TextCustom(title: email!.isEmpty ? "N/A" : email.toString());
                                        }
                                    }
                                  },
                                )
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                            child: Row(
                              children: [
                                TextCustom(
                                        textAlign: TextAlign.start,
                                        title: "PhoneNumber :".tr,
                                        fontSize: 14,
                                        color: themeChange.isDarkTheme() ? AppThemData.greyShade300 : AppThemData.greyShade600,
                                        fontFamily: AppThemeData.medium)
                                    .expand(),
                                FutureBuilder(
                                  future: ticketModel.type == Constant.typeCustomer
                                      ? FireStoreUtils.getCustomerByCustomerID(ticketModel.userId.toString())
                                      : FireStoreUtils.getDriverByDriverID(ticketModel.userId.toString()),
                                  builder: (BuildContext context, AsyncSnapshot<Object?> snapshot) {
                                    switch (snapshot.connectionState) {
                                      case ConnectionState.waiting:
                                        return const SizedBox();
                                      default:
                                        if (snapshot.hasError) {
                                          return Text("Error ; ${snapshot.error}");
                                        } else {
                                          var countryCode = (ticketModel.type == Constant.typeCustomer
                                              ? (snapshot.data as UserModel).countryCode
                                              : (snapshot.data as DriverUserModel).countryCode);
                                          var phoneNumber = (ticketModel.type == Constant.typeCustomer
                                              ? (snapshot.data as UserModel).phoneNumber
                                              : (snapshot.data as DriverUserModel).phoneNumber);
                                          return TextCustom(title: "$countryCode $phoneNumber");
                                        }
                                    }
                                  },
                                )
                              ],
                            ),
                          ),
                          10.height
                        ],
                      ),
                    ),
                    if (!isPending) ...[
                      12.height,
                      Container(
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: themeChange.isDarkTheme() ? AppThemData.primaryBlack : AppThemData.primaryWhite,
                            border: Border.all(color: themeChange.isDarkTheme() ? AppThemData.greyShade700 : AppThemData.greyShade200)),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                                  child: TextCustom(
                                    title: "Employee Details".tr,
                                    fontSize: 16,
                                    textAlign: TextAlign.start,
                                    fontFamily: AppThemeData.bold,
                                    color: themeChange.isDarkTheme() ? AppThemData.primaryWhite : AppThemData.primaryBlack,
                                  ),
                                ),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                              child: Row(
                                children: [
                                  TextCustom(
                                          textAlign: TextAlign.start,
                                          title: "Name :".tr,
                                          fontSize: 14,
                                          color: themeChange.isDarkTheme() ? AppThemData.greyShade300 : AppThemData.greyShade600,
                                          fontFamily: AppThemeData.medium)
                                      .expand(),
                                  FutureBuilder<EmployeeModel?>(
                                    future: FireStoreUtils.getEmployeeByEmployeeId(ticketModel.employeeId!),
                                    builder: (context, snapshot) {
                                      if (snapshot.connectionState == ConnectionState.waiting) {
                                        return const SizedBox();
                                      }
                                      if (!snapshot.hasData) {
                                        return TextCustom(title: "Employee Deleted".tr);
                                      }
                                      return TextCustom(
                                        title: snapshot.data!.fullNameString(),
                                        color: themeChange.isDarkTheme() ? AppThemData.greyShade25 : AppThemData.greyShade950,
                                        fontSize: 16,
                                        fontFamily: AppThemeData.medium,
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                              child: Row(
                                children: [
                                  TextCustom(
                                          textAlign: TextAlign.start,
                                          title: "Email :".tr,
                                          fontSize: 14,
                                          color: themeChange.isDarkTheme() ? AppThemData.greyShade300 : AppThemData.greyShade600,
                                          fontFamily: AppThemeData.medium)
                                      .expand(),
                                  FutureBuilder<EmployeeModel?>(
                                    future: FireStoreUtils.getEmployeeByEmployeeId(ticketModel.employeeId!),
                                    builder: (context, snapshot) {
                                      if (snapshot.connectionState == ConnectionState.waiting) {
                                        return const SizedBox();
                                      }
                                      if (!snapshot.hasData) {
                                        return TextCustom(title: "-".tr);
                                      }
                                      return TextCustom(
                                        title: snapshot.data!.email.toString(),
                                        color: themeChange.isDarkTheme() ? AppThemData.greyShade25 : AppThemData.greyShade950,
                                        fontSize: 16,
                                        fontFamily: AppThemeData.medium,
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                              child: Row(
                                children: [
                                  TextCustom(
                                          textAlign: TextAlign.start,
                                          title: "PhoneNumber :".tr,
                                          fontSize: 14,
                                          color: themeChange.isDarkTheme() ? AppThemData.greyShade300 : AppThemData.greyShade600,
                                          fontFamily: AppThemeData.medium)
                                      .expand(),
                                  FutureBuilder<EmployeeModel?>(
                                    future: FireStoreUtils.getEmployeeByEmployeeId(ticketModel.employeeId!),
                                    builder: (context, snapshot) {
                                      if (snapshot.connectionState == ConnectionState.waiting) {
                                        return const SizedBox();
                                      }
                                      if (!snapshot.hasData) {
                                        return TextCustom(title: "-".tr);
                                      }
                                      return TextCustom(
                                        title: "${snapshot.data!.countryCode.toString()} ${snapshot.data!.phoneNumber.toString()}",
                                        color: themeChange.isDarkTheme() ? AppThemData.greyShade25 : AppThemData.greyShade950,
                                        fontSize: 16,
                                        fontFamily: AppThemeData.medium,
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                            10.height
                          ],
                        ),
                      ),
                    ],
                    12.height,
                    Container(
                      decoration: BoxDecoration(
                        color: themeChange.isDarkTheme() ? AppThemData.greyShade900 : AppThemData.greyShade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: TextCustom(
                                        title: ticketModel.issue.toString(),
                                        fontSize: 16,
                                        fontFamily: AppThemeData.bold,
                                        textAlign: TextAlign.start,
                                        color: themeChange.isDarkTheme() ? AppThemData.primaryWhite : AppThemData.primaryBlack,
                                      ),
                                    ),
                                    8.width,
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: SupportTicketStatus.getStatusContainerColor(ticketModel.status, themeChange.isDarkTheme()),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: TextCustom(
                                        title: SupportTicketStatus.getStatusText(ticketModel.status),
                                        fontSize: 12,
                                        fontFamily: AppThemeData.medium,
                                        color: SupportTicketStatus.getStatusColor(ticketModel.status),
                                      ),
                                    )
                                  ],
                                ),
                                8.height,
                                TextCustom(
                                  title: controller.getIssueDescription(ticketModel.issue.toString()),
                                  fontSize: 14,
                                  maxLine: 5,
                                  color: themeChange.isDarkTheme() ? AppThemData.greyShade300 : AppThemData.greyShade700,
                                ),
                              ],
                            ),
                          ),
                          if (ticketModel.photo != null && ticketModel.photo!.isNotEmpty) ...[
                            Container(
                              margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                color: themeChange.isDarkTheme() ? AppThemData.primaryBlack : AppThemData.primaryWhite,
                                border: Border.all(
                                  color: themeChange.isDarkTheme() ? AppThemData.greyShade700 : AppThemData.greyShade200,
                                ),
                              ),
                              child: GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: ticketModel.photo!.length,
                                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  crossAxisSpacing: 8,
                                  mainAxisSpacing: 8,
                                ),
                                itemBuilder: (context, index) {
                                  return NetworkImageWidget(
                                    borderRadius: 12,
                                    imageUrl: ticketModel.photo![index],
                                    fit: BoxFit.cover,
                                    errorWidget: Image.asset(
                                      "assets/image/ads_img.png",
                                      fit: BoxFit.cover,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ],
                      ),
                    )
                  ],
                ),
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              CustomButtonWidget(
                buttonColor: themeChange.isDarkTheme() ? AppThemData.greyShade700 : AppThemData.greyShade400,
                buttonTitle: "Close".tr,
                onPress: () {
                  Navigator.pop(context);
                },
              ),
              const SizedBox(width: 8),
              if (ticketModel.status == SupportTicketStatus.ticketPending)
                CustomButtonWidget(
                  buttonTitle: "Accept".tr,
                  onPress: () async {
                    if (Constant.isDemo) {
                      DialogBox.demoDialogBox();
                    } else {
                      if (Constant.checkPermission("Help & Support", "isUpdate") == false) {
                        ShowToastDialog.errorToast("You don't have permission to perform this action".tr);
                        return;
                      }
                      if (controller.hasOtherActiveTickets(ticketModel.id!)) {
                        ShowToastDialog.errorToast("You can handle only one active ticketModel at a time.".tr);
                        return;
                      }
                      try {
                        ShowToastDialog.showLoader("Please Wait..".tr);
                        ticketModel.status = SupportTicketStatus.ticketActive;
                        ticketModel.employeeId = FireStoreUtils.getCurrentUid();
                        await FireStoreUtils.updateSupportTicket(ticketModel);
                        if (ticketModel.type == Constant.typeCustomer) {
                          UserModel? customer = await FireStoreUtils.getCustomerByCustomerID(ticketModel.userId!);
                          if (customer != null && customer.fcmToken != null && customer.fcmToken!.isNotEmpty) {
                            await SendNotification.sendOneNotification(
                              isSaveNotification: true,
                              isBooking: false,
                              token: customer.fcmToken!,
                              title: "Support Ticket Accepted",
                              body: "Your support ticket has been accepted by our team.",
                              payload: {
                                "ticketId": ticketModel.id,
                                "bookingId": ticketModel.bookingId,
                                "customerId": customer.id,
                                "senderId": FireStoreUtils.getCurrentUid(),
                                "type": "support",
                                "rideType": ticketModel.rideType
                              },
                            );
                          }
                        } else if (ticketModel.type == Constant.typeDriver) {
                          DriverUserModel? driver = await FireStoreUtils.getDriverByDriverID(ticketModel.userId!);
                          if (driver != null && driver.fcmToken != null && driver.fcmToken!.isNotEmpty) {
                            await SendNotification.sendOneNotification(
                              isSaveNotification: true,
                              isBooking: false,
                              token: driver.fcmToken!,
                              title: "Support Ticket Accepted",
                              body: "Your support ticket has been accepted by our team.",
                              payload: {
                                "ticketId": ticketModel.id,
                                "bookingId": ticketModel.bookingId,
                                "driverId": driver.id.toString(),
                                "senderId": FireStoreUtils.getCurrentUid(),
                                "type": "support",
                                "rideType": ticketModel.rideType
                              },
                            );
                          }
                        } else {}
                        controller.supportTicketList.refresh();
                        ShowToastDialog.closeLoader();
                        showDialog(context: context, builder: (context) => helpSupportChatDialog(context, ticketModel, controller));
                      } catch (e) {
                        ShowToastDialog.closeLoader();
                        ShowToastDialog.errorToast("Failed to accept ticket".tr);
                      }
                    }
                  },
                ),
              if (ticketModel.status == SupportTicketStatus.ticketActive)
                CustomButtonWidget(
                  buttonTitle: "Complete".tr,
                  onPress: () async {
                    if (Constant.isDemo) {
                      DialogBox.demoDialogBox();
                    } else {
                      if (Constant.checkPermission("Help & Support", "isUpdate") == false) {
                        ShowToastDialog.errorToast("You don't have permission to perform this action".tr);
                        return;
                      }
                      try {
                        ShowToastDialog.showLoader("Please Wait..".tr);
                        ticketModel.status = SupportTicketStatus.ticketComplete;
                        ticketModel.closeAt = Timestamp.now();
                        await FireStoreUtils.updateSupportTicket(ticketModel);
                        if (ticketModel.type == Constant.typeCustomer) {
                          UserModel? customer = await FireStoreUtils.getCustomerByCustomerID(ticketModel.userId!);
                          if (customer != null && customer.fcmToken != null && customer.fcmToken!.isNotEmpty) {
                            await SendNotification.sendOneNotification(
                              isSaveNotification: true,
                              isBooking: false,
                              token: customer.fcmToken!,
                              title: "Support Ticket Completed",
                              body: "Your support ticket has been successfully resolved. Thank you for contacting us.",
                              payload: {
                                "bookingId": ticketModel.bookingId,
                                "ticketId": ticketModel.id,
                                "customerId": customer.id,
                                "senderId": FireStoreUtils.getCurrentUid(),
                                "type": "support",
                                "rideType": ticketModel.rideType
                              },
                            );
                          }
                        } else if (ticketModel.type == Constant.typeDriver) {
                          DriverUserModel? driver = await FireStoreUtils.getDriverByDriverID(ticketModel.userId!);
                          if (driver != null && driver.fcmToken != null && driver.fcmToken!.isNotEmpty) {
                            await SendNotification.sendOneNotification(
                              isSaveNotification: true,
                              isBooking: false,
                              token: driver.fcmToken!,
                              title: "Support Ticket Completed",
                              body: "Your support ticket has been successfully resolved. Thank you for contacting us.",
                              payload: {
                                "ticketId": ticketModel.id,
                                "bookingId": ticketModel.bookingId,
                                "driverId": driver.id.toString(),
                                "senderId": FireStoreUtils.getCurrentUid(),
                                "type": "support",
                                "rideType": ticketModel.rideType
                              },
                            );
                          }
                        } else {}
                        controller.supportTicketList.refresh();
                        ShowToastDialog.closeLoader();
                        Navigator.pop(context);
                      } catch (e) {
                        ShowToastDialog.closeLoader();
                        ShowToastDialog.errorToast("Failed to complete ticket".tr);
                      }
                    }
                  },
                ),
            ],
          ).paddingOnly(bottom: 12, right: 12),
        ],
      ),
    ),
  );
}

Dialog helpSupportChatDialog(BuildContext context, HelpSupportModel ticketModel, SupportDashboardController controller) {
  controller.supportTicketModel.value = ticketModel;
  final themeChange = Provider.of<DarkThemeProvider>(context);
  bool isComplete = ticketModel.status == SupportTicketStatus.ticketComplete;

  return Dialog(
    backgroundColor: themeChange.isDarkTheme() ? AppThemData.greyShade950 : AppThemData.greyShade50,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8.0))),
    alignment: Alignment.topCenter,
    child: SizedBox(
      width: 500,
      height: 600,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(8.0), topRight: Radius.circular(8.0)),
              color: themeChange.isDarkTheme() ? AppThemData.greyShade900 : AppThemData.greyShade100,
            ),
            child: Row(
              children: [
                TextCustom(
                  title: "Support Chat".tr,
                  fontSize: 18,
                ),
                const Spacer(),
                if (ticketModel.status == SupportTicketStatus.ticketActive)
                  CustomButtonWidget(
                    buttonColor: AppThemData.primary500,
                    buttonTitle: "Complete".tr,
                    onPress: () async {
                      if (Constant.isDemo) {
                        DialogBox.demoDialogBox();
                      } else {
                        if (Constant.checkPermission("Help & Support", "isUpdate") == false) {
                          ShowToastDialog.errorToast("You don't have permission to perform this action".tr);
                          return;
                        }
                        try {
                          ShowToastDialog.showLoader("Please Wait..".tr);
                          ticketModel.status = SupportTicketStatus.ticketComplete;
                          ticketModel.closeAt = Timestamp.now();
                          await FireStoreUtils.updateSupportTicket(ticketModel);
                          if (ticketModel.type == Constant.typeCustomer) {
                            UserModel? customer = await FireStoreUtils.getCustomerByCustomerID(ticketModel.userId!);
                            if (customer != null && customer.fcmToken != null && customer.fcmToken!.isNotEmpty) {
                              await SendNotification.sendOneNotification(
                                isSaveNotification: true,
                                isBooking: false,
                                token: customer.fcmToken!,
                                title: "Support Ticket Completed",
                                body: "Your support ticket has been successfully resolved. Thank you for contacting us.",
                                payload: {
                                  "ticketId": ticketModel.id,
                                  "bookingId": ticketModel.bookingId,
                                  "customerId": customer.id,
                                  "senderId": FireStoreUtils.getCurrentUid(),
                                  "type": "support",
                                  "rideType": ticketModel.rideType
                                },
                              );
                            }
                          } else if (ticketModel.type == Constant.typeDriver) {
                            DriverUserModel? driver = await FireStoreUtils.getDriverByDriverID(ticketModel.userId!);
                            if (driver != null && driver.fcmToken != null && driver.fcmToken!.isNotEmpty) {
                              await SendNotification.sendOneNotification(
                                isSaveNotification: true,
                                isBooking: false,
                                token: driver.fcmToken!,
                                title: "Support Ticket Completed",
                                body: "Your support ticket has been successfully resolved. Thank you for contacting us.",
                                payload: {
                                  "ticketId": ticketModel.id,
                                  "bookingId": ticketModel.bookingId,
                                  "driverId": driver.id.toString(),
                                  "senderId": FireStoreUtils.getCurrentUid(),
                                  "type": "support",
                                  "rideType": ticketModel.rideType
                                },
                              );
                            }
                          } else {}
                          controller.supportTicketList.refresh();
                          ShowToastDialog.closeLoader();
                          Navigator.pop(context);
                        } catch (e) {
                          ShowToastDialog.closeLoader();
                          ShowToastDialog.errorToast("Failed to complete ticket".tr);
                        }
                      }
                    },
                  ),
                const SizedBox(width: 12),
                InkWell(
                  onTap: () => Navigator.pop(context),
                  child: Icon(
                    Icons.close,
                    size: 25,
                    color: themeChange.isDarkTheme() ? AppThemData.primaryWhite : AppThemData.primaryBlack,
                  ),
                ),
              ],
            ),
          ),
          spaceH(),
          Expanded(
            child: PaginateFirestore(
              scrollDirection: Axis.vertical,
              query: FireStoreUtils.fireStore.collection(CollectionName.helpSupportTicket).doc(ticketModel.id).collection("chats").orderBy("timestamp", descending: true),
              itemBuilderType: PaginateBuilderType.listView,
              reverse: true,
              isLive: true,
              physics: const BouncingScrollPhysics(),
              onEmpty: Center(child: TextCustom(title: "No conversation found".tr)),
              itemBuilder: (context, documentSnapshots, index) {
                ChatModel chatModel = ChatModel.fromJson(documentSnapshots[index].data() as Map<String, dynamic>);
                bool isMe = chatModel.senderId == ticketModel.employeeId;
                print("");
                return chatBubbles(isMe, chatModel, themeChange);
              },
            ),
          ),
          if (!isComplete)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: CustomTextFormField(
                hintText: "Type Message Here..".tr,
                title: "",
                controller: controller.messageController.value,
                suffix: InkWell(
                  onTap: () {
                    if (controller.messageController.value.text.trim().isNotEmpty) {
                      controller.sendMessage();
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(2, 2, 2, 2),
                    child: SvgPicture.asset(
                      "assets/icons/ic_send.svg",
                      height: 20,
                      width: 20,
                      colorFilter: ColorFilter.mode(AppThemData.primary500, BlendMode.srcIn),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

Row chatBubbles(bool isMe, ChatModel chatModel, themeChange) {
  return Row(
    mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
    children: [
      Flexible(
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isMe
                ? themeChange.isDarkTheme()
                    ? AppThemData.primary900
                    : AppThemData.primary100
                : themeChange.isDarkTheme()
                    ? AppThemData.greyShade800
                    : AppThemData.greyShade200,
            borderRadius: isMe
                ? const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                    bottomLeft: Radius.circular(12),
                  )
                : const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                    bottomRight: Radius.circular(12),
                  ),
          ),
          child: Column(
            crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              TextCustom(
                title: chatModel.message ?? "",
                fontSize: 14,
                color: isMe
                    ? AppThemData.primaryBlack
                    : themeChange.isDarkTheme()
                        ? AppThemData.primaryWhite
                        : AppThemData.primaryBlack,
              ),
              const SizedBox(height: 10),
              TextCustom(
                title: "${Constant.timestampToDate(chatModel.timestamp!)} at ${Constant.timestampToTime12Hour(chatModel.timestamp!)}",
                fontSize: 12,
                color: isMe
                    ? AppThemData.primaryBlack
                    : themeChange.isDarkTheme()
                        ? AppThemData.primaryWhite
                        : AppThemData.primaryBlack,
              ),
            ],
          ),
        ).paddingOnly(left: isMe == false ? 0 : 70, right: isMe == false ? 70 : 0),
      ),
    ],
  );
}

Container commonView({required BuildContext context, required String title, required String value, required String imageAssets, required Color bgColor, required Color textColor}) {
  final themeChange = Provider.of<DarkThemeProvider>(context);
  return Container(
    padding: const EdgeInsets.all(12),
    width: ResponsiveWidget.isDesktop(context) ? (ScreenSize.width(100, context) - 445) / 4 : (ScreenSize.width(100, context) - 80) / 2,
    decoration: BoxDecoration(
      color: themeChange.isDarkTheme() ? AppThemData.greyShade950 : AppThemData.greyShade50,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: bgColor,
          ),
          padding: const EdgeInsets.all(8),
          child: SvgPicture.asset(
            imageAssets,
            color: textColor,
            height: 20,
            width: 20,
          ),
        ),
        const SizedBox(height: 8),
        TextCustom(
          title: title,
          fontSize: 14,
        ),
        const SizedBox(height: 4),
        TextCustom(
          title: value,
          fontFamily: AppThemeData.bold,
          fontSize: 24,
        )
      ],
    ),
  );
}
