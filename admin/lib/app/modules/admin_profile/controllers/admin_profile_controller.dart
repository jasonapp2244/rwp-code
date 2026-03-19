// ignore_for_file: invalid_return_type_for_catch_error, depend_on_referenced_packages

import 'dart:io';

import 'package:admin/app/components/custom_button.dart';
import 'package:admin/app/constant/constants.dart';
import 'package:admin/app/constant/show_toast.dart';
import 'package:admin/app/models/employee_model.dart';
import 'package:admin/app/utils/app_colors.dart';
import 'package:admin/app/utils/app_them_data.dart';
import 'package:admin/app/utils/dark_theme_provider.dart';
import 'package:admin/app/utils/fire_store_utils.dart';
import 'package:admin/widget/global_widgets.dart';
import 'package:admin/widget/text_widget.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:nb_utils/nb_utils.dart';
import 'package:provider/provider.dart';

class AdminProfileController extends GetxController {
  GlobalKey<ScaffoldState> scaffoldKeyDrawer = GlobalKey<ScaffoldState>();
  final GlobalKey<FormState> profileFromKey = GlobalKey<FormState>();
  final GlobalKey<FormState> changePasswordFromKey = GlobalKey<FormState>();

  Rx<String> countryCode = Constant.countryCode.obs;
  Rx<TextEditingController> firstNameController = TextEditingController().obs;
  Rx<TextEditingController> lastNameController = TextEditingController().obs;
  Rx<TextEditingController> phoneNumberController = TextEditingController().obs;
  Rx<TextEditingController> emailController = TextEditingController().obs;
  Rx<TextEditingController> imageController = TextEditingController().obs;
  Rx<TextEditingController> passwordResetController = TextEditingController().obs;
  Rx<TextEditingController> currentPasswordController = TextEditingController().obs;
  final isPasswordVisible = true.obs;

  RxInt selectedTabIndex = 0.obs;

  RxString selectedTab = "profile".tr.obs;

  Rx<File> imagePath = File('').obs;

  RxString mimeType = 'image/png'.obs;
  Rx<Uint8List> imagePickedFileBytes = Uint8List(0).obs;

  RxBool uploading = false.obs;
  RxString title = "Change Password".tr.obs;
  RxString profileTitle = "Profile".obs;

  @override
  void onInit() {
    super.onInit();
    getData();
  }

  void getData() {
    FireStoreUtils.getEmployeeProfile().then((value) async {
      if (value != null) {
        firstNameController.value.text = value.firstName ?? "";
        lastNameController.value.text = value.lastName ?? "";
        phoneNumberController.value.text = value.phoneNumber ?? "";
        countryCode.value = value.countryCode ?? Constant.countryCode;
        emailController.value.text = value.email ?? "";
        imageController.value.text = value.profilePic ?? "";
        if (value.profilePic != null && value.profilePic!.isNotEmpty) {
          try {
            final response = await http.get(Uri.parse(value.profilePic!));
            if (response.statusCode == 200) {
              imagePickedFileBytes.value = response.bodyBytes;
              imagePath.value = File('');
            }
          } catch (e) {
            ShowToastDialog.errorToast("Profile_Error".trParams({"profileError": e.toString()}));
          }
        }
      }
    }).catchError((e, stack) {
      log('Error fetching admin data: $e\n$stack');
    });
  }

  Future<void> pickPhoto() async {
    uploading.value = true;
    try {
      final picker = ImagePicker();
      final img = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
      if (img == null) {
        uploading.value = false;
        return;
      }
      final imageFile = File(img.path);
      imageController.value.text = img.name;
      imagePath.value = imageFile;
      imagePickedFileBytes.value = await img.readAsBytes();
      mimeType.value = img.mimeType ?? 'image/png';
    } catch (e, stack) {
      log('Error picking photo: $e\n$stack');
    } finally {
      uploading.value = false;
    }
  }

  bool isEmailChanged() {
    return emailController.value.text.trim().toLowerCase() != Constant.employeeModel!.email!.toLowerCase();
  }

  Future<void> setAdminPassword() async {
    String email = passwordResetController.value.text.trim();
    try {
      Constant.waitingLoader();
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      Get.back();
      ShowToastDialog.successToast("Password reset link has been sent to $email.");
    } on FirebaseAuthException catch (e) {
      ShowToastDialog.closeLoader();
      String errorMessage;
      switch (e.code) {
        case 'invalid-email':
          errorMessage = 'The email address is invalid.';
          break;
        case 'user-not-found':
          errorMessage = 'No user found with this email.';
          break;
        default:
          errorMessage = 'Failed to send password reset email.';
      }
      ShowToastDialog.errorToast(errorMessage);
    } catch (e) {
      ShowToastDialog.closeLoader();
      log("Error in setAdminPassword: $e");
      ShowToastDialog.errorToast("Failed to send password reset link".tr);
    }
  }

