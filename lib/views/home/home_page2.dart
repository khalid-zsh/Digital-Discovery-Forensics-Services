import 'dart:async';

import 'package:ddfs/controllers/settings_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'home_page.dart';


/*class DiagonalStripesPainter extends CustomPainter {
  final Color color1;
  final Color color2;
  final double stripeWidth;
  final double animationValue;

  DiagonalStripesPainter({
    required this.color1,
    required this.color2,
    required this.stripeWidth,
    required this.animationValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint1 = Paint()..color = color1;
    final paint2 = Paint()..color = color2;


    final offset = animationValue * stripeWidth * 2;


    for (double i = -size.height; i < size.width; i += stripeWidth * 2) {
      final path = Path()
        ..moveTo(i + offset, 0)
        ..lineTo(i + offset + stripeWidth, 0)
        ..lineTo(i + offset + stripeWidth - size.height, size.height)
        ..lineTo(i + offset - size.height, size.height)
        ..close();

      canvas.drawPath(path, paint1);

      final path2 = Path()
        ..moveTo(i + offset + stripeWidth, 0)
        ..lineTo(i + offset + stripeWidth * 2, 0)
        ..lineTo(i + offset + stripeWidth * 2 - size.height, size.height)
        ..lineTo(i + offset + stripeWidth - size.height, size.height)
        ..close();

      canvas.drawPath(path2, paint2);
    }
  }

  @override
  bool shouldRepaint(covariant DiagonalStripesPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue ||
        oldDelegate.color1 != color1 ||
        oldDelegate.color2 != color2 ||
        oldDelegate.stripeWidth != stripeWidth;
  }
}*/

class HomePage2 extends StatefulWidget {
  const HomePage2({super.key});

  @override
  _HomePage2State createState() => _HomePage2State();
}

class _HomePage2State extends State<HomePage2> with SingleTickerProviderStateMixin {
  final SettingsController _settingsController = Get.find<SettingsController>();
/*  late AnimationController _animationController;*/

  @override
  void initState() {
    super.initState();
/*    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();*/

    Timer(const Duration(seconds: 10), () {
      Get.offAll(() => const HomeScreen());
    });
  }

/*  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }*/



  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenWidth < 1000;

    return AbsorbPointer(
      child: Scaffold(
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
                                  height: screenHeight * 0.5,
                                  width: screenWidth * 0.1,
                                ),
                                const SizedBox(width: 30),
                                _menuItem("Menu", () {}),
                                SizedBox(width: 18),
                                _divider(),
                                SizedBox(width: 18),
                                _menuItem("Devices", () {}),
                                SizedBox(width: 18),
                                _divider(),
                                SizedBox(width: 18),
                                _menuItem("Settings", () {}),
                                SizedBox(width: 18),
                                _divider(),
                                SizedBox(width: 18),
                                _menuItem("Help", () {}),
                                SizedBox(width: 18),
                                _divider(),
                                SizedBox(width: 18),
                                Image.asset('assets/icon/6.png', height: 40, color: Colors.red),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              Image.asset('assets/icon/1.png', height: 300),
                              Image.asset('assets/icon/2.png', height: 60, color: Colors.amberAccent),
                              const SizedBox(width: 15),
                              Image.asset('assets/icon/3.png', height: 60),
                              const SizedBox(width: 15),
                              Image.asset('assets/icon/4.png', height: 60),
                              const SizedBox(width: 15),
                              Image.asset('assets/icon/5.png', height: 60),
                            ],
                          )
                        ],
                      ),
                    ),
                    Expanded(
                      child: Container(
                        margin: EdgeInsets.only(left: 70, top: 60, bottom: 80, right: 70),
                        color: const Color(0xFF282424),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset('assets/warning/99.png'),
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: screenHeight * 0.03),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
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
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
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
      ),
    );
  }

  Widget _menuItem(String title, VoidCallback onTap) {
    return Text(
      title,
      style: TextStyle(
        color: Colors.grey,
        fontSize: 28,
      ),
    );
  }
}