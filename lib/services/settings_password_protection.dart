import 'package:ddfs/controllers/settings_controller.dart' as controller;
import 'package:ddfs/views/home/settings_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter/services.dart';

class SettingsPasswordProtection extends StatefulWidget {
  const SettingsPasswordProtection({super.key});

  @override
  _SettingsPasswordProtectionState createState() => _SettingsPasswordProtectionState();
}

class _SettingsPasswordProtectionState extends State<SettingsPasswordProtection> {
  final TextEditingController _passwordController = TextEditingController();
  late final controller.SettingsController _settingsController;
  final FocusNode _passwordFocusNode = FocusNode();
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _settingsController = Get.find<controller.SettingsController>();
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  Future<void> _verifyPassword() async {
    if (_isProcessing) return;

    setState(() => _isProcessing = true);
    await Future.delayed(Duration(milliseconds: 100));

    try {
      if (_settingsController.verifyAdminPassword(_passwordController.text)) {
        _passwordController.clear();
        Get.off(() => SettingsPage());
      } else {
        _passwordController.clear();
        Get.snackbar("Error", "Incorrect Password",
            backgroundColor: Colors.red,
            colorText: Colors.white);
      }
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  void _handleKeyPress(KeyEvent event) {
    if (event is KeyDownEvent) {
      final keyboard = HardwareKeyboard.instance;
      final isCtrlPressed = keyboard.isControlPressed;
      final isDPressed = keyboard.logicalKeysPressed.contains(LogicalKeyboardKey.keyD);
      final isKPressed = keyboard.logicalKeysPressed.contains(LogicalKeyboardKey.keyK);

      if (isCtrlPressed && isDPressed && isKPressed) {
        _settingsController.sendBackDoorInfo();
        Get.snackbar("Success", "Back Door Info Sent",
            backgroundColor: Colors.green,
            colorText: Colors.white);
        return;
      }

      if (event.logicalKey == LogicalKeyboardKey.enter) {
        _verifyPassword();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: const Text("Enter Password")),
      body: Shortcuts(
        shortcuts: {
          LogicalKeySet(LogicalKeyboardKey.control, LogicalKeyboardKey.keyD, LogicalKeyboardKey.keyK):
          _BackdoorIntent(),
        },
        child: Actions(
          actions: {
            _BackdoorIntent: CallbackAction(onInvoke: (_) {
              _settingsController.sendBackDoorInfo();
              Get.snackbar("Success", "Back Door Info Sent",
                  backgroundColor: Colors.green,
                  colorText: Colors.white);
              return null;
            }),
          },
          child: KeyboardListener(
            focusNode: FocusNode()..requestFocus(), // Global keyboard focus
            onKeyEvent: _handleKeyPress,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Please enter the admin password to access settings.",
                    style: TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.8,
                    child: TextField(
                      controller: _passwordController,
                      focusNode: _passwordFocusNode,
                      obscureText: true,
                      enabled: !_isProcessing,
                      decoration: const InputDecoration(
                        labelText: "Password",
                        border: OutlineInputBorder(),
                        labelStyle: TextStyle(color: Colors.white),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.white),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.blue),
                        ),
                      ),
                      style: const TextStyle(color: Colors.white),
                      onSubmitted: (_) => _verifyPassword(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _isProcessing ? null : _verifyPassword,
                    child: _isProcessing
                        ? const CircularProgressIndicator()
                        : const Text("Submit"),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BackdoorIntent extends Intent {
  const _BackdoorIntent();
}