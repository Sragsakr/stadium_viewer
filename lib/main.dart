import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'injection_container.dart' as di;
import 'features/stadium/presentation/pages/model_3d_page.dart';
import 'features/stadium/presentation/pages/welcome_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    // DeviceOrientation.landscapeLeft,
    // DeviceOrientation.landscapeRight,
  ]);

  await di.init();

  runApp(const ViewerApp());
}

class ViewerApp extends StatelessWidget {
  const ViewerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '3D Viewer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        colorScheme: ColorScheme.dark(
          primary: Colors.blue.shade400,
          surface: const Color(0xFF1A1A2E),
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF1A1A2E),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      home: const _AppRoot(),
    );
  }
}

class _AppRoot extends StatefulWidget {
  const _AppRoot();

  @override
  State<_AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<_AppRoot> {
  bool _showWelcome = true;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Model3DPage(
          title: 'Stadium Viewer',
          modelAsset: 'assets/stadium.glb',
          dataAsset: 'assets/stadium_zones.json',
        ),
        if (_showWelcome)
          WelcomeScreen(
            onStartExploring: () => setState(() => _showWelcome = false),
          ),
      ],
    );
  }
}
