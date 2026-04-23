import 'dart:io';
import 'package:path/path.dart' as path;

Future<String> getWebView2DataPath() async {
  final programFilesDir = Directory('C:\\Program Files\\Corsive\\DDFS');
  final webView2DataPath = path.join(programFilesDir.path, 'ddfs.exe.WebView2');
  final directory = Directory(webView2DataPath);

  if (!directory.existsSync()) {
    throw Exception(
        'WebView2 folder not found at: $webView2DataPath\n'
            'Please reinstall the application to fix this issue.'
    );
  }

  final testFile = File(path.join(webView2DataPath, 'permission_test.tmp'));
  try {
    testFile.writeAsStringSync('test', flush: true);
    testFile.deleteSync();
    print('[✓] WebView2 folder is accessible and writable.');
  } catch (e) {
    throw Exception(
        'No write permission for WebView2 folder.\n'
            'Path: $webView2DataPath\n'
            'Error: $e\n\n'
            'Please reinstall the application as Administrator.'
    );
  }

  return webView2DataPath;
}