// ignore_for_file: must_be_immutable, prefer_typing_uninitialized_variables, depend_on_referenced_packages, strict_top_level_inference

import 'package:admin/app/utils/app_colors.dart';
import 'package:admin/app/utils/app_them_data.dart';
import 'package:admin/app/utils/dark_theme_provider.dart';
import 'package:admin/app/utils/validate_mobile.dart';
import 'package:admin/widget/global_widgets.dart';
import 'package:admin/widget/text_widget.dart';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

class CustomTextFormField extends StatelessWidget {
  final String? title;
  final String hintText;
  final String? tooltipsText;
  final TextEditingController? controller;
  final Function()? onPress;
  final dynamic onChanged;
  final dynamic onSubmit;
  final Widget? prefix;
  final Widget? suffix;
  final bool? enable;
  final bool? obscureText;
  final int? maxLine;
  final TextInputType? textInputType;
  final bool tooltipsShow;
  final bool isReadOnly;
  final validator;
  final Color? color;
  final List<TextInputFormatter>? inputFormatters;

  const CustomTextFormField(
      {super.key,
      this.textInputType,
      this.enable,
      this.prefix,
      this.suffix,
      this.title,
      this.tooltipsText,
      required this.hintText,
      required this.controller,
      this.onPress,
      this.maxLine,
      this.isReadOnly = false,
      this.inputFormatters,
      this.obscureText,
      this.tooltipsShow = false,
      this.onChanged,
      this.onSubmit,
      this.validator,
      this.color});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (title != null) ...{
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              tooltipsShow == true
                  ? Row(
                      // crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: TextCustom(
                            title: title ?? '',
                            maxLine: 1,
                            fontSize: 14,
                          ),
                        ),
                        Tooltip(
                          message: tooltipsText,
                          child: const Icon(
                            Icons.info_outline_rounded,
                            size: 20,
                            color: AppThemData.greyShade400,
                          ),
                        )
                      ],
                    )
                  : TextCustom(
                      title: title ?? '',
                      fontSize: 14,
                    ),
              const SizedBox(
                height: 10,
              ),
            ],
          ),
        },
        TextFormField(
          onTap: onPress,
          readOnly: isReadOnly,
          validator: validator ?? (value) => value != null && value.isNotEmpty ? null : 'required',
          cursorColor: themeChange.isDarkTheme() ? AppThemData.greyShade50 : AppThemData.greyShade950,
          keyboardType: textInputType ?? TextInputType.text,
          textCapitalization: TextCapitalization.sentences,
          controller: controller,
          textAlign: TextAlign.start,
          maxLines: maxLine ?? 1,
          textInputAction: TextInputAction.done,
          inputFormatters: inputFormatters,
          obscureText: obscureText ?? false,
          onChanged: onChanged,
          onFieldSubmitted: onSubmit,
          style: TextStyle(fontSize: 14, color: themeChange.isDarkTheme() ? AppThemData.greyShade50 : AppThemData.greyShade950, fontFamily: AppThemeData.medium),
          decoration: InputDecoration(
              errorStyle: const TextStyle(fontFamily: AppThemeData.medium, fontSize: 14, color: Colors.red),
              isDense: true,
              filled: true,
              enabled: enable ?? true,
              fillColor: themeChange.isDarkTheme() ? AppThemData.primaryBlack : AppThemData.greyShade100,
              contentPadding: EdgeInsets.symmetric(vertical: 16, horizontal: prefix != null ? 0 : 10),
              prefixIcon: prefix,
              prefixIconColor: themeChange.isDarkTheme() ? AppThemData.greyShade50 : AppThemData.greyShade950,
              suffixIcon: suffix,
              suffixIconColor: themeChange.isDarkTheme() ? AppThemData.greyShade50 : AppThemData.greyShade950,
              disabledBorder: OutlineInputBorder(
                borderRadius: const BorderRadius.all(Radius.circular(8)),
                borderSide: BorderSide(
                  color: themeChange.isDarkTheme() ? AppThemData.greyShade950 : AppThemData.greyShade100,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: const BorderRadius.all(Radius.circular(8)),
                borderSide: BorderSide(
                  color: themeChange.isDarkTheme() ? AppThemData.greyShade950 : AppThemData.greyShade100,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: const BorderRadius.all(Radius.circular(8)),
                borderSide: BorderSide(
                  color: themeChange.isDarkTheme() ? AppThemData.greyShade950 : AppThemData.greyShade100,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: const BorderRadius.all(Radius.circular(8)),
                borderSide: BorderSide(
                  color: AppThemData.red500,
                ),
              ),
              border: OutlineInputBorder(
                borderRadius: const BorderRadius.all(Radius.circular(8)),
                borderSide: BorderSide(
                  color: themeChange.isDarkTheme() ? AppThemData.greyShade950 : AppThemData.greyShade100,
                ),
              ),
              hintText: hintText,
              hintStyle: TextStyle(
                  fontSize: 14,
                  color: themeChange.isDarkTheme() ? AppThemData.greyShade400 : AppThemData.greyShade950,
                  fontWeight: FontWeight.w500,
                  fontFamily: AppThemeData.medium)),
        ),
      ],
    );
  }
}

