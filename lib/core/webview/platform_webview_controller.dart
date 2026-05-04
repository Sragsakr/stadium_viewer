import 'package:flutter/material.dart';

abstract class PlatformWebViewController {
  Future<void> initialize();
  Future<void> loadUrl(String url);
  Future<void> runJavaScript(String script);
  Future<String> runJavaScriptReturningResult(String script);
  void addJavaScriptChannel(String name, void Function(String message) onMessageReceived);
  void setOnPageFinished(VoidCallback callback);
  void setBackgroundColor(Color color);
  Widget buildWidget();
  Future<void> dispose();
}
