// ignore_for_file: depend_on_referenced_packages
import 'dart:developer';

import 'package:admin/app/constant/collection_name.dart';
import 'package:admin/app/constant/constants.dart';
import 'package:admin/app/models/employee_model.dart';
import 'package:admin/app/models/role_permission_model.dart';
import 'package:admin/app/routes/app_pages.dart';
import 'package:admin/app/services/shared_preferences/app_preference.dart';
import 'package:admin/app/utils/fire_store_utils.dart';
import 'package:admin/app/utils/notification_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../constant/show_toast.dart' show ShowToastDialog;

class LoginPageController extends GetxController {
  var isPasswordVisible = true.obs;
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController passwordResetController = TextEditingController();

  final GlobalKey<FormState> loginFormKey = GlobalKey<FormState>();

  RxString email = "".obs;
  RxString password = "".obs;

  @override
  void onInit() {
    getData();
    super.onInit();
  }

  Future<void> checkAndLoginOrCreateAdmin() async {
    ShowToastDialog.showLoader("Please wait...".tr);

    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    try {
      String? fcmToken = await NotificationService.getToken();
      final adminRoleSnapshot = await FirebaseFirestore.instance.collection(CollectionName.admin).where('roleId', isEqualTo: Constant.adminRoleId).limit(1).get();

      if (adminRoleSnapshot.docs.isEmpty) {
        UserCredential credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );

        EmployeeModel adminUser = EmployeeModel(
          id: credential.user!.uid,
          email: email,
          firstName: "My",
          lastName: "Taxi",
          roleId: Constant.adminRoleId,
          loginType: "email",
          isActive: true,
          isOnline: true,
          fcmToken: fcmToken,
          searchEmailKeywords: Constant.generateKeywords(email),
          createdAt: Timestamp.now(),
        );

        await FirebaseFirestore.instance.collection(CollectionName.admin).doc(adminUser.id).set(adminUser.toJson());
        ShowToastDialog.closeLoader();
        ShowToastDialog.successToast("Admin Logged in successfully".tr);
        Get.offAllNamed(Routes.DASHBOARD_SCREEN);
        return;
      } else {
        UserCredential credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: password,
        );

        final userDoc = await FirebaseFirestore.instance.collection(CollectionName.admin).doc(credential.user!.uid).get();

        if (!userDoc.exists) {
          await FirebaseAuth.instance.signOut();
          ShowToastDialog.closeLoader();
          return ShowToastDialog.errorToast("Access denied. User record not found.".tr);
        }

        EmployeeModel employee = EmployeeModel.fromJson(userDoc.data()!);

        if (credential.user!.email != employee.email) {
          employee.email = credential.user!.email;
          employee.searchEmailKeywords = Constant.generateKeywords(credential.user!.email.toString());
        }

        employee.fcmToken = fcmToken;
        await FireStoreUtils.updateEmployee(employee);
        log("Firestore Email synced to: ${employee.email}");

        if (employee.isActive != true) {
          await FirebaseAuth.instance.signOut();
          ShowToastDialog.closeLoader();
          return ShowToastDialog.errorToast("Your account has been disabled by the administrator.".tr);
        }

        if (employee.roleId != null && employee.roleId!.isNotEmpty) {
          DocumentSnapshot roleDoc = await FirebaseFirestore.instance.collection(CollectionName.rolePermissions).doc(employee.roleId).get();

          if (roleDoc.exists) {
            Constant.currentUserRole = RolePermissionModel.fromJson(roleDoc.data() as Map<String, dynamic>);
            AppSharedPreference.setString(AppSharedPreference.storedRoleId, employee.roleId!);
          }
        } else {
          await FirebaseAuth.instance.signOut();
          ShowToastDialog.closeLoader();
          return ShowToastDialog.errorToast("Your role is not assigned. Contact administrator.".tr);
        }

        ShowToastDialog.closeLoader();
        ShowToastDialog.successToast("Logged in successfully".tr);
        if (employee.roleId == Constant.supportRoleId) {
          Get.offAllNamed(Routes.SUPPORT_DASHBOARD);
        } else {
          Get.offAllNamed(Routes.DASHBOARD_SCREEN);
        }
      }
    } on FirebaseAuthException catch (e) {
      ShowToastDialog.closeLoader();
      if (e.code == 'invalid-credential' || e.code == 'wrong-password') {
        ShowToastDialog.errorToast("Invalid email or password. Please try again.".tr);
      } else if (e.code == 'user-not-found') {
        ShowToastDialog.errorToast("No user found with this email.".tr);
      } else if (e.code == 'user-disabled') {
        ShowToastDialog.errorToast("This account has been disabled.".tr);
      } else if (e.code == 'too-many-requests') {
        ShowToastDialog.errorToast("Too many attempts. Please try again later.".tr);
      } else {
        ShowToastDialog.errorToast(e.message ?? "Authentication failed".tr);
      }
    } catch (e) {
      ShowToastDialog.closeLoader();
      ShowToastDialog.errorToast("Login failed. Try again.".tr);
    }
  }

  Future<void> setAdminPassword() async {
    String email = passwordResetController.text.trim();

    try {
      Constant.waitingLoader();
      var snapshot = await FirebaseFirestore.instance.collection(CollectionName.admin).where("email", isEqualTo: email).limit(1).get();

      if (snapshot.docs.isEmpty) {
        Get.back();
        ShowToastDialog.errorToast("No user found with this email.");
        return;
      }
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);

      Get.back(); // for loader
      Get.back(); // for dialog

      ShowToastDialog.successToast("Password reset link has been sent to $email.");
    } on FirebaseAuthException catch (e) {
      Get.back();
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
      ShowToastDialog.errorToast("Failed to send password reset link.");
    }
  }

  // Future<void> checkAndLoginOrCreateAdmin() async {
  //   ShowToastDialog.showLoader("Please wait..".tr);
  //
  //   final String email = emailController.text.trim();
  //   final String password = passwordController.text.trim();
  //
  //   try {
  //     // 1️⃣ Try normal login first (fast path)
  //     await FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: password).then(
  //       (value) async {
  //         AdminModel? adminModel = await FireStoreUtils.getAdminProfile(value.user!.uid);
  //         if (adminModel != null) {
  //           ShowToastDialog.successToast("Logged in successfully!".tr);
  //           Constant.isLogin = await FireStoreUtils.isLogin();
  //           ShowToastDialog.closeLoader();
  //           Constant.isDemoSet(adminModel);
  //           Get.offAllNamed(Routes.DASHBOARD_SCREEN);
  //         } else {
  //           ShowToastDialog.closeLoader();
  //           await FirebaseAuth.instance.signOut();
  //           ShowToastDialog.errorToast("Admin not active or unauthorized.".tr);
  //         }
  //       },
  //     );
  //   } on FirebaseAuthException catch (e) {
  //     // 3️⃣ Special case: user-not-found ⇒ maybe this is the FIRST admin
  //     log("+++++++++++++++++++> ${e.code}");
  //     if (e.code == 'user-not-found' || e.code == "invalid-credential") {
  //       final adminSnapshot = await FirebaseFirestore.instance.collection(CollectionName.admin).limit(1).get();
  //
  //       if (adminSnapshot.docs.isEmpty) {
  //         try {
  //           UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
  //             email: email,
  //             password: password,
  //           );
  //
  //           AdminModel adminModel = AdminModel(
  //             email: email,
  //             name: "",
  //             image: "",
  //             contactNumber: "",
  //             isDemo: false,
  //           );
  //
  //           Constant.isDemoSet(adminModel);
  //           print("+++++++++++++++++++> demo set from login on create User :: ${adminModel.isDemo}");
  //           await FirebaseFirestore.instance.collection(CollectionName.admin).doc(userCredential.user!.uid).set(adminModel.toJson());
  //
  //           ShowToastDialog.closeLoader();
  //           ShowToastDialog.successToast("Logged in successfully!".tr);
  //           Get.offAllNamed(Routes.DASHBOARD_SCREEN);
  //         } on FirebaseAuthException catch (createError) {
  //           ShowToastDialog.closeLoader();
  //           ShowToastDialog.errorToast(createError.message ?? "Failed to create admin.".tr);
  //         }
  //       } else {
  //         // There are admins already, so this email is truly invalid
  //         ShowToastDialog.closeLoader();
  //         ShowToastDialog.errorToast("No user found with this email.".tr);
  //       }
  //     } else {
  //       // 4️⃣ Other auth errors
  //       ShowToastDialog.closeLoader();
  //       String errorMessage;
  //
  //       switch (e.code) {
  //         case 'invalid-email':
  //           errorMessage = 'The email address is invalid.'.tr;
  //           break;
  //         case 'user-disabled':
  //           errorMessage = 'This user account has been disabled.'.tr;
  //           break;
  //         case 'wrong-password':
  //           errorMessage = 'Incorrect password.'.tr;
  //           break;
  //         case 'email-already-in-use':
  //           errorMessage = 'This email is already registered.'.tr;
  //           break;
  //         case 'weak-password':
  //           errorMessage = 'Password should be at least 6 characters.'.tr;
  //           break;
  //         default:
  //           errorMessage = 'Login failed. Please try again.'.tr;
  //       }
  //
  //       ShowToastDialog.errorToast(errorMessage);
  //     }
  //   } catch (e) {
  //     ShowToastDialog.closeLoader();
  //     ShowToastDialog.errorToast("Something went wrong. Please try again.".tr);
  //   }
  // }

  Future<void> getData() async {
    // email.value = Constant.adminModel!.name.toString();
    // password.value = Constant.adminModel!.password.toString();
    await Constant.getCurrencyData();
    await Constant.getLanguageData();
  }
}
