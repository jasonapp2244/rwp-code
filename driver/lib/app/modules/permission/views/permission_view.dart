import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:driver/constant_widgets/round_shape_button.dart';
import 'package:driver/theme/app_them_data.dart';
import 'package:driver/utils/dark_theme_provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../controllers/permission_controller.dart';

class PermissionView extends StatelessWidget {
  const PermissionView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetBuilder(
        init: PermissionController(),
        builder: (controller) {
          return Scaffold(
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                Center(
                  child: Image.asset(
                    "assets/icon/gif_location.gif",
                    height: 120.0,
                    width: 120.0,
                  ),
                ),
                Text(
                  "Location Access for Drivers",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    color: themeChange.isDarkTheme()
                        ? AppThemData.grey25
                        : AppThemData.grey950,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(40, 8, 40, 24),
                  child: Text(
                    "How we use your location data:\n\n"
                    "This app collects and uses your location to:\n\n"
                    "• Show your position to riders and the platform so you receive nearby ride requests and customers can track trips in real time.\n"
                    "• Provide navigation and accurate pickup and drop-off locations for rides.\n"
                    "• Indicate when you are on duty and available for rides.",
                    textAlign: TextAlign.left,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      height: 1.5,
                      color: themeChange.isDarkTheme()
                          ? AppThemData.grey25
                          : AppThemData.grey950,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(40, 0, 40, 16),
                  child: Text(
                    "Background location",
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: themeChange.isDarkTheme()
                          ? AppThemData.grey25
                          : AppThemData.grey950,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(40, 0, 40, 40),
                  child: Text(
                    "Location may be collected when the app is in the background or not in use to support live ride tracking and service availability. You can go offline at any time to stop location sharing.",
                    textAlign: TextAlign.left,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      height: 1.5,
                      color: themeChange.isDarkTheme()
                          ? AppThemData.grey25
                          : AppThemData.grey950,
                    ),
                  ),
                ),
                RoundShapeButton(
                  size: const Size(208, 52),
                  title: "I Agree & Continue".tr,
                  buttonColor: AppThemData.primary500,
                  buttonTextColor: AppThemData.black,
                  onTap: () {
                    controller.forceRequestPermissions();
                  },
                ),
                  ],
                ),
              ),
            ),
          );
        });
  }
}
