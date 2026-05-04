import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:webview_flutter/webview_flutter.dart';

class Model3DViewerWidget extends StatefulWidget {
  final String modelAsset;
  final void Function(String meshName) onMeshSelected;
  final void Function(List<String> meshNames)? onMeshesLoaded;

  const Model3DViewerWidget({
    super.key,
    required this.modelAsset,
    required this.onMeshSelected,
    this.onMeshesLoaded,
  });

  @override
  State<Model3DViewerWidget> createState() => Model3DViewerWidgetState();
}

class Model3DViewerWidgetState extends State<Model3DViewerWidget> {
  WebViewController? _ctrl;
  bool _ready = false;
  late Directory _webDir;
  HttpServer? _server;
  String? _serverOrigin;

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
    _webDir = Directory('${appDir.path}/model3d_web');
    await _webDir.create(recursive: true);

    for (final asset in _htmlAssets) {
      final rel = asset.replaceFirst('assets/', '');
      final dest = File('${_webDir.path}/$rel');
      await dest.parent.create(recursive: true);
      final bytes = await rootBundle.load(asset);
      await dest.writeAsBytes(bytes.buffer.asUint8List());
    }
    final modelName = widget.modelAsset.replaceFirst('assets/', '');
    final modelDest = File('${_webDir.path}/$modelName');
    await modelDest.parent.create(recursive: true);
    final modelBytes = await rootBundle.load(widget.modelAsset);
    await modelDest.writeAsBytes(modelBytes.buffer.asUint8List());

    _server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    _serverOrigin = 'http://${_server!.address.address}:${_server!.port}';
    _server!.listen((request) async {
      final path = request.uri.path == '/' ? '/viewer.html' : request.uri.path;
      final safePath = path.replaceAll('..', '');
      final file = File('${_webDir.path}$safePath');
      if (!await file.exists()) {
        request.response.statusCode = HttpStatus.notFound;
        await request.response.close();
        return;
      }
      final ext = file.path.split('.').last.toLowerCase();
      final contentType = switch (ext) {
        'html' => ContentType.html,
        'js' => ContentType('application', 'javascript', charset: 'utf-8'),
        'glb' => ContentType('model', 'gltf-binary'),
        _ => ContentType.binary,
      };
      request.response.headers.contentType = contentType;
      await request.response.addStream(file.openRead());
      await request.response.close();
    });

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
      ..addJavaScriptChannel(
        'MeshesLoaded',
        onMessageReceived: (m) {
          try {
            final decoded = jsonDecode(m.message);
            if (decoded is! List) return;
            final names = decoded.map((e) => e.toString()).toList();
            widget.onMeshesLoaded?.call(names);
          } catch (_) {}
        },
      )
      ..setNavigationDelegate(NavigationDelegate(
        onPageFinished: (_) => _injectGlb(),
      ))
      ..loadRequest(Uri.parse('$_serverOrigin/viewer.html'));

    if (mounted) {
      setState(() {
        _ctrl = ctrl;
        _ready = true;
      });
    }
  }

  Future<void> _injectGlb() async {
    await Future.delayed(const Duration(milliseconds: 250));

    final exists = await _ctrl?.runJavaScriptReturningResult(
      'typeof window.loadGLBFromUrl === "function"',
    );

    if (exists.toString() != 'true') {
      debugPrint('⚠️ loadGLBFromUrl not ready yet, retrying...');
      await Future.delayed(const Duration(milliseconds: 500));
    }

    try {
      final modelName = widget.modelAsset.replaceFirst('assets/', '');
      await _ctrl?.runJavaScript('window.loadGLBFromUrl("$modelName");');
      debugPrint('✅ GLB requested via local HTTP: $modelName');
    } catch (e) {
      debugPrint('❌ inject error: $e');
    }
  }

  @override
  void dispose() {
    _server?.close(force: true);
    super.dispose();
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
