import 'package:admin/app/constant/constants.dart';
import 'package:admin/app/models/driver_user_model.dart';
import 'package:admin/app/models/help_support_model.dart';
import 'package:admin/app/models/notification_model.dart';
import 'package:admin/app/models/payout_request_model.dart';
import 'package:admin/app/models/sos_alerts_model.dart';
import 'package:admin/app/modules/payout_request/views/payout_request_view.dart';
import 'package:admin/app/modules/sos_alerts/controllers/sos_alerts_controller.dart';
import 'package:admin/app/modules/sos_alerts/views/sos_alerts_view.dart';
import 'package:admin/app/modules/support_ticket_screen/controllers/support_ticket_screen_controller.dart';
import 'package:admin/app/modules/verify_driver_screen/controllers/verify_driver_screen_controller.dart';
import 'package:admin/app/modules/verify_driver_screen/views/verify_driver_screen_view.dart';
import 'package:admin/app/utils/app_colors.dart';
import 'package:admin/app/utils/app_them_data.dart';
import 'package:admin/app/utils/dark_theme_provider.dart';
import 'package:admin/app/utils/fire_store_utils.dart';
import 'package:admin/widget/global_widgets.dart';
import 'package:admin/widget/text_widget.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:provider/provider.dart';

import '../../../routes/app_pages.dart';
import '../../support_ticket_screen/views/support_ticket_screen_view.dart';
import '../controllers/notifications_controller.dart';

