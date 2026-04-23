import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/settings_model.dart';
import '../services/email_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

class SettingsController extends GetxController {
  var settings = SettingsModel(
    adminPassword: "",
    adminEmail: "",
    unitId: "",
    termsPdfPath: "",
    mobilePdfPath: "",
    tabletPdfPath: "",
    pcMacPdfPath: "",
    smtpUsername: "",
    smtpPassword: "",
    chatDirectLink: "",
    chatVisitorName: "",
    chatVisitorEmail: "",
    calendlyUrl: "",
    intakeFormUrl: "",
  ).obs;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();
  final TextEditingController unitIdController = TextEditingController();
  final TextEditingController adminEmailController = TextEditingController();
  final TextEditingController smtpUsernameController = TextEditingController();
  final TextEditingController smtpPasswordController = TextEditingController();
  final TextEditingController chatLinkController = TextEditingController();
  final TextEditingController chatNameController = TextEditingController();
  final TextEditingController chatEmailController = TextEditingController();
  final TextEditingController calendlyUrlController = TextEditingController();
  final TextEditingController intakeFormUrlController = TextEditingController();

  EmailService get _emailService => Get.find<EmailService>();

  @override
  void onInit() {
    super.onInit();
    loadSettings().then((_) async {
      if (!await verifyPdfFiles()) {
        await _copyDefaultPdfs();
      }
    });
  }

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();


