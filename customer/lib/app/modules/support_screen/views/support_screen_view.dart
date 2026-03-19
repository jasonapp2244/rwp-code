import 'package:customer/app/models/help_support_model.dart';
import 'package:customer/app/modules/help_chat_screen/views/help_chat_screen_view.dart';
import 'package:customer/app/modules/support_screen/controllers/support_screen_controller.dart';
import 'package:customer/constant/booking_status.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/theme/app_them_data.dart';
import 'package:customer/utils/dark_theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class SupportScreenView extends GetView<SupportScreenController> {
  const SupportScreenView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<SupportScreenController>(
        init: SupportScreenController(),
        builder: (controller) {
          return Scaffold(
            backgroundColor: themeChange.isDarkTheme() ? AppThemData.black : AppThemData.white,
            body: controller.isLoading.value
                ? Constant.loader()
                : controller.supportTickets.isEmpty
                    ? Constant.showEmptyView(message: "No Tickets Found")
                    : ListView.builder(
                        shrinkWrap: true,
                        padding: EdgeInsets.all(16),
                        itemCount: controller.supportTickets.length,
                        itemBuilder: (context, index) {
                          HelpSupportModel supportModel = controller.supportTickets[index];
                          return GestureDetector(
                            onTap: () {
                              Get.to(() => HelpChatScreenView(), arguments: {"supportModel": supportModel});
                            },
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                              decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: themeChange.isDarkTheme() ? AppThemData.grey950 : AppThemData.grey50),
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
                                          style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: SupportTicketStatus.getStatusColor(supportModel.status)),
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
          );
          // return Scaffold(
          //     floatingActionButton: FloatingActionButton(
          //         elevation: 0,
          //         onPressed: () {
          //           Get.toNamed(Routes.CREATE_SUPPORT_TICKET)!.then((value) {
          //             if (value == true) {
          //               controller.getData();
          //             }
          //           });
          //         },
          //         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(52)),
          //         backgroundColor: AppThemData.primary500,
          //         child: const Icon(
          //           Icons.add,
          //           size: 28,
          //           color: AppThemData.white,
          //         )),
          //     body: (controller.isLoading.value)
          //         ? Constant.loader()
          //         : (controller.supportTicketList.isEmpty)
          //             ? Constant.showEmptyView(message: "No Ticket Found".tr)
          //             : ListView.builder(
          //                 shrinkWrap: true,
          //                 padding: const EdgeInsets.all(16),
          //                 itemCount: controller.supportTicketList.length,
          //                 itemBuilder: (context, index) {
          //                   return InkWell(
          //                     onTap: () {
          //                       Get.toNamed(Routes.SUPPORT_TICKET_DETAILS, arguments: {"supportTicket": controller.supportTicketList[index]});
          //                     },
          //                     child: Container(
          //                       margin: const EdgeInsets.only(bottom: 16),
          //                       padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
          //                       decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: themeChange.isDarkTheme() ? AppThemData.grey900 : AppThemData.grey50),
          //                       child: Column(
          //                         crossAxisAlignment: CrossAxisAlignment.start,
          //                         children: [
          //                           Row(
          //                             children: [
          //                               Expanded(
          //                                   child: Text(
          //                                 controller.supportTicketList[index].title.toString(),
          //                                 style: GoogleFonts.inter(
          //                                     fontSize: 16, fontWeight: FontWeight.w500, color: themeChange.isDarkTheme() ? AppThemData.grey25 : AppThemData.grey950),
          //                               )),
          //                               const SizedBox(
          //                                 width: 8,
          //                               ),
          //                               Text(
          //                                 controller.supportTicketList[index].status.toString() == "pending"
          //                                     ? "Pending"
          //                                     : controller.supportTicketList[index].status.toString() == "accepted"
          //                                         ? "Accepted"
          //                                         : "Rejected",
          //                                 style: GoogleFonts.inter(
          //                                   fontSize: 12,
          //                                   fontWeight: FontWeight.w500,
          //                                   color: (controller.supportTicketList[index].status.toString() == "pending"
          //                                       ? AppThemData.primary400
          //                                       : (controller.supportTicketList[index].status.toString() == "accepted" ? AppThemData.success500 : AppThemData.error08)),
          //                                 ),
          //                               )
          //                             ],
          //                           ),
          //                           const SizedBox(
          //                             height: 4,
          //                           ),
          //                           Text(
          //                             controller.supportTicketList[index].description.toString(),
          //                             maxLines: 3,
          //                             overflow: TextOverflow.ellipsis,
          //                             style: GoogleFonts.inter(
          //                                 fontSize: 14, fontWeight: FontWeight.w400, color: themeChange.isDarkTheme() ? AppThemData.grey400 : AppThemData.grey500),
          //                           ),
          //                           const SizedBox(
          //                             height: 4,
          //                           ),
          //                           Row(
          //                             children: [
          //                               Text(
          //                                 "${Constant.timestampToDate(controller.supportTicketList[index].createAt!)}, ",
          //                                 style: GoogleFonts.inter(
          //                                     fontSize: 12, fontWeight: FontWeight.w400, color: themeChange.isDarkTheme() ? AppThemData.grey300 : AppThemData.grey600),
          //                               ),
          //                               Text(
          //                                 Constant.timestampToTime12Hour(controller.supportTicketList[index].createAt!),
          //                                 style: GoogleFonts.inter(
          //                                     fontSize: 12, fontWeight: FontWeight.w400, color: themeChange.isDarkTheme() ? AppThemData.grey300 : AppThemData.grey600),
          //                               ),
          //                             ],
          //                           )
          //                         ],
          //                       ),
          //                     ),
          //                   );
          //                 }));
        });
  }
}