class NotificationsView extends GetView<NotificationsController> {
  const NotificationsView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX(
      init: NotificationsController(),
      builder: (controller) {
        return Dialog(
          backgroundColor: themeChange.isDarkTheme() ? AppThemData.greyShade950 : AppThemData.greyShade50,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8.0))),
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: 700,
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
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            TextCustom(title: controller.title.value, fontSize: 18),
                            InkWell(
                              onTap: () {
                                Navigator.pop(context);
                              },
                              child: Icon(
                                Icons.close,
                                color: themeChange.isDarkTheme() ? AppThemData.primaryWhite : AppThemData.primaryBlack,
                                size: 25,
                              ),
                            )
                          ],
                        )).expand(),
                  ],
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 4),
                      child: controller.isLoading.value
                          ? Constant.loader()
                          : controller.notificationList.isEmpty
                              ? Center(
                                  child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 100),
                                  child: TextCustom(title: "No Notification Available"),
                                ))
                              : Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    controller.notificationList.any((notification) => notification.isRead == false)
                                        ? Align(
                                            alignment: AlignmentGeometry.centerRight,
                                            child: InkWell(
                                                onTap: () {
                                                  controller.markAsaRead();
                                                },
                                                child: TextCustom(
                                                  title: "Mark As All Read",
                                                  isUnderLine: true,
                                                  color: Colors.indigoAccent,
                                                  textAlign: TextAlign.right,
                                                )),
                                          )
                                        : SizedBox(),
                                    ListView.builder(
                                      physics: const NeverScrollableScrollPhysics(),
                                      shrinkWrap: true,
                                      itemCount: controller.groupedNotifications.length,
                                      itemBuilder: (context, index) {
                                        String date = controller.groupedNotifications.keys.elementAt(index);
                                        List<NotificationModel> notifications = controller.groupedNotifications[date]!;

                                        return Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Padding(
                                                padding: const EdgeInsets.all(8.0),
                                                child: TextCustom(
                                                  title: date,
                                                  fontSize: 16,
                                                  fontFamily: AppThemeData.medium,
                                                )),
                                            ListView.builder(
                                              shrinkWrap: true,
                                              physics: const NeverScrollableScrollPhysics(),
                                              itemCount: notifications.length,
                                              itemBuilder: (context, subIndex) {
                                                NotificationModel notification = notifications[subIndex];
                                                return InkWell(
                                                  onTap: () async {
                                                    if (notification.type == "support") {
                                                      HelpSupportModel? ticket = await FireStoreUtils.getHelpSupportById(notification.bookingId.toString());
                                                      if (ticket != null) {
                                                        final supportController = Get.put(SupportTicketScreenController());
                                                        Get.toNamed(Routes.SUPPORT_TICKET_SCREEN);
                                                        showDialog(
                                                          context: context,
                                                          builder: (context) => ticketDetailsDialog(context, ticket, supportController),
                                                        );
                                                      }
                                                    } else if (notification.type == "document") {
                                                      DriverUserModel? driver = await FireStoreUtils.getDriverByDriverID(notification.driverId.toString());
                                                      if (driver != null) {
                                                        final verifyDriverController = Get.put(VerifyDriverScreenController());
                                                        verifyDriverController.driverUserModel.value = driver;
                                                        verifyDriverController.verifyDocumentList.value = driver.verifyDocument ?? [];
                                                        Get.toNamed(Routes.VERIFY_DRIVER_SCREEN);
                                                        showDialog(
                                                          context: context,
                                                          barrierDismissible: false,
                                                          builder: (context) => const VerifyDriverDialog(),
                                                        );
                                                      }
                                                    } else if (notification.type == "withdraw") {
                                                      WithdrawModel? withdraw = await FireStoreUtils.getWithdrawRequestById(notification.bookingId.toString());

                                                      if (withdraw != null) {
                                                        Get.toNamed(Routes.PAYOUT_REQUEST);
                                                        showDialog(
                                                          context: context,
                                                          barrierDismissible: false,
                                                          builder: (context) => PayoutRequestDialog(payoutRequest: withdraw),
                                                        );
                                                      }
                                                    } else if (notification.type == "sos-alert") {
                                                      SOSAlertsModel? sosAlert = await FireStoreUtils.getSosAlertById(notification.bookingId.toString());
                                                      final controller = Get.put(SosAlertsController());
                                                      if (sosAlert != null) {
                                                        Get.toNamed(Routes.SOS_ALERTS);
                                                        showDialog(
                                                          context: context,
                                                          barrierDismissible: false,
                                                          builder: (context) => openSOSDetailDialog(context, sosAlert, controller),
                                                        );
                                                      }
                                                    } else {
                                                      log("No Redirection Available for this type");
                                                    }

                                                    notification.isRead = true;
                                                    await FireStoreUtils.setNotification(notification);
                                                  },
                                                  child: Container(
                                                      padding: EdgeInsets.all(16),
                                                      margin: EdgeInsets.only(bottom: 12),
                                                      decoration: BoxDecoration(
                                                          borderRadius: BorderRadius.circular(8),
                                                          color: themeChange.isDarkTheme() ? AppThemData.primaryBlack : AppThemData.primaryWhite,
                                                          border: Border.all(color: themeChange.isDarkTheme() ? AppThemData.greyShade900 : AppThemData.greyShade100)),
                                                      child: Row(
                                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                        children: [
                                                          Expanded(
                                                            child: Column(
                                                              crossAxisAlignment: CrossAxisAlignment.start,
                                                              children: [
                                                                TextCustom(
                                                                  title: notification.title!,
                                                                  fontFamily: AppThemeData.medium,
                                                                  fontSize: 16,
                                                                  maxLine: 2,
                                                                ),
                                                                spaceH(height: 2),
                                                                TextCustom(
                                                                  title: notification.description!,
                                                                  fontFamily: AppThemeData.medium,
                                                                  fontSize: 14,
                                                                  textAlign: TextAlign.start,
                                                                  maxLine: 2,
                                                                  color: AppThemData.greyShade600,
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                          spaceW(width: 8),
                                                          Row(
                                                            children: [
                                                              TextCustom(
                                                                title: Constant.timestampToTime12Hour(notification.createdAt!),
                                                                color: AppThemData.greyShade500,
                                                              ),
                                                              if (notification.isRead == false)
                                                                Padding(
                                                                  padding: const EdgeInsets.only(left: 8),
                                                                  child: Container(
                                                                    width: 10,
                                                                    height: 10,
                                                                    decoration: BoxDecoration(
                                                                      shape: BoxShape.circle,
                                                                      color: AppThemData.red500,
                                                                    ),
                                                                  ),
                                                                ),
                                                            ],
                                                          )
                                                        ],
                                                      )),
                                                );
                                              },
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                  ],
                                ),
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
}
