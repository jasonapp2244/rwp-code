// ignore_for_file: deprecated_member_use

import 'dart:convert';
import 'dart:developer';

import 'package:admin/app/constant/collection_name.dart';
import 'package:admin/app/constant/constants.dart';
import 'package:admin/app/models/employee_model.dart';
import 'package:admin/app/models/language_model.dart';
import 'package:admin/app/models/role_permission_model.dart';
import 'package:admin/app/modules/error_screen/bindings/error_screen_binding.dart';
import 'package:admin/app/modules/error_screen/views/error_screen_view.dart';
import 'package:admin/app/routes/app_pages.dart';
import 'package:admin/app/services/google_maps_loader.dart';
import 'package:admin/app/services/localization_service.dart';
import 'package:admin/app/services/shared_preferences/app_preference.dart';
import 'package:admin/app/utils/app_colors.dart';
import 'package:admin/app/utils/dark_theme_provider.dart';
import 'package:admin/app/utils/notification_service.dart';
import 'package:admin/firebase_options.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'dart:html' as html;
import 'app/utils/fire_store_utils.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await NotificationService.initialize();
  await reloadPermissions();
  setupInitialLanguage();
  usePathUrlStrategy();
  if (kIsWeb) {
    cleanWebUrl();
  }
  updateFCMToken();
  await GoogleMapsLoader.load();
  runApp(const MyApp());
}

void cleanWebUrl() {
  final uri = Uri.base;
  if (uri.queryParameters.isNotEmpty) {
    html.window.history.replaceState(
      null,
      '',
      uri.path, // removes ?client_id=xxx
    );
  }
}

Future<void> setupInitialLanguage() async {
  try {
    String savedLang = await AppSharedPreference.getString(
      AppSharedPreference.languageCodeKey,
    );

    if (savedLang.isNotEmpty) {
      // USER SELECTED LANGUAGE
      LanguageModel language = LanguageModel.fromJson(jsonDecode(savedLang));
      Get.updateLocale(Locale(language.code!));
      return;
    }

    // FALLBACK → DEFAULT LANGUAGE
    LanguageModel defaultLang = await Constant.getLanguageData();
    if (defaultLang.code != null) {
      Get.updateLocale(Locale(defaultLang.code!));
    }
  } catch (e) {
    debugPrint("Language setup error: $e");
  }
}

Future<void> reloadPermissions() async {
  String storedId = await AppSharedPreference.getString(AppSharedPreference.storedRoleId);
  if (storedId.isNotEmpty) {
    DocumentSnapshot roleDoc = await FirebaseFirestore.instance.collection(CollectionName.rolePermissions).doc(storedId).get();

    if (roleDoc.exists) {
      Constant.currentUserRole = RolePermissionModel.fromJson(roleDoc.data() as Map<String, dynamic>);
    }
  }
}

Future<void> updateFCMToken() async {
  var currentUser = FirebaseAuth.instance.currentUser;

  if (currentUser != null) {
    String? newToken = await NotificationService.getToken();

    if (newToken != null) {
      final value = await FireStoreUtils.getEmployeeProfile();
      if (value != null) {
        EmployeeModel employee = value;
        employee.fcmToken = newToken;
        await FireStoreUtils.updateEmployee(employee);
      } else {
        log("===> Employee Profile Not get..");
      }
    } else {
      log("===> FCM token not available (check Firebase Console Cloud Messaging / VAPID key if needed).");
    }
  }
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  DarkThemeProvider themeChangeProvider = DarkThemeProvider();

  @override
  void initState() {
    getCurrentAppTheme();
    getData();
    super.initState();
  }

  Future<void> getData() async {
    await FireStoreUtils.getSettings();
  }

  void getCurrentAppTheme() async {
    themeChangeProvider.darkTheme = await themeChangeProvider.darkThemePreference.getTheme();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        return themeChangeProvider;
      },
      child: Consumer<DarkThemeProvider>(
        builder: (context, value, child) {
          return ScreenUtilInit(
              designSize: const Size(390, 844),
              minTextAdapt: true,
              splitScreenMode: true,
              builder: (context, child) {
                return GetMaterialApp(
                  navigatorKey: navigatorKey,
                  builder: EasyLoading.init(),
                  scrollBehavior: MyCustomScrollBehavior(),
                  theme:
                      ThemeData(useMaterial3: false, primaryColor: AppThemData.primaryBlack, primaryTextTheme: const TextTheme(), unselectedWidgetColor: AppThemData.greyShade500),
                  themeMode: ThemeMode.light,
                  debugShowCheckedModeBanner: false,
                  locale: LocalizationService.locale,
                  fallbackLocale: LocalizationService.locale,
                  translations: LocalizationService(),
                  title: "RWP",
                  initialRoute: AppPages.INITIAL,
                  getPages: AppPages.routes,
                  unknownRoute: GetPage(name: Routes.ERROR_SCREEN, page: () => const ErrorScreenView(), binding: ErrorScreenBinding(), transition: Transition.fadeIn),
                );
              });
        },
      ),
    );
  }
}

class MyCustomScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
      };
}
