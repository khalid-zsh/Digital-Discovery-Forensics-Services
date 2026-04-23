import 'package:ddfs/services/email_service.dart';
import 'package:ddfs/utils/webview_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ddfs/controllers/settings_controller.dart';
import 'package:ddfs/utils/platform_utils.dart';
import 'package:ddfs/utils/startup_manager.dart';
import 'package:ddfs/utils/notification_utils.dart';
import 'package:ddfs/app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await getWebView2DataPath();

  // Setup full-screen mode
  PlatformUtils.hideTaskbar();
  PlatformUtils.disableCloseButton();
  PlatformUtils.setFullScreen();

  // Enable auto-start at Windows boot
  StartupManager.enableAutoStart();

  // Initialize local notifications
  NotificationUtils.initialize();

  // Use permanent instance to avoid multiple creations
  Get.put(SettingsController(), permanent: true);
  Get.lazyPut(() => EmailService());

  runApp(const DDFSApp());
  debugPrint("Flutter App Started Successfully");
}