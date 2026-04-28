import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:webview_flutter/webview_flutter.dart';

class Model3DViewerWidget extends StatefulWidget {
  final String modelAsset;
  final void Function(String meshName) onMeshSelected;

  const Model3DViewerWidget({
    super.key,
    required this.modelAsset,
    required this.onMeshSelected,
  });

  @override
  State<Model3DViewerWidget> createState() => Model3DViewerWidgetState();
}

class Model3DViewerWidgetState extends State<Model3DViewerWidget> {
  WebViewController? _ctrl;
  bool _ready = false;

  static const _htmlAssets = [
    'assets/viewer.html',
    'assets/three/three.min.js',
    'assets/three/OrbitControls.js',
    'assets/three/GLTFLoader.js',
  ];

  @override
  void initState() {
    super.initState();
    _setup();
  }

  Future<void> _setup() async {
    final appDir = await getApplicationDocumentsDirectory();
    final webDir = Directory('${appDir.path}/model3d_web');
    await webDir.create(recursive: true);

    for (final asset in _htmlAssets) {
      final rel = asset.replaceFirst('assets/', '');
      final dest = File('${webDir.path}/$rel');
      await dest.parent.create(recursive: true);
      final bytes = await rootBundle.load(asset);
      await dest.writeAsBytes(bytes.buffer.asUint8List());
    }

    final ctrl = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF0A0A14))
      ..addJavaScriptChannel(
        'MeshTapped',
        onMessageReceived: (m) {
          final name = m.message.trim();
          if (name.isNotEmpty) widget.onMeshSelected(name);
        },
      )
      ..addJavaScriptChannel(
        'DebugLog',
        onMessageReceived: (m) => debugPrint('🔍 JS: ${m.message}'),
      )
      ..setNavigationDelegate(NavigationDelegate(
        onPageFinished: (_) => _injectGlb(),
      ))
      ..loadFile('${webDir.path}/viewer.html');

    if (mounted) {
      setState(() {
        _ctrl = ctrl;
        _ready = true;
      });
    }
  }

  Future<void> _injectGlb() async {
    await Future.delayed(const Duration(milliseconds: 800));

    final exists = await _ctrl?.runJavaScriptReturningResult(
      'typeof window.loadGLBFromBase64 === "function"',
    );

    if (exists.toString() != 'true') {
      debugPrint('⚠️ loadGLBFromBase64 not ready yet, retrying...');
      await Future.delayed(const Duration(milliseconds: 500));
    }

    try {
      final bytes = await rootBundle.load(widget.modelAsset);
      final b64 = base64Encode(bytes.buffer.asUint8List());
      await _ctrl?.runJavaScript('window.loadGLBFromBase64("$b64");');
      debugPrint('✅ GLB injected: ${widget.modelAsset}');
    } catch (e) {
      debugPrint('❌ inject error: $e');
    }
  }

  Future<void> focusOnZone(String meshName) async {
    final safeName = meshName.replaceAll(r'\', r'\\').replaceAll('"', r'\"');
    await _ctrl?.runJavaScript('window.focusOnMesh("$safeName");');
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready || _ctrl == null) {
      return Container(
        color: const Color(0xFF0A0A14),
        child: const Center(
          child: CircularProgressIndicator(
            color: Color(0xFF5DCAA5),
            strokeWidth: 2,
          ),
        ),
      );
    }
    return WebViewWidget(controller: _ctrl!);
  }
}
