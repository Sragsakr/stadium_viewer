import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'platform_webview_controller.dart';

class FlutterWebViewController implements PlatformWebViewController {
  WebViewController? _ctrl;
  VoidCallback? _onPageFinished;

  @override
  Future<void> initialize() async {
    _ctrl = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onPageFinished: (_) => _onPageFinished?.call(),
      ));
  }

  @override
  Future<void> loadUrl(String url) async {
    await _ctrl?.loadRequest(Uri.parse(url));
  }

  @override
  Future<void> runJavaScript(String script) async {
    await _ctrl?.runJavaScript(script);
  }

  @override
  Future<String> runJavaScriptReturningResult(String script) async {
    final result = await _ctrl?.runJavaScriptReturningResult(script);
    return result?.toString() ?? '';
  }

  @override
  void addJavaScriptChannel(String name, void Function(String) onMessageReceived) {
    _ctrl?.addJavaScriptChannel(
      name,
      onMessageReceived: (m) => onMessageReceived(m.message),
    );
  }

  @override
  void setOnPageFinished(VoidCallback callback) {
    _onPageFinished = callback;
    _ctrl?.setNavigationDelegate(NavigationDelegate(
      onPageFinished: (_) => callback(),
    ));
  }

  @override
  void setBackgroundColor(Color color) {
    _ctrl?.setBackgroundColor(color);
  }

  @override
  Widget buildWidget() => WebViewWidget(controller: _ctrl!);

  @override
  Future<void> dispose() async {}
}
