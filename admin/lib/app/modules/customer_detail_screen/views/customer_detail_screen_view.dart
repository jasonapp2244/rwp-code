import 'package:admin/app/components/menu_widget.dart';
import 'package:admin/app/modules/customer_detail_screen/views/other_screen/customer_booking_widget.dart';
import 'package:admin/app/modules/customer_detail_screen/views/other_screen/customer_details_widget.dart';
import 'package:admin/app/utils/app_colors.dart';
import 'package:admin/app/utils/app_them_data.dart';
import 'package:admin/app/utils/dark_theme_provider.dart';
import 'package:admin/app/utils/responsive.dart';
import 'package:admin/widget/common_ui.dart';
import 'package:admin/widget/global_widgets.dart';
import 'package:admin/widget/text_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:provider/provider.dart';
import '../../../routes/app_pages.dart';
import '../controllers/customer_detail_screen_controller.dart';

class CustomerDetailScreenView extends GetView<CustomerDetailScreenController> {
  const CustomerDetailScreenView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<CustomerDetailScreenController>(
      init: CustomerDetailScreenController(),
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
                    child: DefaultTabController(
                        length: 2,
                        child: Column(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.start, crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Container(
                            padding: const EdgeInsets.fromLTRB(18, 16, 16, 0),
                            decoration: BoxDecoration(
                                color: themeChange.isDarkTheme() ? AppThemData.primaryBlack : AppThemData.primaryWhite,
                                borderRadius: const BorderRadius.only(topLeft: Radius.circular(10))),
                            child: Column(
                              children: [
                                ResponsiveWidget.isDesktop(context)
                                    ? Row(
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          InkWell(
                                            onTap: () => Get.back(),
                                            child: SvgPicture.asset(
                                              "assets/icons/ic_arrow_back.svg",
                                              height: 20,
                                              width: 20,
                                              colorFilter: ColorFilter.mode(
                                                themeChange.isDarkTheme() ? AppThemData.primaryWhite : AppThemData.primaryBlack,
                                                BlendMode.srcIn,
                                              ),
                                            ),
                                          ),
                                          10.width,
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              TextCustom(title: controller.title.value, fontSize: 20, fontFamily: AppThemeData.bold),
                                              spaceH(height: 4),
                                              Row(
                                                children: [
                                                  InkWell(
                                                    onTap: () => Get.offAllNamed(Routes.DASHBOARD_SCREEN),
                                                    child: TextCustom(title: "Dashboard".tr, fontSize: 14, fontFamily: AppThemeData.medium, color: AppThemData.greyShade500),
                                                  ),
                                                  TextCustom(title: ' / ', fontSize: 14, fontFamily: AppThemeData.medium, color: AppThemData.greyShade500),
                                                  InkWell(
                                                    onTap: () => Get.offAllNamed(Routes.CUSTOMERS_SCREEN),
                                                    child: TextCustom(title: "Customers".tr, fontSize: 14, fontFamily: AppThemeData.medium, color: AppThemData.greyShade500),
                                                  ),
                                                  TextCustom(title: ' / ', fontSize: 14, fontFamily: AppThemeData.medium, color: AppThemData.greyShade500),
                                                  TextCustom(title: controller.title.value, fontSize: 14, fontFamily: AppThemeData.medium, color: AppThemData.primary500),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ],
                                      )
                                    : Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Row(
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            children: [
                                              InkWell(
                                                onTap: () => Get.back(),
                                                child: SvgPicture.asset(
                                                  "assets/icons/ic_arrow_back.svg",
                                                  height: 20,
                                                  width: 20,
                                                  colorFilter: ColorFilter.mode(
                                                    themeChange.isDarkTheme() ? AppThemData.primaryWhite : AppThemData.primaryBlack,
                                                    BlendMode.srcIn,
                                                  ),
                                                ),
                                              ),
                                              10.width,
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    TextCustom(
                                                      title: controller.title.value,
                                                      fontSize: 20,
                                                      fontFamily: AppThemeData.bold,
                                                    ),
                                                    spaceH(height: 2),
                                                    Row(
                                                      children: [
                                                        InkWell(
                                                          onTap: () => Get.offAllNamed(Routes.DASHBOARD_SCREEN),
                                                          child: TextCustom(
                                                            title: "Dashboard".tr,
                                                            fontSize: 14,
                                                            fontFamily: AppThemeData.medium,
                                                            color: AppThemData.greyShade500,
                                                          ),
                                                        ),
                                                        TextCustom(
                                                          title: ' / ',
                                                          fontSize: 14,
                                                          fontFamily: AppThemeData.medium,
                                                          color: AppThemData.greyShade500,
                                                        ),
                                                        InkWell(
                                                          onTap: () => Get.offAllNamed(Routes.CUSTOMER_DETAIL_SCREEN),
                                                          child: TextCustom(
                                                            title: "Customers".tr,
                                                            fontSize: 14,
                                                            fontFamily: AppThemeData.medium,
                                                            color: AppThemData.greyShade500,
                                                          ),
                                                        ),
                                                        TextCustom(
                                                          title: ' / ',
                                                          fontSize: 14,
                                                          fontFamily: AppThemeData.medium,
                                                          color: AppThemData.greyShade500,
                                                        ),
                                                        Flexible(
                                                          child: TextCustom(
                                                            title: controller.title.value,
                                                            fontSize: 14,
                                                            fontFamily: AppThemeData.medium,
                                                            color: AppThemData.primary500,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                spaceH(height: 20),
                                TabBar(
                                  indicatorColor: AppThemData.primary500,
                                  unselectedLabelColor: themeChange.isDarkTheme() ? AppThemData.greyShade400 : AppThemData.greyShade500,
                                  labelColor: AppThemData.primary500,
                                  tabs: [
                                    Tab(text: "User Details".tr),
                                    Tab(text: "Booking Details".tr),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          spaceH(height: 24),
                          const Expanded(
                            child: TabBarView(
                              physics: NeverScrollableScrollPhysics(),
                              children: [
                                CustomerDetailsWidget(),
                                CustomerBookingWidget(),
                              ],
                            ),
                          ),
                        ]))),
              ),
            ],
          ),
        );
      },
    );
  }
}
