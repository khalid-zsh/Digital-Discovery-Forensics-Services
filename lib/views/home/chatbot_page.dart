import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import '../../controllers/settings_controller.dart';
import '../../utils/webview_utils.dart';

class ChatDialogKeyboard extends StatefulWidget {
  final InAppWebViewController? webViewController;

  const ChatDialogKeyboard({super.key, required this.webViewController});

  @override
  State<ChatDialogKeyboard> createState() => _ChatDialogKeyboardState();
}

class _ChatDialogKeyboardState extends State<ChatDialogKeyboard> {
  bool _isLoading = false;
  bool _isCapsEnabled = false;
  bool _isShiftEnabled = false;
  bool _forceKeyboardVisible = true;
  bool _isNumberKeyboard = false;
  InAppWebViewController? webViewController;

  bool get _shouldShowKeyboard => _forceKeyboardVisible;

  @override
  void initState() {
    super.initState();
    SystemChannels.textInput.invokeMethod('TextInput.hide');
    Future.delayed(Duration.zero, () {
      _initializeKeyboard();
    });
  }

  Future<void> _initializeKeyboard() async {
    setState(() => _isLoading = true);
    await _prepareWebView2Path();
    if (widget.webViewController != null) {
      await _disableSystemKeyboardJS();
      await _setupJavaScriptHandlers();
    }
    setState(() => _isLoading = false);
  }

