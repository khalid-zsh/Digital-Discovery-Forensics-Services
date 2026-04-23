import 'dart:ui';
import 'package:ddfs/controllers/settings_controller.dart';
import 'package:ddfs/services/settings_password_protection.dart';
import 'package:ddfs/utils/shut_down.dart';
import 'package:ddfs/views/home/calendly_page.dart';
import 'package:ddfs/views/home/chatbot_page.dart';
import 'package:ddfs/views/home/empty_page.dart';
import 'package:ddfs/views/home/extraction_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'device_list_page.dart';
import 'help_support.dart';
import 'logs_page.dart';
import 'Intake_form.dart';
import 'terms_conditions_page.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final SettingsController _settingsController = Get.find<SettingsController>();

  final List<Map<String, dynamic>> service = [
    {'icon': 'assets/icon/7.png', 'title': 'Mobile\nData Extraction', 'page': ExtractionPage(appbarName: "Mobile Phone"), 'termsKey': 'accepted_terms_mobile'},
    {'icon': 'assets/icon/8.png', 'title': 'Tablet\nData Extraction', 'page': ExtractionPage(appbarName: "Tablet"), 'termsKey': 'accepted_terms_tablet'},
    {'icon': 'assets/icon/9.png', 'title': 'PC or Mac\nData Extraction', 'page': ExtractionPage(appbarName: "PC or Mac"), 'termsKey': 'accepted_terms_pc_mac'},
    {'icon': 'assets/icon/10.png', 'title': 'Schedule\nAppointment', 'page': CalendlyPage()},
    {'icon': 'assets/icon/intakeform.png', 'title': 'Intake\nForm', 'page': const IntakeForm()},
  ];

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenWidth < 1000;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        toolbarHeight: screenHeight * 0.05,
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFF004AAD),
        title: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            'D D F S   D A T A  E X T R A C T I O N   H U B',
            style: TextStyle(
              fontFamily: 'Font-1',
              letterSpacing: 2,
              fontSize: isSmallScreen ? 16 : 26,
            ),
          ),
        ),
        centerTitle: true,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            children: [
              Column(
                children: [
                  Container(
                    color: const Color(0xFF282424),
                    height: screenHeight * 0.12,
                    padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.02),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Row(
                            children: [
                              Image.asset(
                                'assets/Logo/ddfs_logo.png',
                                height: screenHeight * 1.0,
                                width: screenWidth * 0.1,
                              ),
                              const SizedBox(width: 30),
                              _menuItem("Menu", () => Get.to(() => const EmptyPage())),
                              SizedBox(width: 18),
                              _divider(),
                              SizedBox(width: 18),
                              _menuItem("Devices", () => Get.to(() => const DeviceListPage())),
                              SizedBox(width: 18),
                              _divider(),
                              SizedBox(width: 18),
                              _menuItem("Settings", () => Get.to(() => SettingsPasswordProtection())),
                              SizedBox(width: 18),
                              _divider(),
                              SizedBox(width: 18),
                              _menuItem("Help", () => Get.to(() => const HelpSupport())),
                              SizedBox(width: 18),
                              _divider(),
                              SizedBox(width: 18),
                              GestureDetector(
                                onTap: () => Get.to(() => const LogsPage()),
                                child: Image.asset('assets/icon/6.png', height: 40, color: Colors.red),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            SizedBox(width: 20),
                            GestureDetector(
                              onTap: () => Get.to(() => const LogsPage()),
                              child: Image.asset('assets/icon/1.png', height: 300,),
                            ),
                            GestureDetector(
                              onTap: () => Get.to(() => const LogsPage()),
                              child: Image.asset('assets/icon/2.png', height: 60, color: Colors.amberAccent),
                            ),
                            const SizedBox(width: 15),
                            GestureDetector(
                              onTap: () => Get.to(() => const HelpSupport()),
                              child: Image.asset('assets/icon/3.png', height: 60),
                            ),
                            const SizedBox(width: 15),
                            GestureDetector(
                              onTap: () => Get.to(() => SettingsPasswordProtection()),
                              child: Image.asset('assets/icon/4.png', height: 60),
                            ),
                            const SizedBox(width: 15),
                            GestureDetector(
                              onTap: (){
                                showGeneralDialog(
                                  barrierLabel: "Shutdown",
                                  barrierColor: Colors.black.withAlpha(140),
                                  transitionDuration: const Duration(milliseconds: 300),
                                  context: context,
                                  pageBuilder: (context, anim1, anim2) {
                                    return Center(
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(20),
                                        child: BackdropFilter(
                                          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                                          child: Container(
                                            width: 500,
                                            padding: const EdgeInsets.all(25),
                                            decoration: BoxDecoration(
                                              color: const Color.fromARGB(20, 255, 255, 255),
                                              borderRadius: BorderRadius.circular(20),
                                              border: Border.all(
                                                color: const Color.fromARGB(51, 255, 255, 255),
                                              ),
                                            ),
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    const Icon(Icons.power_settings_new, size: 50, color: Colors.white),
                                                    const SizedBox(width: 20),
                                                    Expanded(
                                                      child: Column(
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: const [
                                                          Text(
                                                            "Are you sure you want to Shut Down your computer now?",
                                                            style: TextStyle(
                                                              fontSize: 20,
                                                              color: Colors.white,
                                                              fontWeight: FontWeight.bold,
                                                              decoration: TextDecoration.none,
                                                            ),
                                                          ),
                                                          SizedBox(height: 10),
                                                          Text(
                                                            "If you do not want to shut down your computer then click the Cancel button.",
                                                            style: TextStyle(
                                                              fontSize: 14,
                                                              color: Colors.white70,
                                                              decoration: TextDecoration.none,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 30),
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      child: ElevatedButton(
                                                        onPressed: () {
                                                          Navigator.of(context).pop();
                                                          shutDownPC();
                                                        },
                                                        style: ElevatedButton.styleFrom(
                                                          backgroundColor: Color(0xFF004AAD),
                                                          foregroundColor: Colors.white,
                                                          padding: const EdgeInsets.symmetric(vertical: 14),
                                                          shape: RoundedRectangleBorder(
                                                            borderRadius: BorderRadius.circular(12),
                                                          ),
                                                        ),
                                                        child: const Text("Shut Down"),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 12),
                                                    Expanded(
                                                      child: OutlinedButton(
                                                        onPressed: () => Navigator.of(context).pop(),
                                                        style: OutlinedButton.styleFrom(
                                                          foregroundColor: Colors.white,
                                                          side: const BorderSide(color: Colors.white54),
                                                          padding: const EdgeInsets.symmetric(vertical: 14),
                                                          shape: RoundedRectangleBorder(
                                                            borderRadius: BorderRadius.circular(12),
                                                          ),
                                                        ),
                                                        child: const Text("Cancel"),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                  transitionBuilder: (context, anim1, _, child) {
                                    return Transform.scale(
                                      scale: anim1.value,
                                      child: Opacity(opacity: anim1.value, child: child),
                                    );
                                  },
                                );
                              },
                              child: Image.asset('assets/icon/shutdown.png', height: 60),
                            ),
                          ],
                        )
                      ],
                    ),
                  ),

                  Expanded(
                    child: Container(
                      margin: EdgeInsets.only(
                          left: 70, top: 60, bottom: 80,right: 70
                      ),
                      color: const Color(0xFF282424),
                      child: Column(
                        children: [
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.all(screenWidth * 0.02),
                              child: GridView.builder(
                                shrinkWrap: true,
                                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: isSmallScreen ? 2 : 5,
                                  childAspectRatio: isSmallScreen ? 0.9 : 0.7,
                                  crossAxisSpacing: screenWidth * 0.05,
                                  mainAxisSpacing: screenHeight * 0.02,
                                ),
                                itemCount: service.length,
                                itemBuilder: (context, index) {
                                  return _buildServiceCard(context, index);
                                },
                              ),
                            ),
                          ),

                          Padding(
                            padding: EdgeInsets.symmetric(vertical: screenHeight * 0.03),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                SizedBox(width: 30),
                                OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(width: 2.0, color: Colors.transparent),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(4.0),
                                    ),
                                      padding: EdgeInsets.all(12),
                                      tapTargetSize: MaterialTapTargetSize.padded
                                  ),
                                  onPressed: () => Get.to(() => const TermsConditionsPage(showButtons: false)),
                                  child: Column(
                                    children: [
                                      Image.asset(
                                        'assets/icon/13.png',
                                        color: const Color(0xFF004AAD),
                                        height: MediaQuery.of(context).size.height * 0.06,
                                        width: MediaQuery.of(context).size.height * 0.06,
                                      ),
                                      const SizedBox(height: 1),

                                      Text(
                                        'Terms &\nConditions',
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(color: Colors.white, fontSize: 12, height: 1.5),

                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: Column(
                                    children: [
                                      Text(
                                        'R E M O T E  D A T A  C O L L E C T I O N  U N I T',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontFamily: 'Font-1',
                                          color: Colors.white,
                                          fontSize: isSmallScreen ? 16 : 24,
                                          letterSpacing: 2,
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      Obx(() => Text(
                                        'U N I T  I D : ${_settingsController.settings.value.unitId}',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontFamily: '',
                                          color: const Color(0xFF737373),
                                          fontSize: isSmallScreen ? 14 : 18,
                                          letterSpacing: 3,
                                        ),
                                      )),
                                      const SizedBox(height: 5),
                                      Text(
                                        '2 4 / 7   C U S T O M E R   S E R V I C E   8 7 7 . 4 7 1 . D D F S',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontFamily: '',
                                          color: const Color(0xFF737373),
                                          fontSize: isSmallScreen ? 14 : 18,
                                          letterSpacing: 3,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      side: BorderSide(width: 2.0, color: Colors.transparent),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(4.0),
                                      ),
                                        padding: EdgeInsets.all(12),
                                        tapTargetSize: MaterialTapTargetSize.padded
                                    ),
                                    onPressed: () => showChatDialog(context),
                                    child: Column(
                                      children: [
                                        Image.asset(
                                          'assets/icon/12.png',
                                          color: const Color(0xFF004AAD),
                                          height: MediaQuery.of(context).size.height * 0.06,
                                          width: MediaQuery.of(context).size.height * 0.06,
                                        ),
                                        const SizedBox(height: 1),
                                        Text(
                                          'Click to Chat',
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(color: Colors.white, fontSize: 12, height: 1.7),
                                        ),
                                      ],
                                    )
                                ),

                                SizedBox(width: 30),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              // Bottom Bar
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  color: const Color(0xFF004AAD),
                  padding: EdgeInsets.all(screenHeight * 0.005),
                  child: Stack(
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'DDFS GUI BUILD_1 V1 022025',
                          style: TextStyle(
                            fontFamily: 'CustomFont',
                            color: Colors.white,
                            fontSize: screenHeight * 0.011,
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.center,
                        child: Text(
                          'Copyright © 2025 DDFS. All rights reserved.',
                          style: TextStyle(
                            fontFamily: 'CustomFont',
                            color: Colors.white,
                            fontSize: screenHeight * 0.011,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _divider() {
    return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
    child: SizedBox(
    height: 20,
    width: 2,
    child: DecoratedBox(decoration: BoxDecoration(color: Colors.grey)),
    ));
  }

  Widget _menuItem(String title, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        title,
        style: TextStyle(
          color: Colors.grey,
          fontSize: 28,
        ),
      ),
    );
  }


  Widget _buildServiceCard(BuildContext context, int index) {
    final screenHeight = MediaQuery.of(context).size.height;
    final iconHeight = screenHeight * 0.1;

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFF363434), width: 2),
        borderRadius: BorderRadius.circular(0),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(service[index]['icon'], height: iconHeight),
          const SizedBox(height: 10),
          Text(
            service[index]['title'],
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Font-3',
              color: Colors.grey,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: () => _navigateToPage(context, service[index]['page'], service[index]['termsKey']),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFF004AAD)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.zero,
              ),
            ),
            child: const Text(
              'Get Started',
              style: TextStyle(
                fontFamily: 'Font-2',
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _navigateToPage(BuildContext context, Widget page, String? termsKey) async {
    if (page is ExtractionPage) {
      Get.to(() => TermsConditionsPage(
        nextPage: page,
        termsKey: termsKey,
        extractionType: page.appbarName,
      ));
      return;
    }
    Get.to(() => page);
  }
}