class MobileNumberTextField extends StatelessWidget {
  final String title;
  String countryCode = "";
  final TextEditingController controller;
  final ValueChanged<String> onCountryCodeChanged;
  final Function() onPress;
  final bool? enabled;
  final bool? countyPickerEnabled;
  final bool? readOnly;

  MobileNumberTextField(
      {super.key,
      required this.controller,
      required this.countryCode,
      required this.onPress,
      required this.title,
      required this.onCountryCodeChanged,
      this.enabled,
      this.countyPickerEnabled,
      this.readOnly});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextCustom(
          title: title,
          fontSize: 14,
        ),
        spaceH(height: 10),
        TextFormField(
          validator: (value) => validateMobile(value, countryCode),
          keyboardType: TextInputType.number,
          controller: controller,
          textAlign: TextAlign.start,
          readOnly: readOnly ?? false,
          cursorColor: AppThemData.primary500,
          style: TextStyle(fontSize: 14, color: themeChange.isDarkTheme() ? AppThemData.greyShade50 : AppThemData.greyShade950, fontFamily: AppThemeData.medium),
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.allow(RegExp("[0-9]")),
            PhoneNumberInputFormatter(
              mask: phoneMaskForCountryCode(countryCode),
              maxLength: phoneMaxLengthForCountryCode(countryCode),
            ),
          ],
          decoration: InputDecoration(
              errorStyle: const TextStyle(color: Colors.red),
              isDense: true,
              filled: true,
              enabled: enabled ?? true,
              fillColor: themeChange.isDarkTheme() ? AppThemData.primaryBlack : AppThemData.greyShade100,
              contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
              prefixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CountryCodePicker(
                    searchStyle: TextStyle(color: themeChange.isDarkTheme() ? AppThemData.greyShade100 : AppThemData.greyShade900, fontFamily: AppThemeData.regular),
                    showFlag: true,
                    enabled: countyPickerEnabled ?? true,
                    onChanged: (value) {
                      countryCode = value.dialCode.toString();
                      onCountryCodeChanged(value.dialCode.toString());
                    },
                    dialogTextStyle: TextStyle(fontFamily: AppThemeData.regular, color: themeChange.isDarkTheme() ? AppThemData.greyShade100 : AppThemData.greyShade900),
                    dialogBackgroundColor: themeChange.isDarkTheme() ? AppThemData.greyShade900 : AppThemData.greyShade100,
                    initialSelection: countryCode,
                    comparator: (a, b) => b.name!.compareTo(a.name.toString()),
                    dialogSize: Size(200.w, 600.h),
                    backgroundColor: themeChange.isDarkTheme() ? AppThemData.greyShade900 : AppThemData.greyShade100,
                    flagDecoration: const BoxDecoration(
                      borderRadius: BorderRadius.all(Radius.circular(2)),
                    ),
                    textStyle: TextStyle(fontSize: 15, color: themeChange.isDarkTheme() ? AppThemData.greyShade300 : AppThemData.greyShade700, fontFamily: AppThemeData.regular),
                  ),
                  Text(
                    "|",
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: AppThemeData.regular,
                      color: themeChange.isDarkTheme() ? AppThemData.greyShade600 : AppThemData.greyShade400,
                    ),
                  ),
                  spaceW(width: 16),
                ],
              ),
              disabledBorder: OutlineInputBorder(
                borderRadius: const BorderRadius.all(Radius.circular(8)),
                borderSide: BorderSide(
                  color: themeChange.isDarkTheme() ? AppThemData.greyShade950 : AppThemData.greyShade100,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: const BorderRadius.all(Radius.circular(8)),
                borderSide: BorderSide(
                  color: themeChange.isDarkTheme() ? AppThemData.greyShade950 : AppThemData.greyShade100,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: const BorderRadius.all(Radius.circular(8)),
                borderSide: BorderSide(
                  color: themeChange.isDarkTheme() ? AppThemData.greyShade950 : AppThemData.greyShade100,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: const BorderRadius.all(Radius.circular(8)),
                borderSide: BorderSide(
                  color: AppThemData.red500,
                ),
              ),
              border: OutlineInputBorder(
                borderRadius: const BorderRadius.all(Radius.circular(8)),
                borderSide: BorderSide(
                  color: themeChange.isDarkTheme() ? AppThemData.greyShade950 : AppThemData.greyShade100,
                ),
              ),
              hintText: "Enter Phone number".tr,
              hintStyle: TextStyle(fontSize: 15, color: themeChange.isDarkTheme() ? AppThemData.greyShade300 : AppThemData.greyShade400, fontFamily: AppThemeData.regular)),
        ),
      ],
    );
  }
}