  Future<void> _prepareWebView2Path() async {
    try {
      await getWebView2DataPath();
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _setupJavaScriptHandlers() async {
    webViewController = widget.webViewController;

    webViewController?.addJavaScriptHandler(
      handlerName: 'inputFocused',
      callback: (args) {
        if (mounted) {
          setState(() {
            _isNumberKeyboard = args.isNotEmpty ? args[0]['isNumber'] ?? false : false;
          });
        }
        _disableSystemKeyboardJS();
      },
    );

    webViewController?.addJavaScriptHandler(
      handlerName: 'inputBlurred',
      callback: (args) {
        if (mounted) {
          setState(() {
            _isNumberKeyboard = args.isNotEmpty ? args[0]['isNumber'] ?? false : false;
          });
        }
        _disableSystemKeyboardJS();
      },
    );

    for (int i = 0; i < 3; i++) {
      await Future.delayed(const Duration(milliseconds: 300));
      await _disableSystemKeyboardJS();
      await _preventDefaultFocus();
    }

    await webViewController?.evaluateJavascript(source: _getInputTrackingJS());
    await _disableSystemKeyboardJS();
    await _preventDefaultFocus();
  }

  Future<void> _disableSystemKeyboardJS() async {
    await webViewController?.evaluateJavascript(source: """
    (function() {
      const preventAllInput = (el) => {
        if (!el) return;

        el.setAttribute('readonly', 'true');
        el.setAttribute('inputmode', 'none');
        el.setAttribute('aria-readonly', 'true');
        el.setAttribute('autocomplete', 'off');
        el.setAttribute('autocorrect', 'off');
        el.setAttribute('autocapitalize', 'off');
        el.style.caretColor = 'transparent';
        el.style.userSelect = 'none';

        ['focus', 'mousedown', 'touchstart', 'keydown', 'keypress', 'keyup'].forEach(evt => {
          el.addEventListener(evt, (e) => {
            e.preventDefault();
            e.stopImmediatePropagation();
            if (evt === 'focus') el.blur(); 
          }, true);
        });
      };

      const inputs = document.querySelectorAll('input, textarea, [contenteditable="true"]');
      inputs.forEach(preventAllInput);

      const observer = new MutationObserver((mutations) => {
        mutations.forEach((mutation) => {
          mutation.addedNodes.forEach((node) => {
            if (node.nodeType === 1) {
              const newInputs = node.querySelectorAll?.('input, textarea, [contenteditable="true"]') || [];
              newInputs.forEach(preventAllInput);

              if (node.matches?.('input, textarea, [contenteditable="true"]')) {
                preventAllInput(node);
              }
            }
          });
        });
      });

      observer.observe(document.body, { childList: true, subtree: true });

      document.addEventListener('focusin', (e) => {
        if (e.target.matches('input, textarea, [contenteditable="true"]')) {
          e.preventDefault();
          e.stopImmediatePropagation();
          e.target.blur();
        }
      }, true);

      const style = document.createElement('style');
      style.innerHTML = `
        input, textarea, [contenteditable="true"] {
          ime-mode: disabled !important;
          caret-color: transparent !important;
          user-select: none !important;
          -webkit-user-modify: read-only !important;
        }
      `;
      document.head.appendChild(style);
    })();
  """);
  }



  String _getInputTrackingJS() {
    return """
    if (!window.flutterFindActiveInput) {
      window.flutterFindActiveInput = function() {
        let active = document.activeElement;
        if (active && (active.tagName === 'INPUT' || active.tagName === 'TEXTAREA' || active.isContentEditable)) {
          return active;
        }

        const iframes = document.getElementsByTagName('iframe');
        for (let i = 0; i < iframes.length; i++) {
          try {
            const iframeDoc = iframes[i].contentDocument || iframes[i].contentWindow.document;
            active = iframeDoc.activeElement;
            if (active && (active.tagName === 'INPUT' || active.tagName === 'TEXTAREA' || active.isContentEditable)) {
              return active;
            }
          } catch (e) { continue; }
        }

        const tawkInput = document.querySelector('#chatInput, .tawk-message-input, [name="message"]');
        if (tawkInput) {
          tawkInput.focus();
          return tawkInput;
        }

        return null;
      };
    }

    (function() {
      function disableNativeKeyboard(element) {
        if (!element) return;
        element.setAttribute('readonly', 'true');
        element.setAttribute('inputmode', 'none');
        element.style.caretColor = 'transparent';
        element.style.userSelect = 'none';

        element.addEventListener('focus', (e) => {
          const isNumber = element.type === 'number' ||
                           element.inputMode === 'numeric' ||
                           (element.getAttribute('pattern') || '').includes('[0-9]');
          window.flutter_inappwebview.callHandler('inputFocused', { isNumber: isNumber });
        }, true);

        ['keydown', 'keypress', 'keyup'].forEach(event => {
          element.addEventListener(event, (e) => {
            e.preventDefault();
            e.stopImmediatePropagation();
          }, true);
        });
      }

      const inputs = document.querySelectorAll('input, textarea, [contenteditable="true"]');
      inputs.forEach((input) => {
        disableNativeKeyboard(input);
        input.setAttribute('data-custom-keyboard-handled', 'true');
      });

      const observer = new MutationObserver((mutations) => {
        mutations.forEach((mutation) => {
          mutation.addedNodes.forEach((node) => {
            if (node.nodeType === 1) {
              const newInputs = node.querySelectorAll?.('input, textarea, [contenteditable="true"]') || [];
              newInputs.forEach((input) => {
                if (!input.hasAttribute('data-custom-keyboard-handled')) {
                  disableNativeKeyboard(input);
                  input.setAttribute('data-custom-keyboard-handled', 'true');
                }
              });

              if (node.matches?.('input, textarea, [contenteditable="true"]') &&
                  !node.hasAttribute('data-custom-keyboard-handled')) {
                disableNativeKeyboard(node);
                node.setAttribute('data-custom-keyboard-handled', 'true');
              }
            }
          });
        });
      });

      observer.observe(document.body, { childList: true, subtree: true });
    })();
  """;
  }


  Future<void> _insertText(String text) async {
    if (widget.webViewController == null) return;
    final escapedText = jsonEncode(text);
    await webViewController?.evaluateJavascript(source: """
      (function() {
        const el = window.flutterFindActiveInput();
        if (!el) return;
        el.removeAttribute('readonly');
        try {
          if (el.isContentEditable) {
            const selection = window.getSelection();
            if (selection && selection.rangeCount > 0) {
              const range = selection.getRangeAt(0);
              range.deleteContents();
              range.insertNode(document.createTextNode($escapedText));
              const newRange = document.createRange();
              newRange.selectNodeContents(el);
              newRange.collapse(false);
              selection.removeAllRanges();
              selection.addRange(newRange);
            } else {
              el.innerHTML += $escapedText;
            }
          } else {
            const start = el.selectionStart;
            const end = el.selectionEnd;
            if (typeof start === 'number' && typeof end === 'number') {
              el.value = el.value.substring(0, start) + $escapedText + el.value.substring(end);
              el.selectionStart = el.selectionEnd = start + $escapedText.length;
            } else {
              el.value += $escapedText;
            }
          }
          ['input', 'change', 'keydown', 'keypress', 'keyup'].forEach(eventType => {
            const event = new Event(eventType, { bubbles: true });
            el.dispatchEvent(event);
          });
          el.setAttribute('readonly', 'true');
        } catch (e) {
          console.error('Insert error:', e);
        }
      })();
    """);
  }

  Future<void> _backspace() async {
    if (widget.webViewController == null) return;
    await webViewController?.evaluateJavascript(source: """
      (function() {
        const el = window.flutterFindActiveInput();
        if (!el) return;
        el.removeAttribute('readonly');
        try {
          if (el.isContentEditable) {
            const selection = window.getSelection();
            if (selection && selection.rangeCount > 0) {
              const range = selection.getRangeAt(0);
              if (!range.collapsed) {
                range.deleteContents();
              } else {
                range.setStart(el, Math.max(0, range.startOffset - 1));
                range.deleteContents();
              }
            }
          } else {
            const start = el.selectionStart;
            const end = el.selectionEnd;
            if (typeof start === 'number' && start > 0) {
              el.value = el.value.substring(0, start - 1) + el.value.substring(end);
              el.selectionStart = el.selectionEnd = start - 1;
            } else if (el.value.length > 0) {
              el.value = el.value.substring(0, el.value.length - 1);
            }
          }
          ['input', 'change', 'keydown', 'keypress', 'keyup'].forEach(eventType => {
            const event = new Event(eventType, { bubbles: true });
            el.dispatchEvent(event);
          });
          el.setAttribute('readonly', 'true');
        } catch (e) {
          console.error('Backspace error:', e);
        }
      })();
    """);
  }

  Future<void> _preventDefaultFocus() async {
    await widget.webViewController?.evaluateJavascript(source: """
      document.addEventListener('focusin', (e) => {
        if (e.target.matches('input, textarea, [contenteditable="true"]')) {
          e.preventDefault();
          e.stopImmediatePropagation();
          e.target.blur();
        }
      }, true);
    """);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const SizedBox.shrink();
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: _shouldShowKeyboard ? 200 : 0,
      child: _shouldShowKeyboard ? _buildKeyboardContent() : null,
    );
  }

  Widget _buildKeyboardContent() {
    return DesktopStyleKeyboard(
      isCaps: _isCapsEnabled,
      isShift: _isShiftEnabled,
      isNumberKeyboard: _isNumberKeyboard,
      onCapsToggle: () {
        setState(() {
          _isCapsEnabled = !_isCapsEnabled;
          _forceKeyboardVisible = true;
        });
      },
      onShiftToggle: () {
        setState(() {
          _isShiftEnabled = !_isShiftEnabled;
          _forceKeyboardVisible = true;
        });
      },
      onTextInput: (text) {
        _insertText(text);
        if (_isShiftEnabled) {
          setState(() => _isShiftEnabled = false);
        }
      },
      onBackspace: _backspace,
      onEnter: () => _insertText('\n'),
      onTab: () => _insertText('\t'),
      onSpace: () => _insertText(' '),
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
          child: Text(
            display,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18, // Increased font size
            ),
          ),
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
            padding: const EdgeInsets.symmetric( vertical: 20),
          ),
          onPressed: onPressed,
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
            ),
          ),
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

