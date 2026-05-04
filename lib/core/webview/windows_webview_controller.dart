import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:webview_windows/webview_windows.dart';
import 'platform_webview_controller.dart';

class WindowsWebViewController implements PlatformWebViewController {
  final WebviewController _ctrl = WebviewController();
  VoidCallback? _onPageFinished;
  StreamSubscription? _loadingSubscription;
  StreamSubscription? _webMessageSubscription;
  final Map<String, void Function(String)> _channels = {};

  @override
  Future<void> initialize() async {
    await _ctrl.initialize();

    _loadingSubscription = _ctrl.loadingState.listen((state) {
      if (state == LoadingState.navigationCompleted) {
        _onPageFinished?.call();
      }
    });

    await _ctrl.addScriptToExecuteOnDocumentCreated('''
window.MeshTapped = { postMessage: function(msg) { window.chrome.webview.postMessage(JSON.stringify({channel:'MeshTapped', data:msg})); } };
window.DebugLog = { postMessage: function(msg) { window.chrome.webview.postMessage(JSON.stringify({channel:'DebugLog', data:msg})); } };
window.MeshesLoaded = { postMessage: function(msg) { window.chrome.webview.postMessage(JSON.stringify({channel:'MeshesLoaded', data:msg})); } };
''');
  }

  @override
  Future<void> loadUrl(String url) async {
    await _ctrl.loadUrl(url);
  }

  @override
  Future<void> runJavaScript(String script) async {
    await _ctrl.executeScript(script);
  }

  @override
  Future<String> runJavaScriptReturningResult(String script) async {
    final result = await _ctrl.executeScript(script);
    return result?.toString() ?? '';
  }

  @override
  void addJavaScriptChannel(String name, void Function(String) onMessageReceived) {
    _channels[name] = onMessageReceived;
    if (_webMessageSubscription == null) {
      _webMessageSubscription = _ctrl.webMessage.listen((message) {
        try {
          final decoded = jsonDecode(message as String) as Map<String, dynamic>;
          final channel = decoded['channel'] as String?;
          final data = decoded['data'] as String?;
          if (channel != null && data != null) {
            _channels[channel]?.call(data);
          }
        } catch (_) {}
      });
    }
  }

  @override
  void setOnPageFinished(VoidCallback callback) {
    _onPageFinished = callback;
  }

  @override
  void setBackgroundColor(Color color) {
    _ctrl.setBackgroundColor(color);
  }

  @override
  Widget buildWidget() => Webview(_ctrl);

  @override
  Future<void> dispose() async {
    await _loadingSubscription?.cancel();
    await _webMessageSubscription?.cancel();
    await _ctrl.dispose();
  }
}