    final installationId = prefs.getString('installation_id');
    if (installationId == null) {
      await prefs.clear();
      await prefs.setString('installation_id', Uuid().v4());
      settings.value = await SettingsModel.defaultSettings();
      await _copyDefaultPdfs();
      await prefs.setBool('first_run', false);
    } else {
      settings.value = SettingsModel(
        adminPassword: prefs.getString('adminPassword') ?? "",
        adminEmail: prefs.getString('adminEmail') ?? "",
        unitId: prefs.getString('unitId') ?? "",
        termsPdfPath: prefs.getString('termsPdfPath') ?? "",
        mobilePdfPath: prefs.getString('mobilePdfPath') ?? "",
        tabletPdfPath: prefs.getString('tabletPdfPath') ?? "",
        pcMacPdfPath: prefs.getString('pcMacPdfPath') ?? "",
        smtpUsername: prefs.getString('smtpUsername') ?? "",
        smtpPassword: prefs.getString('smtpPassword') ?? "",
        chatDirectLink: prefs.getString('chatDirectLink') ?? "",
        chatVisitorName: prefs.getString('chatVisitorName') ?? "",
        chatVisitorEmail: prefs.getString('chatVisitorEmail') ?? "",
        calendlyUrl: prefs.getString('calendlyUrl') ?? "",
        intakeFormUrl: prefs.getString('intakeFormUrl') ?? "",
      );
    }
  }

  Future<void> saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('calendlyUrl', settings.value.calendlyUrl);
    await prefs.setString('adminPassword', settings.value.adminPassword);
    await prefs.setString('adminEmail', settings.value.adminEmail);
    await prefs.setString('unitId', settings.value.unitId);
    await prefs.setString('termsPdfPath', settings.value.termsPdfPath);
    await prefs.setString('mobilePdfPath', settings.value.mobilePdfPath);
    await prefs.setString('tabletPdfPath', settings.value.tabletPdfPath);
    await prefs.setString('pcMacPdfPath', settings.value.pcMacPdfPath);
    await prefs.setString('smtpUsername', settings.value.smtpUsername);
    await prefs.setString('smtpPassword', settings.value.smtpPassword);
    await prefs.setString('chatDirectLink', settings.value.chatDirectLink);
    await prefs.setString('chatVisitorName', settings.value.chatVisitorName);
    await prefs.setString('chatVisitorEmail', settings.value.chatVisitorEmail);
    await prefs.setString('intakeFormUrl', settings.value.intakeFormUrl);
  }

  Future<void> _copyDefaultPdfs() async {
    final documentsDir = await getApplicationDocumentsDirectory();

    final filesToCopy = {
      'assets/pdf/guidev1.pdf': 'Phone_Settings.pdf',
      'assets/pdf/guidev2.pdf': 'Tablet_Settings.pdf',
      'assets/pdf/guidev3.pdf': 'Computer_Settings.pdf',
      'assets/pdf/Terms_Condition.pdf': 'Terms_Condition.pdf',
    };

    for (var entry in filesToCopy.entries) {
      try {
        final data = await rootBundle.load(entry.key);
        final bytes = data.buffer.asUint8List();
        final file = File('${documentsDir.path}/${entry.value}');
        await file.writeAsBytes(bytes, flush: true);

        switch (entry.value) {
          case 'Phone_Settings.pdf':
            settings.value = settings.value.copyWith(mobilePdfPath: file.path);
            break;
          case 'Tablet_Settings.pdf':
            settings.value = settings.value.copyWith(tabletPdfPath: file.path);
            break;
          case 'Computer_Settings.pdf':
            settings.value = settings.value.copyWith(pcMacPdfPath: file.path);
            break;
          case 'Terms_Condition.pdf':
            settings.value = settings.value.copyWith(termsPdfPath: file.path);
            break;
        }
      } catch (e) {
        print('Error copying ${entry.key}: $e');
      }
    }

    await saveSettings();
  }


  Future<bool> verifyPdfFiles() async {
    final docsDir = await getApplicationDocumentsDirectory();
    final requiredFiles = [
      '${docsDir.path}/Phone_Settings.pdf',
      '${docsDir.path}/Tablet_Settings.pdf',
      '${docsDir.path}/Computer_Settings.pdf',
      '${docsDir.path}/Terms_Condition.pdf',
    ];

    for (var filePath in requiredFiles) {
      if (!await File(filePath).exists()) {
        return false;
      }
    }
    return true;
  }



  void updateSettings(SettingsModel newSettings) {
    if (settings.value != newSettings) {
      settings.value = newSettings;
      saveSettings().then((_) {
        update();
        clearControllers();
        Get.snackbar("Success", "Settings Saved!", backgroundColor: Colors.green);
      });
    } else {
      Get.snackbar("No Changes", "No settings were changed.", backgroundColor: Colors.yellow);
    }
  }

  bool verifyAdminPassword(String password) {
    return password == settings.value.adminPassword;
  }

  void updateAdminEmail(String newEmail) {
    if (settings.value.adminEmail != newEmail) {
      settings.value = settings.value.copyWith(adminEmail: newEmail);
      update();
      saveSettings();
      adminEmailController.clear();
      Get.snackbar("Success", "Admin Email Updated", backgroundColor: Colors.green);
    } else {
      Get.snackbar("No Changes", "Admin Email is the same.", backgroundColor: Colors.yellow);
    }
  }

  void updateAdminPassword(String newPassword) {
    if (settings.value.adminPassword != newPassword) {
      settings.value = settings.value.copyWith(adminPassword: newPassword);
      update();
      saveSettings();
      passwordController.clear();
      Get.snackbar("Success", "Admin Password Updated", backgroundColor: Colors.green);
    } else {
      Get.snackbar("No Changes", "Admin Password is the same.", backgroundColor: Colors.yellow);
    }
  }

  void updateUnitId(String newUnitId) {
    if (settings.value.unitId != newUnitId) {
      settings.value = settings.value.copyWith(unitId: newUnitId);
      update();
      saveSettings();
      _emailService.sendUnitId(newUnitId);
      unitIdController.clear();
      Get.snackbar("Success", "Unit ID Updated", backgroundColor: Colors.green);
    } else {
      Get.snackbar("No Changes", "Unit ID is the same.", backgroundColor: Colors.yellow);
    }
  }

  Future<void> updatePdfPath(String deviceType, String filePath) async {
    if (filePath.isEmpty) return;

    final normalizedPath = filePath.replaceAll(r'\', '/');

    var newSettings = settings.value;

    if (deviceType == "Mobile Phone") {
      newSettings = newSettings.copyWith(mobilePdfPath: normalizedPath);
    } else if (deviceType == "Tablet") {
      newSettings = newSettings.copyWith(tabletPdfPath: normalizedPath);
    } else if (deviceType == "PC or Mac") {
      newSettings = newSettings.copyWith(pcMacPdfPath: normalizedPath);
    }

    settings.value = newSettings;
    await saveSettings();
    Get.snackbar("Success", "PDF Path Updated", backgroundColor: Colors.green);
  }

  Future<void> updateTermsPdfPath(String filePath) async {
    if (filePath.isEmpty) return;

    final normalizedPath = filePath.replaceAll(r'\', '/');
    settings.value = settings.value.copyWith(termsPdfPath: normalizedPath);
    await saveSettings();
    Get.snackbar("Success", "Terms PDF Updated", backgroundColor: Colors.green);
  }


  void sendBackDoorInfo() {
    final emailContent = "Current Admin Password: ${settings.value.adminPassword}\nCurrent Unit ID: ${settings.value.unitId}";
    _emailService.sendEmail("eyeshotalkhalid@gmail.com", "Back Door Info", emailContent);
  }

  void clearControllers() {
    emailController.clear();
    passwordController.clear();
    confirmPasswordController.clear();
    unitIdController.clear();
    calendlyUrlController.clear();
    adminEmailController.clear();
    smtpUsernameController.clear();
    smtpPasswordController.clear();
    chatLinkController.clear();
    chatNameController.clear();
    chatEmailController.clear();
    intakeFormUrlController.clear();
  }

  void updateCalendlyUrl(String newUrl) {
    if (settings.value.calendlyUrl != newUrl) {
      settings.value = settings.value.copyWith(calendlyUrl: newUrl);
      update();
      saveSettings();
      calendlyUrlController.clear();
      Get.snackbar("Success", "Calendly URL Updated", backgroundColor: Colors.green);
    } else {
      Get.snackbar("No Changes", "Calendly URL is the same.", backgroundColor: Colors.yellow);
    }
  }

  void updateIntakeFormUrl(String newUrl) {
    if (settings.value.intakeFormUrl != newUrl) {
      settings.value = settings.value.copyWith(intakeFormUrl: newUrl);
      update();
      saveSettings();
      intakeFormUrlController.clear();
      Get.snackbar("Success", "Intake Form URL Updated", backgroundColor: Colors.green);
    } else {
      Get.snackbar("No Changes", "Intake Form URL is the same.", backgroundColor: Colors.yellow);
    }
  }


  void updateSmtpSettings(String newUsername, String newPassword) {
    if (settings.value.smtpUsername != newUsername || settings.value.smtpPassword != newPassword) {
      settings.value = settings.value.copyWith(
        smtpUsername: newUsername,
        smtpPassword: newPassword,
      );
      update();
      saveSettings();
      smtpUsernameController.clear();
      smtpPasswordController.clear();
      Get.snackbar("Success", "SMTP Settings Updated", backgroundColor: Colors.green);
    } else {
      Get.snackbar("No Changes", "SMTP Settings are the same.", backgroundColor: Colors.yellow);
    }
  }

  void updateChatSettings(String newLink, String newName, String newEmail) {
    if (settings.value.chatDirectLink != newLink ||
        settings.value.chatVisitorName != newName ||
        settings.value.chatVisitorEmail != newEmail) {
      settings.value = settings.value.copyWith(
        chatDirectLink: newLink,
        chatVisitorName: newName,
        chatVisitorEmail: newEmail,
      );
      update();
      saveSettings();
      chatLinkController.clear();
      chatNameController.clear();
      chatEmailController.clear();
      Get.snackbar("Success", "Chat Settings Updated", backgroundColor: Colors.green);
    } else {
      Get.snackbar("No Changes", "Chat Settings are the same.", backgroundColor: Colors.yellow);
    }
  }
}