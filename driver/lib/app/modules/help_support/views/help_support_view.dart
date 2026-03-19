// ignore_for_file: depend_on_referenced_packages

import 'package:driver/app/models/help_support_model.dart';
import 'package:driver/app/modules/create_support_ticket/views/create_support_ticket_view.dart';
import 'package:driver/app/modules/help_chat_screen/views/help_chat_screen_view.dart';
import 'package:driver/constant/booking_status.dart';
import 'package:driver/constant/constant.dart';
import 'package:driver/constant_widgets/app_bar_with_border.dart';
import 'package:driver/constant_widgets/round_shape_button.dart';
import 'package:driver/constant_widgets/show_toast_dialog.dart';
import 'package:driver/theme/app_them_data.dart';
import 'package:driver/utils/dark_theme_provider.dart';
import 'package:driver/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../controllers/help_support_controller.dart';

class HelpSupportView extends GetView<HelpSupportController> {
  const HelpSupportView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX(
      init: HelpSupportController(),
      builder: (controller) {
        return Scaffold(
            backgroundColor: themeChange.isDarkTheme() ? AppThemData.black : AppThemData.white,
            appBar: AppBarWithBorder(
              title: "Help & Support".tr,
              bgColor: themeChange.isDarkTheme() ? AppThemData.black : AppThemData.white,
            ),
            body: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Obx(() {
                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: controller.activeChats.length,
                        itemBuilder: (context, index) {
                          HelpSupportModel support = controller.activeChats[index];
                          return GestureDetector(
                            onTap: () {
                              Get.to(() => HelpChatScreenView(), arguments: {"supportModel": support});
                            },
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: themeChange.isDarkTheme() ? AppThemData.grey950 : AppThemData.grey50,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: themeChange.isDarkTheme() ? AppThemData.primary950 : AppThemData.primary100,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.support_agent,
                                      color: AppThemData.primary500,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Booking Id :",
                                          style: GoogleFonts.inter(
                                              fontSize: 12, fontWeight: FontWeight.w500, color: themeChange.isDarkTheme() ? AppThemData.grey200 : AppThemData.grey800),
                                        ),
                                        Text(
                                          support.bookingId.toString(),
                                          style: GoogleFonts.inter(
                                              fontSize: 14, fontWeight: FontWeight.w500, color: themeChange.isDarkTheme() ? AppThemData.grey300 : AppThemData.grey700),
                                        ),
                                        Divider(
                                          color: themeChange.isDarkTheme() ? AppThemData.grey800 : AppThemData.grey200,
                                        ),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                support.issue.toString(),
                                                maxLines: 3,
                                                style: GoogleFonts.inter(
                                                    fontSize: 14, fontWeight: FontWeight.w700, color: themeChange.isDarkTheme() ? AppThemData.grey50 : AppThemData.grey950),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: SupportTicketStatus.getStatusContainerColor(support.status, themeChange.isDarkTheme()),
                                                borderRadius: BorderRadius.circular(20),
                                              ),
                                              child: Text(
                                                SupportTicketStatus.getStatusText(support.status),
                                                style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: SupportTicketStatus.getStatusColor(support.status)),
                                              ),
                                            ),
                                          ],
                                        )
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    }),
                    SizedBox(height: 16),
                    Container(
                      margin: EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: themeChange.isDarkTheme() ? AppThemData.grey950 : AppThemData.grey50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListView.separated(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          itemCount: controller.supportReasonList.length,
                          itemBuilder: (context, index) {
                            HelpReasonModel reason = controller.supportReasonList[index];
                            return Obx(() {
                              final bool isExpanded = controller.expandedIndexes.contains(index);
                              return Column(
                                children: [
                                  ListTile(
                                    dense: true,
                                    contentPadding: const EdgeInsets.only(
                                      left: 16,
                                      right: 8,
                                    ),
                                    title: Text(
                                      reason.reason.toString(),
                                      maxLines: 2,
                                      style:
                                          GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w500, color: themeChange.isDarkTheme() ? AppThemData.grey50 : AppThemData.grey950),
                                    ),
                                    trailing: Icon(
                                      isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                                      color: themeChange.isDarkTheme() ? AppThemData.grey400 : AppThemData.grey600,
                                    ),
                                    onTap: () {
                                      controller.toggleExpand(index);
                                    },
                                  ),
                                  if (isExpanded)
                                    Container(
                                      width: double.infinity,
                                      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: themeChange.isDarkTheme() ? AppThemData.grey900 : AppThemData.grey25,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            reason.description.toString(),
                                            maxLines: 8,
                                            style: GoogleFonts.inter(
                                                fontSize: 14, fontWeight: FontWeight.w400, color: themeChange.isDarkTheme() ? AppThemData.grey300 : AppThemData.grey700),
                                          ),
                                          SizedBox(height: 8),
                                          RoundShapeButton(
                                              title: "CHAT WITH US".tr,
                                              buttonColor: AppThemData.primary500,
                                              buttonTextColor: AppThemData.black,
                                              size: const Size(200, 42),
                                              onTap: () async {
                                                if (controller.isChatAlreadyOpen.value && controller.activeChats.isNotEmpty) {
                                                  Get.to(() => HelpChatScreenView(), arguments: {"supportModel": controller.activeChats.first});
                                                  return;
                                                }
                                                if (reason.allowImageUpload == true) {
                                                  Get.to(() => CreateSupportTicketView(), arguments: {
                                                    controller.rideType.value == "cab"
                                                        ? "bookingModel"
                                                        : controller.rideType.value == "intercity"
                                                            ? "intercityModel"
                                                            : controller.rideType.value == "parcel"
                                                                ? "parcelModel"
                                                                : "rentalModel": controller.rideType.value == "cab"
                                                        ? controller.bookingModel.value
                                                        : controller.rideType.value == "intercity"
                                                            ? controller.intercityModel.value
                                                            : controller.rideType.value == "parcel"
                                                                ? controller.parcelModel.value
                                                                : controller.rentalModel.value,
                                                    "issueTitle": reason.reason,
                                                    "type": controller.rideType.value,
                                                  });
                                                } else {
                                                  ShowToastDialog.showLoader("Please wait".tr);
                                                  HelpSupportModel supportModel = HelpSupportModel();
                                                  supportModel.id = Constant.getUuid();
                                                  supportModel.issue = reason.reason.toString();
                                                  supportModel.bookingId = controller.rideType.value == "cab"
                                                      ? controller.bookingModel.value.id.toString()
                                                      : controller.rideType.value == "intercity"
                                                          ? controller.intercityModel.value.id.toString()
                                                          : controller.rideType.value == "parcel"
                                                              ? controller.parcelModel.value.id.toString()
                                                              : controller.rentalModel.value.id.toString();
                                                  supportModel.userId = FireStoreUtils.getCurrentUid();
                                                  supportModel.rideType = controller.rideType.value;
                                                  supportModel.status = SupportTicketStatus.ticketPending;
                                                  supportModel.openAt = Timestamp.now();
                                                  supportModel.type = Constant.typeDriver;
                                                  try {
                                                    await FireStoreUtils.addHelpSupportTicket(supportModel);
                                                    ShowToastDialog.closeLoader();
                                                  } catch (error) {
                                                    ShowToastDialog.closeLoader();
                                                    ShowToastDialog.showToast("Something Went Wrong!".tr);
                                                  }
                                                  Get.to(() => HelpChatScreenView(), arguments: {"supportModel": supportModel});
                                                }
                                              }),
                                        ],
                                      ),
                                    ),
                                ],
                              );
                            });
                          },
                          separatorBuilder: (context, index) => Divider(
                                height: 1,
                                thickness: 1,
                                color: themeChange.isDarkTheme() ? AppThemData.grey700 : AppThemData.grey200,
                              )),
                    ),
                    SizedBox(height: 16),
                    controller.pastChats.isEmpty
                        ? SizedBox()
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "PAST CONVERSATIONS",
                                style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: themeChange.isDarkTheme() ? AppThemData.grey50 : AppThemData.grey950),
                              ),
                              SizedBox(height: 10),
                              ListView.builder(
                                shrinkWrap: true,
                                itemCount: controller.pastChats.length,
                                itemBuilder: (context, index) {
                                  HelpSupportModel supportModel = controller.pastChats[index];
                                  return GestureDetector(
                                    onTap: () {
                                      Get.to(() => HelpChatScreenView(), arguments: {"supportModel": supportModel});
                                    },
                                    child: Container(
                                      margin: const EdgeInsets.only(bottom: 16),
                                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                                      decoration:
                                          BoxDecoration(borderRadius: BorderRadius.circular(12), color: themeChange.isDarkTheme() ? AppThemData.grey950 : AppThemData.grey50),
                                      child: Column(
                                        children: [
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  supportModel.issue.toString(),
                                                  maxLines: 3,
                                                  style: GoogleFonts.inter(
                                                      fontSize: 14, fontWeight: FontWeight.w700, color: themeChange.isDarkTheme() ? AppThemData.grey50 : AppThemData.grey950),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                                decoration: BoxDecoration(
                                                  color: SupportTicketStatus.getStatusContainerColor(supportModel.status, themeChange.isDarkTheme()),
                                                  borderRadius: BorderRadius.circular(20),
                                                ),
                                                child: Text(
                                                  SupportTicketStatus.getStatusText(supportModel.status),
                                                  style:
                                                      GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: SupportTicketStatus.getStatusColor(supportModel.status)),
                                                ),
                                              ),
                                            ],
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(vertical: 2.0),
                                            child: Divider(
                                              color: themeChange.isDarkTheme() ? AppThemData.grey800 : AppThemData.grey200,
                                            ),
                                          ),
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      "Booking Id :",
                                                      style: GoogleFonts.inter(
                                                          fontSize: 12, fontWeight: FontWeight.w500, color: themeChange.isDarkTheme() ? AppThemData.grey200 : AppThemData.grey800),
                                                    ),
                                                    Text(
                                                      supportModel.bookingId.toString(),
                                                      style: GoogleFonts.inter(
                                                          fontSize: 14, fontWeight: FontWeight.w500, color: themeChange.isDarkTheme() ? AppThemData.grey300 : AppThemData.grey700),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(vertical: 2.0),
                                            child: Divider(
                                              color: themeChange.isDarkTheme() ? AppThemData.grey800 : AppThemData.grey200,
                                            ),
                                          ),
                                          if (supportModel.openAt != null && supportModel.openAt.toString().isNotEmpty) ...[
                                            Row(
                                              children: [
                                                Text(
                                                  "Open At :",
                                                  style: GoogleFonts.inter(
                                                      fontSize: 12, fontWeight: FontWeight.w500, color: themeChange.isDarkTheme() ? AppThemData.grey200 : AppThemData.grey800),
                                                ),
                                                Text(
                                                  " ${Constant.timestampToDate(supportModel.openAt!)} at ${Constant.timestampToTime12Hour(supportModel.openAt!)}",
                                                  style: GoogleFonts.inter(
                                                      fontSize: 14, fontWeight: FontWeight.w500, color: themeChange.isDarkTheme() ? AppThemData.grey300 : AppThemData.grey700),
                                                )
                                              ],
                                            ),
                                          ],
                                          if (supportModel.closeAt != null && supportModel.closeAt.toString().isNotEmpty) ...[
                                            SizedBox(height: 4),
                                            Row(
                                              children: [
                                                Text(
                                                  "Close At :",
                                                  style: GoogleFonts.inter(
                                                      fontSize: 12, fontWeight: FontWeight.w500, color: themeChange.isDarkTheme() ? AppThemData.grey200 : AppThemData.grey800),
                                                ),
                                                Text(
                                                  " ${Constant.timestampToDate(supportModel.closeAt!)} at ${Constant.timestampToTime12Hour(supportModel.closeAt!)}",
                                                  style: GoogleFonts.inter(
                                                      fontSize: 14, fontWeight: FontWeight.w500, color: themeChange.isDarkTheme() ? AppThemData.grey300 : AppThemData.grey700),
                                                )
                                              ],
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          )
                  ],
                ),
              ),
            ));
      },
    );
  }
}
