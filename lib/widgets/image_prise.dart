import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'camera_ecran.dart';
import 'image_helper.dart';

/// Widget de prise de photo :
/// - web : webcam via l'écran CameraEcran
/// - mobile : caméra via image_picker
class ImagePrise extends StatefulWidget {
  const ImagePrise({super.key, required this.onPhotoSelectionnee});

  // Callback : envoie la photo au widget parent.
  final void Function(XFile image) onPhotoSelectionnee;

  @override
  State<ImagePrise> createState() => _ImagePriseState();
}

class _ImagePriseState extends State<ImagePrise> {
  // Null tant qu'aucune photo n'a été prise.
  XFile? _photoSelectionnee;

  Future<void> _prendrePhoto() async {
    XFile? photo;

    if (kIsWeb) {
      // Web : ouvre l'écran webcam et attend la photo
      photo = await Navigator.of(context)
          .push<XFile>(MaterialPageRoute(builder: (_) => const CameraEcran()));
    } else {
      // Mobile : caméra du téléphone
      photo = await ImagePicker().pickImage(
        source: ImageSource.camera,
        maxWidth: 600,
      );
    }

    // L'utilisateur a annulé.
    if (photo == null) return;
    if (!mounted) return;

    setState(() => _photoSelectionnee = photo);
    widget.onPhotoSelectionnee(photo);
  }

  @override
  Widget build(BuildContext context) {
    // Pas de photo : bouton
    if (_photoSelectionnee == null) {
      return Center(
        child: TextButton.icon(
          onPressed: _prendrePhoto,
          icon: const Icon(Icons.camera_alt),
          label: const Text('Prendre une photo'),
        ),
      );
    }

    // Photo disponible : aperçu, un appui permet d'en reprendre une
    return GestureDetector(
      onTap: _prendrePhoto,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image(
          image: imageProviderDe(_photoSelectionnee!),
          width: double.infinity,
          height: 200,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
