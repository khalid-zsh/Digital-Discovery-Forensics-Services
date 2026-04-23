import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:get/get.dart';
import '../../controllers/settings_controller.dart';
import '../../utils/webview_utils.dart';

class CalendlyPage extends StatefulWidget {
  const CalendlyPage({super.key});

  @override
  State<CalendlyPage> createState() => _CalendlyPageState();
}

class _CalendlyPageState extends State<CalendlyPage> {
  final GlobalKey webViewKey = GlobalKey();
  InAppWebViewController? webViewController;
  bool _isLoading = true;
  bool _isDataPathReady = false;
  bool _hasError = false;
  final SettingsController _settingsController = Get.find<SettingsController>();
  bool showCustomKeyboard = true;
  bool isNumberKeyboard = false;
  bool isCaps = false;
  bool isShift = false;
  Timer? _hideKeyboardTimer;
  Timer? _timeoutTimer;

  @override
  void initState() {
    super.initState();
    _initializeWebView();
    SystemChannels.textInput.invokeMethod('TextInput.hide');
  }

  @override
  void dispose() {
    _hideKeyboardTimer?.cancel();
    _timeoutTimer?.cancel();
    super.dispose();
  }

  Future<void> _initializeWebView() async {
    try {
      await _prepareWebView2Path();
      _timeoutTimer = Timer(const Duration(seconds: 30), () {
        if (mounted && _isLoading) {
          setState(() {
            _hasError = true;
            _isLoading = false;
          });
        }
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _hasError = true;
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _prepareWebView2Path() async {
    try {
      await getWebView2DataPath();
      if (mounted) {
        setState(() {
          _isDataPathReady = true;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _hasError = true;
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _disableSystemKeyboardJS() async {
    await webViewController?.evaluateJavascript(source: """
    (function() {
      const disableInput = (el) => {
        el.setAttribute('readonly', 'true');
        el.setAttribute('inputmode', 'none');
        el.style.caretColor = 'transparent';
        el.style.userSelect = 'none';
      };
      
      const inputs = document.querySelectorAll('input, textarea, [contenteditable="true"]');
      inputs.forEach(disableInput);
      
      const observer = new MutationObserver((mutations) => {
        mutations.forEach((mutation) => {
          mutation.addedNodes.forEach((node) => {
            if (node.nodeType === 1) {
              const newInputs = node.querySelectorAll?.('input, textarea, [contenteditable="true"]') || [];
              newInputs.forEach(disableInput);
              if (node.matches?.('input, textarea, [contenteditable="true"]')) {
                disableInput(node);
              }
            }
          });
        });
      });
      
      observer.observe(document.body, { childList: true, subtree: true });
    })();
    """);
  }

  String _getInputTrackingJS() {
    return """
    (function() {
      window._activeInput = null;
      window._isKeyboardActive = true;

      function disableNativeKeyboard(element) {
        if (!element) return;
        element.setAttribute('readonly', 'true');
        element.setAttribute('inputmode', 'none');
        element.style.caretColor = 'transparent';
        element.style.userSelect = 'none';
        element.addEventListener('focus', onFocus);
        element.addEventListener('blur', onBlur);
      }

      function onFocus(e) {
        window._isKeyboardActive = true;
        window._activeInput = e.target;
        const isNumber = e.target.type === 'number' || 
                         e.target.inputMode === 'numeric' ||
                         (e.target.getAttribute('pattern')?.includes('[0-9]'));
        window.flutter_inappwebview.callHandler('inputFocused', { isNumber: isNumber });
      }

      function onBlur(e) {
        setTimeout(() => {
          if (!window._isKeyboardActive) {
            window._activeInput = null;
            window.flutter_inappwebview.callHandler('inputBlurred');
          }
        }, 150);
      }

      function setupInputs() {
        const inputs = document.querySelectorAll('input, textarea, [contenteditable="true"]');
        inputs.forEach(disableNativeKeyboard);
      }

      setupInputs();

      new MutationObserver(function(mutations) {
        mutations.forEach(function(mutation) {
          if (mutation.addedNodes) setupInputs();
        });
      }).observe(document.body, { childList: true, subtree: true });

      document.addEventListener('click', function(event) {
        if (!event.target.closest('input, textarea, [contenteditable="true"]')) {
          window._isKeyboardActive = false;
        }
      }, true);
    })();
    """;
  }

  Future<void> _insertText(String text) async {
    await webViewController?.evaluateJavascript(source: """
    (function() {
      var el = window._activeInput;
      if (el) {
        try {
          el.removeAttribute('readonly');
          var start = el.selectionStart || 0;
          var end = el.selectionEnd || 0;

          if (el.isContentEditable) {
            document.execCommand('insertText', false, "$text");
          } else if (typeof start === 'number' && typeof end === 'number') {
            el.setRangeText("$text", start, end, 'end');
          } else {
            el.value += "$text";
          }

          var event = new Event('input', { bubbles: true });
          el.dispatchEvent(event);
        } catch (e) {
          el.value += "$text";
        }
        el.setAttribute('readonly', 'true');
      }
    })();
    """);
  }

  Future<void> _backspace() async {
    await webViewController?.evaluateJavascript(source: """
    (function() {
      var el = window._activeInput;
      if (el) {
        try {
          el.removeAttribute('readonly');
          var start = el.selectionStart || 0;
          var end = el.selectionEnd || 0;
          if (typeof start === 'number' && typeof end === 'number' && start > 0) {
            el.setRangeText('', start - 1, end, 'end');
          } else {
            el.value = el.value.slice(0, -1);
          }
          var event = new Event('input', { bubbles: true });
          el.dispatchEvent(event);
        } catch (e) {
          el.value = el.value.slice(0, -1);
        }
        el.setAttribute('readonly', 'true');
      }
    })();
    """);
  }

  Future<void> _handleLoadStop(InAppWebViewController controller, WebUri? url) async {
    _timeoutTimer?.cancel();
    if (mounted) {
      setState(() {
        _isLoading = false;
        _hasError = false;
      });
    }

    await controller.evaluateJavascript(source: _getInputTrackingJS());
    await _disableSystemKeyboardJS();
  }

  void _handleReceivedError(InAppWebViewController controller, WebResourceRequest request, WebResourceError error) {
    _timeoutTimer?.cancel();
    if (mounted) {
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  Future<void> _reloadPage() async {
    if (mounted) {
      setState(() {
        _hasError = false;
        _isLoading = true;
      });
    }
    _timeoutTimer = Timer(const Duration(seconds: 30), () {
      if (mounted && _isLoading) {
        setState(() {
          _hasError = true;
          _isLoading = false;
        });
      }
    });
    await webViewController?.reload();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isDataPathReady) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_hasError) {
      return Scaffold(
        appBar: AppBar(title: const Text('Schedule Appointment')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Oops, something went wrong', style: TextStyle(fontSize: 18)),
              const SizedBox(height: 20),
              ElevatedButton(onPressed: _reloadPage, child: const Text('Try Again')),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Schedule Appointment')),
      body: Column(
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.60,
            child: Stack(
              children: [
                InAppWebView(
                  key: webViewKey,
                  initialUrlRequest: URLRequest(
                    url: WebUri(_settingsController.settings.value.calendlyUrl),
                    headers: {'Accept': 'text/html', 'Cache-Control': 'no-cache'},
                  ),
                  onWebViewCreated: (controller) {
                    webViewController = controller;
                    controller.evaluateJavascript(source: _getInputTrackingJS());
                    controller.addJavaScriptHandler(
                      handlerName: 'inputFocused',
                      callback: (args) {
                        final meta = args[0];
                        _hideKeyboardTimer?.cancel();
                        if (mounted) {
                          setState(() {
                            isNumberKeyboard = meta['isNumber'] ?? false;
                            showCustomKeyboard = true;
                          });
                        }
                      },
                    );
                    controller.addJavaScriptHandler(
                      handlerName: 'inputBlurred',
                      callback: (_) {
                        _hideKeyboardTimer?.cancel();
                        _hideKeyboardTimer = Timer(const Duration(milliseconds: 300), () {
                          if (mounted) {
                            setState(() {
                              showCustomKeyboard = false;
                            });
                          }
                        });
                      },
                    );
                  },
                  onLoadStart: (controller, url) {
                    if (mounted) {
                      setState(() {
                        _isLoading = true;
                        _hasError = false;
                      });
                    }
                  },
                  onLoadStop: _handleLoadStop,
                  onReceivedError: _handleReceivedError,
                  initialSettings: InAppWebViewSettings(
                    javaScriptEnabled: true,
                    cacheEnabled: false,
                    transparentBackground: true,
                    disableVerticalScroll: false,
                    disableHorizontalScroll: false,
                    supportZoom: false,
                    useShouldOverrideUrlLoading: true,
                    mediaPlaybackRequiresUserGesture: false,
                    disableContextMenu: true,
                  ),
                  shouldOverrideUrlLoading: (controller, navigationAction) async {
                    return NavigationActionPolicy.ALLOW;
                  },
                  onCreateWindow: (controller, createWindowRequest) async {
                    return false;
                  },
                ),
                if (_isLoading)
                  const Center(child: CircularProgressIndicator()),
              ],
            ),
          ),
          Expanded(
            flex: 1,
            child: DesktopStyleKeyboard(
              isCaps: isCaps,
              isShift: isShift,
              isNumberKeyboard: isNumberKeyboard,
              onCapsToggle: () => setState(() => isCaps = !isCaps),
              onShiftToggle: () => setState(() => isShift = !isShift),
              onTextInput: (value) => _insertText(value),
              onBackspace: () => _backspace(),
              onEnter: () => _insertText("\n"),
              onTab: () => _insertText('\t'),
              onSpace: () => _insertText(' '),
            ),
          ),
        ],
      ),
    );
  }
}
class DesktopStyleKeyboard extends StatelessWidget {
  final bool isCaps;
  final bool isShift;
  final bool isNumberKeyboard;
  final VoidCallback onCapsToggle;
  final VoidCallback onShiftToggle;
  final ValueChanged<String> onTextInput;
  final VoidCallback onBackspace;
  final VoidCallback onEnter;
  final VoidCallback onTab;
  final VoidCallback onSpace;

  const DesktopStyleKeyboard({
    required this.isCaps,
    required this.isShift,
    required this.isNumberKeyboard,
    required this.onCapsToggle,
    required this.onShiftToggle,
    required this.onTextInput,
    required this.onBackspace,
    required this.onEnter,
    required this.onTab,
    required this.onSpace,
    super.key,
  });

  String transform(String char) {
    if (!isCaps && !isShift) return char;
    if (char.length == 1 && RegExp(r'[a-zA-Z]').hasMatch(char)) {
      return char.toUpperCase();
    }
    final shiftMap = {
      '`': '~', '1': '!', '2': '@', '3': '#', '4': '\$', '5': '%', '6': '^',
      '7': '&', '8': '*', '9': '(', '0': ')', '-': '_', '=': '+',
      '[': '{', ']': '}', '\\': '|', ';': ':', '\'': '"', ',': '<', '.': '>', '/': '?'
    };
    return isShift ? (shiftMap[char] ?? char) : char;
  }

  Widget buildKey(String value, {int flex = 1}) {
    final display = transform(value);
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.grey[850],
            padding: const EdgeInsets.symmetric(vertical: 20),
          ),
          onPressed: () => onTextInput(display),
          child: Text(display, style: const TextStyle(color: Colors.white)),
        ),
      ),
    );
  }

  Widget special(String label, VoidCallback onPressed, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.grey[700],
            padding: const EdgeInsets.symmetric(vertical: 20),
          ),
          onPressed: onPressed,
          child: Text(label, style: const TextStyle(color: Colors.white)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isNumberKeyboard) {
      return _buildNumberKeyboard();
    }
    return _buildFullKeyboard();
  }

  Widget _buildNumberKeyboard() {
    return Material(
      color: Colors.black87,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(children: [
            ...['7', '8', '9'].map((c) => buildKey(c)),
            special('Backspace', onBackspace, flex: 2),
          ]),
          Row(children: [
            ...['4', '5', '6'].map((c) => buildKey(c)),
            special('Enter', onEnter, flex: 2),
          ]),
          Row(children: [
            ...['1', '2', '3'].map((c) => buildKey(c)),
            special('Space', onSpace, flex: 2),
          ]),
          Row(children: [
            buildKey('0', flex: 3),
            buildKey('.'),
            special('Tab', onTab, flex: 2),
          ]),
        ],
      ),
    );
  }

  Widget _buildFullKeyboard() {
    return Material(
      color: Colors.black87,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(children: [
            ...['`', '1', '2', '3', '4', '5', '6', '7', '8', '9', '0', '-', '='].map((c) => buildKey(c)),
            special('Backspace', onBackspace, flex: 2),
          ]),
          Row(children: [
            special('Tab', onTab, flex: 2),
            ...['q', 'w', 'e', 'r', 't', 'y', 'u', 'i', 'o', 'p', '[', ']', '\\'].map((c) => buildKey(c)),
          ]),
          Row(children: [
            special('Caps', onCapsToggle, flex: 2),
            ...['a', 's', 'd', 'f', 'g', 'h', 'j', 'k', 'l', ';', '\''].map((c) => buildKey(c)),
            special('Enter', onEnter, flex: 2),
          ]),
          Row(children: [
            special('Shift', onShiftToggle, flex: 3),
            ...['z', 'x', 'c', 'v', 'b', 'n', 'm', ',', '.', '/'].map((c) => buildKey(c)),
            special('Shift', onShiftToggle, flex: 3),
          ]),
          Row(children: [
            special('Space', onSpace, flex: 10),
          ])
        ],
      ),
    );
  }
}