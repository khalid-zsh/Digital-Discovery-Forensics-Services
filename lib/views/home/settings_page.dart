import 'dart:io';
import 'package:ddfs/controllers/settings_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final SettingsController _settingsController = Get.find<SettingsController>();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();
  final TextEditingController unitIdController = TextEditingController();
  final TextEditingController calendlyUrlController = TextEditingController();
  final TextEditingController adminEmailController = TextEditingController();
  final TextEditingController smtpUsernameController = TextEditingController();
  final TextEditingController smtpPasswordController = TextEditingController();
  final TextEditingController chatLinkController = TextEditingController();
  final TextEditingController chatNameController = TextEditingController();
  final TextEditingController chatEmailController = TextEditingController();
  final TextEditingController intakeFormUrlController = TextEditingController();

  final RxString mobilePdfPath = ''.obs;
  final RxString tabletPdfPath = ''.obs;
  final RxString pcMacPdfPath = ''.obs;
  final RxString termsPdfPath = ''.obs;

  @override
  void initState() {
    super.initState();
    unitIdController.text = _settingsController.settings.value.unitId;
  }


  Future<void> _pickFile(RxString pathVariable) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result != null && result.files.single.path != null) {
        pathVariable.value = result.files.single.path!;
      }
    } catch (e) {
      Get.snackbar("Error", "Failed to pick file: ${e.toString()}");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Settings", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          elevation: 5,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: ListView(
              children: [
                _buildSectionTitle("Change Setting Page Access Password"),
                _buildTextField(passwordController, "New Password", Icons.lock, obscureText: true),
                _buildTextField(confirmPasswordController, "Confirm Password", Icons.lock, obscureText: true),
                _buildSaveButton("Save Password", () {
                  if (passwordController.text == confirmPasswordController.text) {
                    _settingsController.updateAdminPassword(passwordController.text);
                    passwordController.clear();
                    confirmPasswordController.clear();
                  } else {
                    Get.snackbar("Error", "Passwords do not match", backgroundColor: Colors.red);
                  }
                }),

                _buildSectionTitle("Unit ID"),
                _buildTextField(unitIdController, "Change Unit ID", Icons.vpn_key),
                _buildSaveButton("Save Unit ID", () {
                  if (unitIdController.text.isNotEmpty) {
                    _settingsController.updateUnitId(unitIdController.text);
                    unitIdController.clear();
                  }
                }),

                _buildSectionTitle("Sender Email Setting"),
                Obx(() => _buildCurrentInfo("Current Sender E-mail", _settingsController.settings.value.smtpUsername)),
                _buildTextField(smtpUsernameController, "New Sender Email", Icons.person),
                _buildTextField(smtpPasswordController, "New Sender Password", Icons.lock, obscureText: true),
                _buildSaveButton("Save Email Settings", () {
                  if (smtpUsernameController.text.isNotEmpty && smtpPasswordController.text.isNotEmpty) {
                    _settingsController.updateSmtpSettings(
                      smtpUsernameController.text,
                      smtpPasswordController.text,
                    );
                    smtpUsernameController.clear();
                    smtpPasswordController.clear();
                  } else {
                    Get.snackbar("Error", "Both fields are required", backgroundColor: Colors.red);
                  }
                }),

                _buildSectionTitle("Admin Email"),
                Obx(() => _buildCurrentInfo("Current Admin Email", _settingsController.settings.value.adminEmail)),
                _buildTextField(adminEmailController, "Change Admin Email", Icons.email),
                _buildSaveButton("Save Admin Email", () {
                  if (adminEmailController.text.isNotEmpty) {
                    _settingsController.updateAdminEmail(adminEmailController.text);
                    adminEmailController.clear();
                  }
                }),

                _buildSectionTitle("Upload PDFs"),
                Obx(() => _buildCurrentInfo("Current Mobile PDF", _settingsController.settings.value.mobilePdfPath)),
                _buildFileUploadField("Upload Mobile PDF", mobilePdfPath),
                Obx(() => _buildCurrentInfo("Current Tablet PDF", _settingsController.settings.value.tabletPdfPath)),
                _buildFileUploadField("Upload Tablet PDF", tabletPdfPath),
                Obx(() => _buildCurrentInfo("Current PC/Mac PDF", _settingsController.settings.value.pcMacPdfPath)),
                _buildFileUploadField("Upload PC/Mac PDF", pcMacPdfPath),
                _buildSaveButton("Save PDFs", () {
                  if (mobilePdfPath.isNotEmpty) {
                    _settingsController.updatePdfPath("Mobile Phone", mobilePdfPath.value);
                    mobilePdfPath.value = '';
                  }
                  if (tabletPdfPath.isNotEmpty) {
                    _settingsController.updatePdfPath("Tablet", tabletPdfPath.value);
                    tabletPdfPath.value = '';
                  }
                  if (pcMacPdfPath.isNotEmpty) {
                    _settingsController.updatePdfPath("PC or Mac", pcMacPdfPath.value);
                    pcMacPdfPath.value = '';
                  }
                }),

                _buildSectionTitle("Terms & Conditions PDF"),
                Obx(() => _buildCurrentInfo("Current Terms PDF", _settingsController.settings.value.termsPdfPath)),
                _buildFileUploadField("Upload Terms PDF", termsPdfPath),
                _buildSaveButton("Save Terms PDF", () {
                  if (termsPdfPath.isNotEmpty) {
                    _settingsController.updateTermsPdfPath(termsPdfPath.value);
                    termsPdfPath.value = '';
                  }
                }),

                _buildSectionTitle("Chat Settings"),
                Obx(() => _buildCurrentInfo("Current Chat Link", _settingsController.settings.value.chatDirectLink)),
                _buildTextField(chatLinkController, "New Chat Link", Icons.chat),
                _buildSaveButton("Save Chat Settings", () {
                  if (chatLinkController.text.isNotEmpty) {
                    final unitId = _settingsController.settings.value.unitId.replaceAll(' ', '');
                    final adminEmail = _settingsController.settings.value.adminEmail;
                    _settingsController.updateChatSettings(
                      chatLinkController.text,
                      unitId,
                      "$unitId+$adminEmail",
                    );
                    chatLinkController.clear();
                  } else {
                    Get.snackbar("Error", "Chat Link is required", backgroundColor: Colors.red);
                  }
                }),

                _buildSectionTitle("Calendly Settings"),
                Obx(() => _buildCurrentInfo("Current Calendly URL", _settingsController.settings.value.calendlyUrl)),
                _buildTextField(_settingsController.calendlyUrlController, "New Calendly URL", Icons.link),
                _buildSaveButton("Save Calendly URL", () {
                  if (_settingsController.calendlyUrlController.text.isNotEmpty) {
                    _settingsController.updateCalendlyUrl(_settingsController.calendlyUrlController.text);
                  } else {
                    Get.snackbar("Error", "URL is required", backgroundColor: Colors.red);
                  }
                }),

                _buildSectionTitle("Intake Form URL"),
                Obx(() => _buildCurrentInfo("Current Intake Form URL", _settingsController.settings.value.intakeFormUrl)),
                _buildTextField(_settingsController.intakeFormUrlController, "New Intake Form URL", Icons.link),
                _buildSaveButton("Save Intake Form URL", () {
                  if (_settingsController.intakeFormUrlController.text.isNotEmpty) {
                    _settingsController.updateIntakeFormUrl(_settingsController.intakeFormUrlController.text);
                  } else {
                    Get.snackbar("Error", "URL is required", backgroundColor: Colors.red);
                  }
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.deepPurple)),
    );
  }

  Widget _buildCurrentInfo(String label, String info) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text("$label: ", style: const TextStyle(fontWeight: FontWeight.bold)),
          Expanded(child: Text(info, style: const TextStyle(color: Colors.grey))),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {bool obscureText = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.deepPurple),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }

  Widget _buildSaveButton(String text, VoidCallback onPressed) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 20),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.deepPurple,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
        onPressed: onPressed,
        child: Text(text, style: const TextStyle(fontSize: 16, color: Colors.white)),
      ),
    );
  }

  Widget _buildFileUploadField(String label, RxString pathVariable) {
    return Obx(() => Column(
      children: [
        ListTile(
          title: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(
            pathVariable.value.isEmpty
                ? "No file selected"
                : pathVariable.value.split(Platform.pathSeparator).last,
            style: const TextStyle(color: Colors.grey),
          ),
          trailing: ElevatedButton.icon(
            icon: const Icon(Icons.upload_file, color: Colors.white),
            label: const Text("Upload", style: TextStyle(color: Colors.white)),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
            onPressed: () => _pickFile(pathVariable),
          ),
        ),
        if (pathVariable.value.isNotEmpty)
          ElevatedButton(
            onPressed: () => _openPdf(pathVariable.value),
            child: const Text("Open PDF"),
          ),
      ],
    ));
  }

  void _openPdf(String filePath) async {
    try {
      if (await File(filePath).exists()) {
        await Process.run('start', [filePath], runInShell: true);
      } else {
        Get.snackbar("Error", "File not found!", backgroundColor: Colors.red);
      }
    } catch (e) {
      Get.snackbar("Error", "Could not open PDF: ${e.toString()}");
    }
  }
}
