import 'package:get/get.dart';

import '../controllers/support_dashboard_controller.dart';

class SupportDashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SupportDashboardController>(
      () => SupportDashboardController(),
    );
  }
}
