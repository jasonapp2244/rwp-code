import 'package:get/get.dart';

import '../controllers/help_chat_screen_controller.dart';

class HelpChatScreenBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HelpChatScreenController>(
      () => HelpChatScreenController(),
    );
  }
}
