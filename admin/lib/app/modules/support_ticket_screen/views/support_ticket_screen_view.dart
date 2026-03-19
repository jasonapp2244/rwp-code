// ignore_for_file: depend_on_referenced_packages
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
import 'package:admin/app/modules/support_ticket_screen/controllers/support_ticket_screen_controller.dart';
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
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutterflow_paginate_firestore/paginate_firestore.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../routes/app_pages.dart';

class SupportTicketScreenView extends GetView<SupportTicketScreenController> {
  const SupportTicketScreenView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<SupportTicketScreenController>(
        init: SupportTicketScreenController(),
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
                                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    TextCustom(title: controller.title.value.tr, fontSize: 20, fontFamily: AppThemeData.bold),
                                    spaceH(height: 2),
                                    Row(children: [
                                      InkWell(
                                          onTap: () => Get.offAllNamed(Routes.DASHBOARD_SCREEN),
                                          child: TextCustom(title: "Dashboard".tr, fontSize: 14, fontFamily: AppThemeData.medium, color: AppThemData.greyShade500)),
                                      const TextCustom(title: ' / ', fontSize: 14, fontFamily: AppThemeData.medium, color: AppThemData.greyShade500),
                                      TextCustom(title: ' ${controller.title.value.tr} ', fontSize: 14, fontFamily: AppThemeData.medium, color: AppThemData.primary500),
                                    ])
                                  ]),
                                  Row(
                                    children: [
                                      spaceW(),
                                      NumberOfRowsDropDown(
                                        controller: controller,
                                      ),
                                    ],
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
                                                headingRowColor:
                                                    WidgetStateColor.resolveWith((states) => themeChange.isDarkTheme() ? AppThemData.greyShade900 : AppThemData.greyShade100),
                                                columns: [
                                                  CommonUI.dataColumnWidget(context, columnTitle: "Ticket Id".tr, width: 150),
                                                  CommonUI.dataColumnWidget(context,
                                                      columnTitle: "User Name".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.08),
                                                  CommonUI.dataColumnWidget(context,
                                                      columnTitle: "Employee Name".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.08),
                                                  CommonUI.dataColumnWidget(context,
                                                      columnTitle: "Type".tr, width: ResponsiveWidget.isMobile(context) ? 100 : MediaQuery.of(context).size.width * 0.02),
                                                  CommonUI.dataColumnWidget(context,
                                                      columnTitle: "Issue".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.10),
                                                  CommonUI.dataColumnWidget(context,
                                                      columnTitle: "CreatedAt".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.08),
                                                  CommonUI.dataColumnWidget(context,
                                                      columnTitle: "Status".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.08),
                                                  CommonUI.dataColumnWidget(context,
                                                      columnTitle: "Actions".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.08),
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
                                                                        showDialog(context: context, builder: (context) => helpSupportChatDialog(context, ticket, controller));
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
                      ],
                    ),
                  ),
                ))
              ],
            ),
          );
        });
  }
}

