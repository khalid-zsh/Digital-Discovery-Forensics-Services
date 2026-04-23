import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:ddfs/controllers/settings_controller.dart';
import 'package:ddfs/utils/file_utils.dart';


class TermsConditionsPage extends StatelessWidget {
  final Widget? nextPage;
  final bool showButtons;
  final String? termsKey;
  final String? extractionType;

  const TermsConditionsPage({
    super.key,
    this.nextPage,
    this.showButtons = true,
    this.termsKey,
    this.extractionType,
  });

  Future<void> _acceptTerms(BuildContext context) async {
    if (termsKey != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(termsKey!, true);
    }
    if (nextPage != null) Get.off(() => nextPage!);
  }

  @override
  Widget build(BuildContext context) {
    final _settingsController = Get.find<SettingsController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Terms and Conditions')),
      body: Column(
        children: [
          Expanded(
            child: Obx(() {
              final termsPdfPath = _settingsController.settings.value.termsPdfPath;
              final normalizedPath = termsPdfPath.replaceAll(r'\', '/');

              return FutureBuilder<bool>(
                future: FileUtils.fileExists(normalizedPath),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError || !snapshot.data!) {
                    return SfPdfViewer.asset('assets/pdf/Terms_Condition.pdf');
                  }
                  return SfPdfViewer.file(
                    File(normalizedPath),
                    canShowScrollHead: true,
                    enableDoubleTapZooming: true,
                  );
                },
              );
            }),
          ),
          if (showButtons) ...[
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () => _acceptTerms(context),
                    child: const Text('Agree'),
                  ),
                  ElevatedButton(
                    onPressed: () => Get.back(),
                    child: const Text('Disagree'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ],
      ),
    );
  }
}
