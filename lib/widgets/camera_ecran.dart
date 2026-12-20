import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

/// Écran qui affiche la webcam et renvoie la photo prise (XFile).
class CameraEcran extends StatefulWidget {
  const CameraEcran({super.key});

  @override
  State<CameraEcran> createState() => _CameraEcranState();
}

class _CameraEcranState extends State<CameraEcran> {
  CameraController? _controller;
  String? _erreur;

  @override
  void initState() {
    super.initState();
    _initialiser();
  }

  /// Cherche les caméras disponibles et démarre la première.
  Future<void> _initialiser() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        setState(() => _erreur = 'Aucune caméra trouvée.');
        return;
      }
      final controller = CameraController(
        cameras.first,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() => _controller = controller);
    } catch (e) {
      if (!mounted) return;
      setState(
        () => _erreur = 'Impossible d\'accéder à la caméra. Autorisez-la dans le navigateur.',
      );
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  /// Prend la photo et revient à l'écran précédent en renvoyant le fichier.
  Future<void> _capturer() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    try {
      final photo = await controller.takePicture();
      if (!mounted) return;
      Navigator.of(context).pop(photo);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Échec de la prise de photo.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Prendre une photo')),
      body: Center(
        child: _erreur != null
            ? Padding(
                padding: const EdgeInsets.all(16),
                child: Text(_erreur!, textAlign: TextAlign.center),
              )
            : _controller == null
            ? const CircularProgressIndicator()
            : Column(
                children: [
                  Expanded(child: CameraPreview(_controller!)),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: FloatingActionButton(
                      onPressed: _capturer,
                      child: const Icon(Icons.camera_alt),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
