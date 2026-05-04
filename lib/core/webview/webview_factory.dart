import 'dart:io' show Platform;

import 'platform_webview_controller.dart';
import 'flutter_webview_controller.dart';
import 'windows_webview_controller.dart';

class WebViewFactory {
  static PlatformWebViewController create() {
    if (Platform.isWindows) {
      return WindowsWebViewController();
    }
    return FlutterWebViewController();
  }
}
