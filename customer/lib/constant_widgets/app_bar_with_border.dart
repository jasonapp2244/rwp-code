import 'package:flutter/material.dart';
import 'package:customer/theme/app_them_data.dart';
import 'package:customer/utils/dark_theme_provider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class AppBarWithBorder extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final Color bgColor;
  final bool? isUnderlineShow;
  final List<Widget>? actions;

  const AppBarWithBorder({
    super.key,
    required this.title,
    required this.bgColor,
    this.isUnderlineShow,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return AppBar(
      backgroundColor: bgColor,
      automaticallyImplyLeading: false,
      shape: (isUnderlineShow ?? true) ? Border(bottom: BorderSide(color: themeChange.isDarkTheme() ? AppThemData.grey800 : AppThemData.grey100, width: 1)) : null,
      title: Text(
        title,
        style: GoogleFonts.inter(
          color: themeChange.isDarkTheme() ? AppThemData.white : AppThemData.black,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      leading: GestureDetector(
        onTap: () {
          Get.back();
        },
        child: SvgPicture.asset(
          "assets/icon/ic_arrow_back.svg",
          colorFilter: ColorFilter.mode(themeChange.isDarkTheme() ? AppThemData.white : AppThemData.black, BlendMode.srcIn),
        ).paddingOnly(left: 16, right: 0),
      ),
      leadingWidth: 40,
      actions: actions,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
