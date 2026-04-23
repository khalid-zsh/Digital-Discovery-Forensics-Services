import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:ddfs/controllers/settings_controller.dart';
import 'package:ddfs/views/home/home_page2.dart';
import '../../services/email_service.dart';

class ExtractionPage extends StatefulWidget {
  final String appbarName;

  const ExtractionPage({super.key, required this.appbarName});

  @override
  _ExtractionPageState createState() => _ExtractionPageState();
}

class _ExtractionPageState extends State<ExtractionPage> {
  final SettingsController _settingsController = Get.find<SettingsController>();
  final EmailService _emailService = EmailService();
  bool _isLoading = true;
  String? _pdfPath;

  @override
  void initState() {
    super.initState();
    _loadPdf();
  }

  Future<void> _loadPdf() async {
    setState(() => _isLoading = true);
    String path = _getPdfPath();

    path = path.replaceAll(r'\', '/');

    if (path.startsWith('assets/')) {
      try {
        await rootBundle.load(path);
        setState(() {
          _pdfPath = path;
          _isLoading = false;
        });
        return;
      } catch (e) {
        print('Error loading asset PDF: $e');
      }
    }

    try {
      final file = File(path);
      final exists = await file.exists();

      if (exists) {
        setState(() {
          _pdfPath = path;
          _isLoading = false;
        });
        return;
      }
    } catch (e) {
      print('Error checking PDF file: $e');
    }


    setState(() {
      _pdfPath = null;
      _isLoading = false;
    });


    print('PDF not found at path: $path');
    print('Current settings: ${_settingsController.settings.value.toJson()}');
  }


  String _getPdfPath() {
    switch (widget.appbarName) {
      case "Mobile Phone":
        return _settingsController.settings.value.mobilePdfPath;
      case "Tablet":
        return _settingsController.settings.value.tabletPdfPath;
      case "PC or Mac":
        return _settingsController.settings.value.pcMacPdfPath;
      default:
        return "";
    }
  }

  void _startDataExtraction() {
    _settingsController.updateUnitId(_settingsController.settings.value.unitId);

    _emailService.sendEmail(
      _settingsController.settings.value.adminEmail,
      "${widget.appbarName} Data Extraction Started",
      "A ${widget.appbarName} Data Extraction has been initiated from Unit ID: ${_settingsController.settings.value.unitId}",
    ).then((_) {
    }).catchError((error) {
      print("Email failed: $error");
    });

    Get.off(() => const HomePage2());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.appbarName} Data Extraction"),
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _pdfPath == null
                ? const Center(
              child: Text(
                "PDF not found!",
                style: TextStyle(color: Colors.red, fontSize: 18),
              ),
            )
                : _pdfPath!.startsWith('assets/')
                ? SfPdfViewer.asset(_pdfPath!)
                : SfPdfViewer.file(File(_pdfPath!)),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _startDataExtraction,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
            ),
            child: const Text("Start Now", style: TextStyle(color: Colors.white, fontSize: 18)),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}