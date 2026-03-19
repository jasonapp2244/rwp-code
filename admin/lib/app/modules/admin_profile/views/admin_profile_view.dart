// ignore_for_file: must_be_immutable

import 'package:admin/app/components/menu_widget.dart';
import 'package:admin/app/modules/admin_profile/widget/change_password_widget.dart';
import 'package:admin/app/modules/admin_profile/widget/profile_widget.dart';
import 'package:admin/app/utils/app_colors.dart';
import 'package:admin/app/utils/dark_theme_provider.dart';
import 'package:admin/app/utils/responsive.dart';
import 'package:admin/widget/common_ui.dart';
import 'package:admin/widget/global_widgets.dart';
import 'package:admin/widget/text_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../controllers/admin_profile_controller.dart';

class AdminProfileView extends GetView<AdminProfileController> {
  const AdminProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetBuilder(
      init: AdminProfileController(),
      builder: (controller) {
        return Scaffold(
            backgroundColor: themeChange.isDarkTheme() ? AppThemData.greyShade950 : AppThemData.greyShade50,
            appBar: CommonUI.appBarCustom(themeChange: themeChange, scaffoldKey: controller.scaffoldKeyDrawer, context: context),
            drawer: Drawer(
              width: 270,
              backgroundColor: themeChange.isDarkTheme() ? AppThemData.primaryBlack : AppThemData.primaryWhite,
              child: const MenuWidget(),
            ),
            body: SingleChildScrollView(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (ResponsiveWidget.isDesktop(context)) ...{const MenuWidget()},
                  Expanded(
                    child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: !ResponsiveWidget.isMobile(context)
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(color: themeChange.isDarkTheme() ? AppThemData.red950 : AppThemData.red100, borderRadius: BorderRadius.circular(12)),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        TextCustom(
                                          title: "Notes: ",
                                          fontSize: 16,
                                        ),
                                        spaceH(height: 12),
                                        TextCustom(
                                          title:
                                              "1. If you want to Update email, we’ll send a verification link to your new email address. Your email will only be updated after you verify through that link.",
                                          fontSize: 14,
                                          color: AppThemData.red500,
                                        ),
                                        spaceH(height: 6),
                                        const TextCustom(
                                          title:
                                              "2. If you want to Update password, We'll send a password reset link to your email address. Click the link to securely set a new password.",
                                          fontSize: 14,
                                          color: AppThemData.red500,
                                        ),
                                      ],
                                    ),
                                  ),
                                  spaceH(height: 24),
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                          child: ProfileWidget(
                                        adminProfileController: controller,
                                      )),
                                      spaceW(width: 24),
                                      Expanded(
                                          child: ChangePasswordWidget(
                                        adminProfileController: controller,
                                      )),
                                    ],
                                  ),
                                ],
                              )
                            : SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ProfileWidget(
                                      adminProfileController: controller,
                                    ),
                                    spaceH(height: 24),
                                    ChangePasswordWidget(
                                      adminProfileController: controller,
                                    ),
                                  ],
                                ),
                              )),
                  ),
                ],
              ),
            ));
      },
    );
  }
}