Dialog ticketDetailsDialog(BuildContext context, HelpSupportModel ticketModel, SupportTicketScreenController controller) {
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
                      try {
                        if (Constant.checkPermission("Help & Support", "isUpdate") == false) {
                          ShowToastDialog.errorToast("You don't have permission to perform this action".tr);
                          return;
                        }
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

Dialog helpSupportChatDialog(BuildContext context, HelpSupportModel ticketModel, SupportTicketScreenController controller) {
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
              padding: EdgeInsets.zero,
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
                    : AppThemData.greyShade100,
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
                  fontFamily: AppThemeData.regular,
                  fontSize: 14,
                  color: themeChange.isDarkTheme() ? AppThemData.primaryWhite : AppThemData.primaryBlack),
              const SizedBox(height: 10),
              TextCustom(
                  title: "${Constant.timestampToDate(chatModel.timestamp!)} at ${Constant.timestampToTime12Hour(chatModel.timestamp!)}",
                  fontSize: 12,
                  fontFamily: AppThemeData.regular,
                  color: themeChange.isDarkTheme() ? AppThemData.primaryWhite : AppThemData.primaryBlack),
            ],
          ),
        ).paddingOnly(left: isMe == false ? 0 : 70, right: isMe == false ? 70 : 0),
      ),
    ],
  );
}
//   return Scaffold(
//   backgroundColor: themeChange.isDarkTheme() ? AppThemData.greyShade950 : AppThemData.greyShade50,
//   appBar: AppBar(
//   elevation: 0.0,
//   toolbarHeight: 70,
//   automaticallyImplyLeading: false,
//   backgroundColor: themeChange.isDarkTheme() ? AppThemData.primaryBlack : AppThemData.primaryWhite,
//   leadingWidth: 200,
//   leading: Builder(
//   builder: (BuildContext context) {
//   return GestureDetector(
//   onTap: () {
//   if (!ResponsiveWidget.isDesktop(context)) {
//   Scaffold.of(context).openDrawer();
//   }
//   },
//   child: Align(
//   alignment: Alignment.centerLeft,
//   child: !ResponsiveWidget.isDesktop(context)
//   ? Padding(
//   padding: const EdgeInsets.only(left: 10),
//   child: Icon(
//   Icons.menu,
//   size: 30,
//   color: themeChange.isDarkTheme() ? AppThemData.primary500 : AppThemData.primary500,
//   ),
//   )
//       : SizedBox(
//   height: 45,
//   child: InkWell(
//   onTap: () {
//   Get.toNamed(Routes.DASHBOARD_SCREEN);
//   },
//   child: Row(
//   mainAxisAlignment: MainAxisAlignment.center,
//   crossAxisAlignment: CrossAxisAlignment.center,
//   children: [
//   Image.asset(
//   "assets/image/logo.png",
//   height: 45,
//   color: AppThemData.primary500,
//   ),
//   spaceW(),
//   const TextCustom(
//   title: 'My Taxi',
//   color: AppThemData.primary500,
//   fontSize: 30,
//   fontFamily: AppThemeData.semiBold,
//   fontWeight: FontWeight.w700,
//   )
//   ],
//   ),
//   ),
//   ),
//   ),
//   );
//   },
//   ),
//   actions: [
//   GestureDetector(
//   onTap: () {
//   if (themeChange.darkTheme == 1) {
//   themeChange.darkTheme = 0;
//   } else if (themeChange.darkTheme == 0) {
//   themeChange.darkTheme = 1;
//   } else if (themeChange.darkTheme == 2) {
//   themeChange.darkTheme = 0;
//   } else {
//   themeChange.darkTheme = 2;
//   }
//   },
//   child: themeChange.isDarkTheme()
//   ? SvgPicture.asset(
//   "assets/icons/ic_sun.svg",
//   color: AppThemData.yellow600,
//   height: 20,
//   width: 20,
//   )
//       : SvgPicture.asset(
//   "assets/icons/ic_moon.svg",
//   color: AppThemData.blue400,
//   height: 20,
//   width: 20,
//   ),
//   ),
//   spaceW(),
//   const LanguagePopUp(),
//   spaceW(),
//   ProfilePopUp()
//   ],
//   ),
//   drawer: Drawer(
//   width: 270,
//   backgroundColor: themeChange.isDarkTheme() ? AppThemData.primaryBlack : AppThemData.primaryWhite,
//   child: const MenuWidget(),
//   ),
//   body: Row(
//   crossAxisAlignment: CrossAxisAlignment.start,
//   children: [
//   if (ResponsiveWidget.isDesktop(context)) ...{const MenuWidget()},
//   Expanded(
//   child: Padding(
//   padding: paddingEdgeInsets(),
//   child: SingleChildScrollView(
//   physics: const AlwaysScrollableScrollPhysics(),
//   child: Column(
//   mainAxisSize: MainAxisSize.min,
//   mainAxisAlignment: MainAxisAlignment.start,
//   crossAxisAlignment: CrossAxisAlignment.start,
//   children: [
//   ContainerCustom(
//   child: Column(children: [
//   Row(
//   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//   mainAxisSize: MainAxisSize.max,
//   children: [
//   Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//   TextCustom(title: controller.title.value.tr, fontSize: 20, fontFamily: AppThemeData.bold),
//   spaceH(height: 2),
//   Row(children: [
//   GestureDetector(
//   onTap: () => Get.offAllNamed(Routes.DASHBOARD_SCREEN),
//   child: TextCustom(title: 'Dashboard'.tr, fontSize: 14, fontFamily: AppThemeData.medium, color: AppThemData.greyShade500)),
//   const TextCustom(title: ' / ', fontSize: 14, fontFamily: AppThemeData.medium, color: AppThemData.greyShade500),
//   TextCustom(title: ' ${controller.title.value} '.tr, fontSize: 14, fontFamily: AppThemeData.medium, color: AppThemData.primary500)
//   ])
//   ]),
//   NumberOfRowsDropDown(
//   controller: controller,
//   )
//   ],
//   ),
//   spaceH(height: 20),
//   SingleChildScrollView(
//   scrollDirection: Axis.horizontal,
//   child: ConstrainedBox(
//   constraints: BoxConstraints(
//   minWidth:
//   MediaQuery.of(context).size.width - (ResponsiveWidget.isDesktop(context) ? 320 : 0) - paddingEdgeInsets().left - paddingEdgeInsets().right,
//   ),
//   child: ClipRRect(
//   borderRadius: BorderRadius.circular(12),
//   child: controller.isLoading.value
//   ? Padding(
//   padding: paddingEdgeInsets(),
//   child: Constant.loader(),
//   )
//       : controller.currentPageSupportTicketList.isEmpty
//   ? TextCustom(title: "No Data available".tr)
//       : DataTable(
//   horizontalMargin: 20,
//   columnSpacing: 30,
//   dataRowMaxHeight: 65,
//   headingRowHeight: 65,
//   border: TableBorder.all(
//   color: themeChange.isDarkTheme() ? AppThemData.greyShade800 : AppThemData.greyShade100,
//   borderRadius: BorderRadius.circular(12),
//   ),
//   headingRowColor:
//   WidgetStateColor.resolveWith((states) => themeChange.isDarkTheme() ? AppThemData.greyShade800 : AppThemData.greyShade100),
//   columns: [
//   CommonUI.dataColumnWidget(context, columnTitle: "Name".tr, width: MediaQuery.of(context).size.width * 0.1),
//   CommonUI.dataColumnWidget(context, columnTitle: "Reason".tr, width: MediaQuery.of(context).size.width * 0.2),
//   CommonUI.dataColumnWidget(context, columnTitle: "Type".tr, width: MediaQuery.of(context).size.width * 0.1),
//   CommonUI.dataColumnWidget(context, columnTitle: "Status".tr, width: MediaQuery.of(context).size.width * 0.05),
//   CommonUI.dataColumnWidget(context, columnTitle: "Actions".tr, width: MediaQuery.of(context).size.width * 0.05),
//   ],
//   rows: controller.currentPageSupportTicketList
//       .map((supportTicketModel) => DataRow(cells: [
//   DataCell(FutureBuilder(
//   future: supportTicketModel.type == "customer"
//   ? FireStoreUtils.getCustomerByCustomerID(supportTicketModel.userId.toString())
//       : FireStoreUtils.getDriverByDriverID(supportTicketModel.userId.toString()),
//   builder: (BuildContext context, AsyncSnapshot<Object?> snapshot) {
//   switch (snapshot.connectionState) {
//   case ConnectionState.waiting:
//   return const SizedBox();
//   default:
//   if (snapshot.hasError) {
//   return Text("Error ; ${snapshot.error}");
//   } else {
//   var userName = (supportTicketModel.type == "customer"
//   ? (snapshot.data as UserModel).fullName
//       : (snapshot.data as DriverUserModel).fullName);
//   return TextCustom(title: userName!.isEmpty ? "N/A" : userName.toString());
//   }
//   }
//   },
//   )),
//   DataCell(TextCustom(title: supportTicketModel.title!.isEmpty ? "N/A" : supportTicketModel.title.toString())),
//   DataCell(TextCustom(title: supportTicketModel.type == "customer" ? "Customer".tr : "Driver".tr)),
//   DataCell(Container(
//   decoration: BoxDecoration(
//   borderRadius: BorderRadius.circular(4),
//   color: supportTicketModel.status == "pending"
//   ? AppThemData.primary500.withOpacity(0.2)
//       : supportTicketModel.status == "accepted"
//   ? AppThemData.green500.withOpacity(0.2)
//       : AppThemData.red500.withOpacity(0.2),
//   ),
//   child: Padding(
//   padding: const EdgeInsets.all(6.0),
//   child: TextCustom(
//   title: supportTicketModel.status == "pending"
//   ? "Pending"
//       : supportTicketModel.status == "accepted"
//   ? "Accepted"
//       : "Rejected",
//   color: supportTicketModel.status == "pending"
//   ? AppThemData.primary600
//       : supportTicketModel.status == "accepted"
//   ? AppThemData.green600
//       : AppThemData.red600,
//   ),
//   ),
//   )),
//   DataCell(IconButton(
//   onPressed: () {
//   controller.notesController.value.clear();
//   showDialog(context: context, builder: (context) => supportTicketDetail(context, supportTicketModel, controller));
//   },
//   icon: const Icon(
//   Icons.info_outline,
//   color: AppThemData.greyShade500,
//   ),
//   ))
//   ]))
//       .toList())),
//   ),
//   ),
//   spaceH(),
//   ResponsiveWidget.isMobile(context)
//   ? SingleChildScrollView(
//   scrollDirection: Axis.horizontal,
//   child: Visibility(
//   visible: controller.totalPage.value > 1,
//   child: Row(
//   mainAxisAlignment: MainAxisAlignment.end,
//   children: [
//   Align(
//   alignment: Alignment.centerRight,
//   child: WebPagination(
//   currentPage: controller.currentPage.value,
//   totalPage: controller.totalPage.value,
//   displayItemCount: controller.pageValue("5"),
//   onPageChanged: (page) {
//   controller.currentPage.value = page;
//   controller.setPagination(controller.totalItemPerPage.value);
//   }),
//   ),
//   ],
//   ),
//   ),
//   )
//       : Visibility(
//   visible: controller.totalPage.value > 1,
//   child: Row(
//   mainAxisAlignment: MainAxisAlignment.end,
//   children: [
//   Align(
//   alignment: Alignment.centerRight,
//   child: WebPagination(
//   currentPage: controller.currentPage.value,
//   totalPage: controller.totalPage.value,
//   displayItemCount: controller.pageValue("5"),
//   onPageChanged: (page) {
//   controller.currentPage.value = page;
//   controller.setPagination(controller.totalItemPerPage.value);
//   }),
//   ),
//   ],
//   ),
//   ),
//   ]))
//   ],
//   ),
//   ),
//   ))
//   ],
//   ),
//   );
//   Dialog supportTicketDetail(BuildContext context, SupportTicketModel ticketModel, SupportTicketScreenController controller) {
//     final themeChange = Provider.of<DarkThemeProvider>(context);
//     return Dialog(
//       backgroundColor: themeChange.isDarkTheme() ? AppThemData.greyShade950 : AppThemData.greyShade50,
//       shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8.0))),
//       alignment: Alignment.topCenter,
//       child: SizedBox(
//         width: 500,
//         child: SingleChildScrollView(
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Row(
//                 children: [
//                   Container(
//                       padding: const EdgeInsets.all(24),
//                       decoration: BoxDecoration(
//                         borderRadius: const BorderRadius.only(topLeft: Radius.circular(8.0), topRight: Radius.circular(8.0)),
//                         color: themeChange.isDarkTheme() ? AppThemData.greyShade900 : AppThemData.greyShade100,
//                       ),
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           TextCustom(title: '${controller.title}'.tr, fontSize: 18),
//                           InkWell(
//                             onTap: () {
//                               Navigator.pop(context);
//                             },
//                             child: Icon(
//                               Icons.close,
//                               size: 25,
//                               color: themeChange.isDarkTheme() ? AppThemData.primaryWhite : AppThemData.primaryBlack,
//                             ),
//                           )
//                         ],
//                       )).expand(),
//                 ],
//               ),
//               Padding(
//                 padding: const EdgeInsets.all(24),
//                 child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
//                   Container(
//                     decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(8), border: Border.all(color: themeChange.isDarkTheme() ? AppThemData.greyShade700 : AppThemData.greyShade200)),
//                     child: Column(
//                       children: [
//                         Padding(
//                           padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
//                           child: Row(
//                             children: [
//                               Text(
//                                 "Id".tr,
//                                 style: TextStyle(
//                                     fontSize: 14, color: themeChange.isDarkTheme() ? AppThemData.greyShade300 : AppThemData.greyShade600, fontFamily: AppThemeData.medium),
//                               ).expand(),
//                               TextCustom(
//                                 title: "# ${ticketModel.id}",
//                                 color: themeChange.isDarkTheme() ? AppThemData.greyShade25 : AppThemData.greyShade950,
//                                 fontSize: 16,
//                                 fontFamily: AppThemeData.medium,
//                               )
//                             ],
//                           ),
//                         ),
//                         Divider(
//                           color: themeChange.isDarkTheme() ? AppThemData.greyShade700 : AppThemData.greyShade200,
//                         ),
//                         Padding(
//                           padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
//                           child: Row(
//                             children: [
//                               Text(
//                                 "User Name".tr,
//                                 style: TextStyle(
//                                     fontSize: 14, color: themeChange.isDarkTheme() ? AppThemData.greyShade300 : AppThemData.greyShade600, fontFamily: AppThemeData.medium),
//                               ).expand(),
//                               FutureBuilder(
//                                 future: ticketModel.type == "customer"
//                                     ? FireStoreUtils.getCustomerByCustomerID(ticketModel.userId.toString())
//                                     : FireStoreUtils.getDriverByDriverID(ticketModel.userId.toString()),
//                                 builder: (BuildContext context, AsyncSnapshot<Object?> snapshot) {
//                                   switch (snapshot.connectionState) {
//                                     case ConnectionState.waiting:
//                                       return const SizedBox();
//                                     default:
//                                       if (snapshot.hasError) {
//                                         return Text("Error ; ${snapshot.error}");
//                                       } else {
//                                         var userName = ticketModel.type == "customer" ? (snapshot.data as UserModel).fullName : (snapshot.data as DriverUserModel).fullName;
//                                         return TextCustom(
//                                           title: userName!.isEmpty ? "N/A" : userName.toString(),
//                                           color: themeChange.isDarkTheme() ? AppThemData.greyShade25 : AppThemData.greyShade950,
//                                           fontSize: 16,
//                                           fontFamily: AppThemeData.medium,
//                                         );
//                                       }
//                                   }
//                                 },
//                               )
//                             ],
//                           ),
//                         ),
//                         Divider(
//                           color: themeChange.isDarkTheme() ? AppThemData.greyShade700 : AppThemData.greyShade200,
//                         ),
//                         Padding(
//                           padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
//                           child: Row(
//                             children: [
//                               Text(
//                                 "Type".tr,
//                                 style: TextStyle(
//                                     fontSize: 14, color: themeChange.isDarkTheme() ? AppThemData.greyShade300 : AppThemData.greyShade600, fontFamily: AppThemeData.medium),
//                               ).expand(),
//                               TextCustom(
//                                 title: ticketModel.type == "customer" ? "Customer" : "Driver",
//                                 color: themeChange.isDarkTheme() ? AppThemData.greyShade25 : AppThemData.greyShade950,
//                                 fontSize: 16,
//                                 fontFamily: AppThemeData.medium,
//                               )
//                             ],
//                           ),
//                         ),
//                         Divider(
//                           color: themeChange.isDarkTheme() ? AppThemData.greyShade700 : AppThemData.greyShade200,
//                         ),
//                         Padding(
//                           padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
//                           child: Row(
//                             children: [
//                               Text(
//                                 "Date".tr,
//                                 style: TextStyle(
//                                     fontSize: 14, color: themeChange.isDarkTheme() ? AppThemData.greyShade300 : AppThemData.greyShade600, fontFamily: AppThemeData.medium),
//                               ).expand(),
//                               TextCustom(
//                                 title: Constant.timestampToDate(ticketModel.createAt!),
//                                 color: themeChange.isDarkTheme() ? AppThemData.greyShade25 : AppThemData.greyShade950,
//                                 fontSize: 16,
//                                 fontFamily: AppThemeData.medium,
//                               )
//                             ],
//                           ),
//                         ),
//                         const SizedBox(
//                           height: 8,
//                         )
//                       ],
//                     ),
//                   ),
//                   12.height,
//                   Container(
//                     decoration: BoxDecoration(color: themeChange.isDarkTheme() ? AppThemData.greyShade900 : AppThemData.greyShade100, borderRadius: BorderRadius.circular(8)),
//                     child: Padding(
//                       padding: const EdgeInsets.all(16.0),
//                       child: Column(
//                         mainAxisSize: MainAxisSize.min,
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Row(
//                             children: [
//                               TextCustom(
//                                 title: ticketModel.title.toString(),
//                                 fontSize: 16,
//                                 fontFamily: AppThemeData.bold,
//                                 color: themeChange.isDarkTheme() ? AppThemData.primaryWhite : AppThemData.primaryBlack,
//                               ).expand(),
//                               Container(
//                                 decoration: BoxDecoration(
//                                   borderRadius: BorderRadius.circular(4),
//                                   color: ticketModel.status == "pending"
//                                       ? AppThemData.primary500.withOpacity(0.2)
//                                       : ticketModel.status == "accepted"
//                                           ? AppThemData.green500.withOpacity(0.2)
//                                           : AppThemData.red500.withOpacity(0.2),
//                                 ),
//                                 child: Padding(
//                                   padding: const EdgeInsets.all(6.0),
//                                   child: TextCustom(
//                                     title: ticketModel.status == "pending"
//                                         ? "Pending"
//                                         : ticketModel.status == "accepted"
//                                             ? "Accepted"
//                                             : "Rejected",
//                                     color: ticketModel.status == "pending"
//                                         ? AppThemData.primary600
//                                         : ticketModel.status == "accepted"
//                                             ? AppThemData.green600
//                                             : AppThemData.red600,
//                                   ),
//                                 ),
//                               )
//                             ],
//                           ),
//                           4.height,
//                           TextCustom(
//                               title: ticketModel.subject.toString(),
//                               fontSize: 14,
//                               fontFamily: AppThemeData.medium,
//                               color: themeChange.isDarkTheme() ? AppThemData.primaryWhite : AppThemData.primaryBlack),
//                           8.height,
//                           TextCustom(
//                               title: ticketModel.description.toString(),
//                               maxLine: 2,
//                               fontSize: 14,
//                               fontFamily: AppThemeData.regular,
//                               color: themeChange.isDarkTheme() ? AppThemData.greyShade200 : AppThemData.greyShade900),
//                           12.height,
//                           SizedBox(
//                             height: 60,
//                             child: ListView.builder(
//                                 scrollDirection: Axis.horizontal,
//                                 shrinkWrap: true,
//                                 itemCount: ticketModel.attachments!.length,
//                                 itemBuilder: (context, index) {
//                                   return Padding(
//                                       padding: const EdgeInsets.only(right: 8),
//                                       child: ClipRRect(
//                                         borderRadius: BorderRadius.circular(8),
//                                         child: GestureDetector(
//                                           onTap: () {
//                                             viewURLImage(ticketModel.attachments![index].toString());
//                                           },
//                                           child: CachedNetworkImage(
//                                             imageUrl: ticketModel.attachments![index],
//                                             height: 80,
//                                             width: 80,
//                                             fit: BoxFit.fill,
//                                             progressIndicatorBuilder: (context, url, downloadProgress) => const Center(
//                                               child: CircularProgressIndicator(color: Colors.black),
//                                             ),
//                                           ),
//                                         ),
//                                       ));
//                                 }),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                   12.height,
//                   Container(
//                     width: MediaQuery.of(context).size.width,
//                     decoration: BoxDecoration(color: themeChange.isDarkTheme() ? AppThemData.greyShade900 : AppThemData.greyShade100, borderRadius: BorderRadius.circular(8)),
//                     child: Padding(
//                       padding: const EdgeInsets.all(16.0),
//                       child: Column(
//                         mainAxisSize: MainAxisSize.min,
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           TextCustom(
//                             title: "Notes :".tr,
//                             fontSize: 16,
//                             fontFamily: AppThemeData.bold,
//                           ),
//                           10.height,
//                           ticketModel.status == "pending"
//                               ? TextFormField(
//                                   validator: (value) => value != null && value.isNotEmpty ? null : 'required',
//                                   cursorColor: themeChange.isDarkTheme() ? AppThemData.greyShade50 : AppThemData.greyShade950,
//                                   textCapitalization: TextCapitalization.sentences,
//                                   controller: controller.notesController.value,
//                                   textAlign: TextAlign.start,
//                                   maxLines: 1,
//
//                                   // inputFormatters: inputFormatters,
//
//                                   style: TextStyle(
//                                       fontSize: 14, color: themeChange.isDarkTheme() ? AppThemData.greyShade50 : AppThemData.greyShade950, fontFamily: AppThemeData.medium),
//                                   decoration: InputDecoration(
//                                       errorStyle: const TextStyle(fontFamily: AppThemeData.medium, fontSize: 14, color: Colors.red),
//                                       isDense: true,
//                                       filled: true,
//                                       enabled: true,
//                                       fillColor: themeChange.isDarkTheme() ? AppThemData.primaryBlack : AppThemData.greyShade200,
//                                       disabledBorder: OutlineInputBorder(
//                                         borderRadius: const BorderRadius.all(Radius.circular(8)),
//                                         borderSide: BorderSide(
//                                           color: themeChange.isDarkTheme() ? AppThemData.greyShade950 : AppThemData.greyShade200,
//                                         ),
//                                       ),
//                                       focusedBorder: OutlineInputBorder(
//                                         borderRadius: const BorderRadius.all(Radius.circular(8)),
//                                         borderSide: BorderSide(
//                                           color: themeChange.isDarkTheme() ? AppThemData.greyShade950 : AppThemData.greyShade200,
//                                         ),
//                                       ),
//                                       enabledBorder: OutlineInputBorder(
//                                         borderRadius: const BorderRadius.all(Radius.circular(8)),
//                                         borderSide: BorderSide(
//                                           color: themeChange.isDarkTheme() ? AppThemData.greyShade950 : AppThemData.greyShade200,
//                                         ),
//                                       ),
//                                       errorBorder: OutlineInputBorder(
//                                         borderRadius: const BorderRadius.all(Radius.circular(8)),
//                                         borderSide: BorderSide(
//                                           color: themeChange.isDarkTheme() ? AppThemData.greyShade950 : AppThemData.greyShade200,
//                                         ),
//                                       ),
//                                       border: OutlineInputBorder(
//                                         borderRadius: const BorderRadius.all(Radius.circular(8)),
//                                         borderSide: BorderSide(
//                                           color: themeChange.isDarkTheme() ? AppThemData.greyShade950 : AppThemData.greyShade200,
//                                         ),
//                                       ),
//                                       hintText: "Enter Note".tr,
//                                       hintStyle: TextStyle(
//                                           fontSize: 14,
//                                           color: themeChange.isDarkTheme() ? AppThemData.greyShade400 : AppThemData.greyShade950,
//                                           fontWeight: FontWeight.w500,
//                                           fontFamily: AppThemeData.medium)),
//                                 )
//                               : Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text(ticketModel.notes.toString(),
//                                         maxLines: 3,
//                                         overflow: TextOverflow.ellipsis,
//                                         style: TextStyle(
//                                             fontFamily: AppThemeData.medium, fontSize: 16, color: themeChange.isDarkTheme() ? AppThemData.greyShade200 : AppThemData.greyShade900)),
//                                   ],
//                                 ),
//                         ],
//                       ),
//                     ),
//                   ),
//                   if (ticketModel.status == "pending")
//                     Column(
//                       children: [
//                         20.height,
//                         Row(
//                           children: [
//                             const Spacer(),
//                             CustomButtonWidget(
//                                 buttonTitle: "Approved".tr,
//                                 buttonColor: AppThemData.green500,
//                                 height: 45,
//                                 onPress: () async {
//                                   if (Constant.isDemo) {
//                                     DialogBox.demoDialogBox();
//                                   } else {
//                                     // Constant.waitingLoader();
//                                     if (controller.notesController.value.text.isNotEmpty) {
//                                       controller.isLoading.value = true;
//                                       try {
//                                         await FirebaseFirestore.instance
//                                             .collection(CollectionName.supportTicket)
//                                             .doc(ticketModel.id)
//                                             .update({'notes': controller.notesController.value.text, 'status': "accepted", 'updateAt': Timestamp.now()});
//                                         ShowToastDialog.successToast("Support Ticket Accepted".tr);
//                                         Get.back();
//                                         controller.getData();
//                                         // ticketController.isLoading.value = false;
//                                       } catch (e) {
//                                         ShowToastDialog.errorToast("Something went Wrong, Please try later!".tr);
//                                         log("Error : $e");
//                                       }
//                                     } else {
//                                       ShowToastDialog.errorToast("Please enter a note!".tr);
//                                       controller.isLoading.value = false;
//                                     }
//                                   }
//                                 }),
//                             const SizedBox(width: 16),
//                             CustomButtonWidget(
//                                 buttonTitle: "Rejected".tr,
//                                 buttonColor: AppThemData.red500,
//                                 height: 45,
//                                 onPress: () async {
//                                   if (Constant.isDemo) {
//                                     DialogBox.demoDialogBox();
//                                   } else {
//                                     if (controller.notesController.value.text.isNotEmpty) {
//                                       controller.isLoading.value = true;
//                                       await FirebaseFirestore.instance
//                                           .collection(CollectionName.supportTicket)
//                                           .doc(ticketModel.id)
//                                           .update({'notes': controller.notesController.value.text, 'status': "rejected", 'updateAt': Timestamp.now()});
//
//                                       await FirebaseFirestore.instance
//                                           .collection(ticketModel.type == "customer" ? CollectionName.users : CollectionName.drivers)
//                                           .doc(ticketModel.userId)
//                                           .update({'isActive': false});
//
//                                       ShowToastDialog.successToast("Support Ticket Rejected".tr);
//                                       Get.back();
//                                       controller.getData();
//                                     } else {
//                                       ShowToastDialog.errorToast("Please enter a note!".tr);
//                                       controller.isLoading.value = false;
//                                     }
//                                   }
//                                 }),
//                           ],
//                         ),
//                       ],
//                     ),
//                 ]),
//               )
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