class ChatDialogWithKeyboard extends StatefulWidget {
  const ChatDialogWithKeyboard({super.key});

  @override
  State<ChatDialogWithKeyboard> createState() => _ChatDialogWithKeyboardState();
}

class _ChatDialogWithKeyboardState extends State<ChatDialogWithKeyboard> {
  final GlobalKey webViewKey = GlobalKey();
  InAppWebViewController? _webViewController;
  final settingsController = Get.find<SettingsController>();
  Timer? _keyboardCheckTimer;

  @override
  void initState() {
    super.initState();
    _keyboardCheckTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (_webViewController != null) {
        _webViewController?.evaluateJavascript(source: """
          document.querySelectorAll('input, textarea, [contenteditable="true"]').forEach(el => {
            el.blur();
            el.setAttribute('readonly', 'true');
          });
        """);
      }
    });
  }

  @override
  void dispose() {
    _keyboardCheckTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Align(
          alignment: Alignment.topRight,
          child: FractionallySizedBox(
            heightFactor: 0.9,
            widthFactor: 0.35,
            child: Dialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15)),
              child: SizedBox(
                width: MediaQuery.of(context).size.width * 0.27,
                height: MediaQuery.of(context).size.height * 0.8,
                child: FocusScope(
                  canRequestFocus: false,
                  child: InAppWebView(
                    key: webViewKey,
                    initialUrlRequest: URLRequest(
                      url: WebUri(settingsController.settings.value.chatDirectLink),
                    ),
                    onWebViewCreated: (controller) {
                      _webViewController = controller;
                      setState(() {});
                    },
                    onLoadStart: (controller, url) {
                      debugPrint("Chat Load Started: $url");
                    },
                    onLoadStop: (controller, url) async {
                      debugPrint("Chat Loaded: $url");
                    },
                    onConsoleMessage: (controller, message) {
                      debugPrint("WebView Console: ${message.message}");
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top:  580,
          bottom: 0,
          left: 0,
          right: 480,
          child: _webViewController != null
              ? ChatDialogKeyboard(webViewController: _webViewController)
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

void showChatDialog(BuildContext context) async {
  showDialog(
    context: context,
    barrierDismissible: true,
    builder: (BuildContext context) {
      return const ChatDialogWithKeyboard();
    },
  ).then((_) {
    // cleanup when the dialog is closed
  });
}