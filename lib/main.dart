import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import 'pages/albums_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ModernGalleryApp());
}

class ModernGalleryApp extends StatelessWidget {
  /// Cuando está en true, evitamos tocar APIs nativas en tests.
  final bool testMode;
  const ModernGalleryApp({super.key, this.testMode = false});

  @override
  Widget build(BuildContext context) {
    final theme = ThemeData(
      useMaterial3: true,
      colorSchemeSeed: const Color(0xFF4F46E5),
      brightness: Brightness.light,
      cardTheme: CardThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 2,
      ),
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Modern Gallery',
      theme: theme,
      home: testMode
          // En modo test, muestra una pantalla ligera sin PhotoManager:
          ? const _TestHome()
          // En modo normal, usa la app real:
          : const PermissionGate(child: AlbumsPage()),
    );
  }
}

/// Pantalla ligera para tests (sin permisos/llamadas nativas).
class _TestHome extends StatelessWidget {
  const _TestHome();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Álbumes'), centerTitle: true),
      body: const Center(child: Text('Vista de prueba')),
    );
  }
}

/// Puerta de permisos real (sin cambios)
class PermissionGate extends StatefulWidget {
  final Widget child;
  const PermissionGate({super.key, required this.child});

  @override
  State<PermissionGate> createState() => _PermissionGateState();
}

class _PermissionGateState extends State<PermissionGate> {
  // ignore: unused_field
  RequestType _type = RequestType.common;
  bool _checking = true;
  bool _granted = false;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    setState(() => _checking = true);
    final result = await PhotoManager.requestPermissionExtend(
      requestOption: const PermissionRequestOption(
        iosAccessLevel: IosAccessLevel.readWrite,
      ),
    );
    _type = RequestType.common;
    final granted = result.isAuth;
    setState(() {
      _granted = granted;
      _checking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (!_granted) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.photo_library_outlined, size: 72),
                const SizedBox(height: 16),
                const Text(
                  'Permiso requerido',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Necesitamos acceso a tus fotos y videos para mostrar tu galería.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _check,
                  child: const Text('Conceder permiso'),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: PhotoManager.openSetting,
                  child: const Text('Abrir Ajustes'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return widget.child;
  }
}