  Future<void> setAdminData(BuildContext context) async {
    try {
      User? currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) return;

      final String newEmail = emailController.value.text.trim();
      final String currentEmail = currentUser.email ?? "";

      if (newEmail != currentEmail) {
        if (currentPasswordController.value.text.isEmpty) {
          ShowToastDialog.errorToast("Please enter your current password to update email.".tr);
          return;
        }

        _showEmailInfoDialog(context: context, onConfirm: () => _executeProfileUpdate(currentUser, isEmailChanging: true));
      } else {
        _executeProfileUpdate(currentUser, isEmailChanging: false);
      }
    } catch (e) {
      log("Update Error: $e");
      ShowToastDialog.errorToast("An unexpected error occurred.".tr);
    }
  }

  Future<void> _executeProfileUpdate(User currentUser, {required bool isEmailChanging}) async {
    try {
      Constant.waitingLoader();

      // 1. Handle Email Verification (if requested)
      if (isEmailChanging) {
        AuthCredential credential = EmailAuthProvider.credential(
          email: currentUser.email!,
          password: currentPasswordController.value.text,
        );

        // Re-authenticate is mandatory for sensitive changes
        await currentUser.reauthenticateWithCredential(credential);

        // Sends link to NEW email. OLD email stays active until link is clicked.
        await currentUser.verifyBeforeUpdateEmail(emailController.value.text.trim());
      }

      // 2. Upload Profile Image (if changed)
      String? downloadUrl = Constant.employeeModel!.profilePic;
      if (imagePath.value.path.isNotEmpty) {
        downloadUrl = await FireStoreUtils.uploadPic(
          PickedFile(imagePath.value.path),
          "employee_profile_image/${Constant.employeeModel!.id}",
          Constant.employeeModel!.id.toString(),
          mimeType.value,
        );
      }

      // 3. Update Firestore Model
      EmployeeModel updatedUser = Constant.employeeModel!;
      updatedUser.firstName = firstNameController.value.text.trim();
      updatedUser.lastName = lastNameController.value.text.trim();
      updatedUser.email = emailController.value.text.trim();
      updatedUser.phoneNumber = phoneNumberController.value.text.trim();
      updatedUser.countryCode = countryCode.value;
      updatedUser.profilePic = downloadUrl;
      updatedUser.slug = updatedUser.fullNameString().toSlug(delimiter: '-');
      updatedUser.searchNameKeywords = Constant.generateKeywords(updatedUser.fullNameString());
      updatedUser.searchEmailKeywords = Constant.generateKeywords(emailController.value.text.trim());

      // Update Firestore
      bool isSuccess = await FireStoreUtils.updateEmployee(updatedUser);

      ShowToastDialog.closeLoader();

      if (isSuccess) {
        Constant.employeeModel = updatedUser;
        currentPasswordController.value.clear();

        if (isEmailChanging) {
          ShowToastDialog.successToast("Email_Sent".trParams({"emailSent": emailController.value.text}));
        } else {
          ShowToastDialog.successToast("Profile updated successfully.".tr);
        }
        Get.back(); // Return to previous screen
      }
    } on FirebaseAuthException catch (e) {
      ShowToastDialog.closeLoader();
      _handleAuthError(e);
    } catch (e) {
      ShowToastDialog.closeLoader();
      ShowToastDialog.errorToast("Update failed. Please try again.".tr);
    }
  }

  void _handleAuthError(FirebaseAuthException e) {
    log("++++++++++> ${e.code}");
    if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
      ShowToastDialog.closeLoader();
      ShowToastDialog.errorToast("Current password is incorrect.".tr);
    } else if (e.code == 'user-mismatch') {
      ShowToastDialog.closeLoader();
      ShowToastDialog.errorToast("User mismatch during reauthentication.".tr);
    } else if (e.code == 'user-not-found') {
      ShowToastDialog.closeLoader();
      ShowToastDialog.errorToast("User not found.".tr);
    } else if (e.code == 'requires-recent-login') {
      ShowToastDialog.closeLoader();
      ShowToastDialog.errorToast("Please login again to update your email.".tr);
    } else {
      ShowToastDialog.closeLoader();
      ShowToastDialog.errorToast("Reauthentication failed: ${e.message}".tr);
    }
  }

  void _showEmailInfoDialog({required BuildContext context, required VoidCallback onConfirm}) {
    final themeChange = Provider.of<DarkThemeProvider>(context, listen: false);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          backgroundColor: themeChange.isDarkTheme() ? AppThemData.greyShade950 : AppThemData.greyShade50,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          child: SizedBox(
            width: 600,
            child: Padding(
              padding: paddingEdgeInsets(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextCustom(
                    title: "Email Change Information",
                    fontSize: 16,
                    fontFamily: AppThemeData.bold,
                  ),
                  const SizedBox(height: 20),
                  Icon(Icons.mark_email_read_outlined, size: 50, color: AppThemData.primary500),
                  const SizedBox(height: 15),
                  TextCustom(
                    title: "To update your email address, a verification link will be sent to the new email you enter.".tr,
                    maxLine: 3,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  TextCustom(
                    title: "Your current email will remain active until you open the verification link and confirm the new email.".tr,
                    maxLine: 3,
                    fontSize: 14,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  TextCustom(
                    title: "Important: After completing the email verification, you will be required to log in again using your new email address.".tr,
                    maxLine: 3,
                    fontSize: 14,
                    textAlign: TextAlign.center,
                  ),
                  spaceH(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      CustomButtonWidget(
                        buttonTitle: "Close".tr,
                        buttonColor: AppThemData.greyShade500,
                        onPress: () {
                          Navigator.pop(context);
                        },
                      ),
                      spaceW(),
                      CustomButtonWidget(
                        buttonTitle: "Continue",
                        onPress: () {
                          Get.back();
                          onConfirm();
                        },
                      )
                    ],
                  )
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
