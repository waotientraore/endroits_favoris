import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../providers/endroits_provider.dart';
import '../widgets/image_prise.dart';
import '../widgets/localisation_prise.dart';
import '../widgets/style.dart';

/// Formulaire d'ajout (état local + accès à Riverpod via ref).
class AjoutEndroit extends ConsumerStatefulWidget {
  const AjoutEndroit({super.key});

  @override
  ConsumerState<AjoutEndroit> createState() => _AjoutEndroitState();
}

class _AjoutEndroitState extends ConsumerState<AjoutEndroit> {
  final _nomController = TextEditingController();
  XFile? _imageSelectionnee;
  double? _latitude;
  double? _longitude;
  String? _adresse;

  // Libère le contrôleur à la destruction de la page.
  @override
  void dispose() {
    _nomController.dispose();
    super.dispose();
  }

  // Callback de ImagePrise
  void _surPhotoSelectionnee(XFile image) {
    setState(() => _imageSelectionnee = image);
  }

  // Callback de LocalisationPrise
  void _surLocalisationSelectionnee(double lat, double lng, String adresse) {
    setState(() {
      _latitude = lat;
      _longitude = lng;
      _adresse = adresse;
    });
  }

  void _enregistrerEndroit() {
    final nom = _nomController.text.trim();

    // Validation : nom et photo obligatoires
    if (nom.isEmpty || _imageSelectionnee == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez saisir un nom et prendre une photo.'),
          backgroundColor: couleurAccent,
        ),
      );
      return;
    }

    // ref.read : on déclenche une action sur le notifier
    ref
        .read(endroitsProvider.notifier)
        .ajouterEndroit(
          nom,
          _imageSelectionnee!,
          latitude: _latitude,
          longitude: _longitude,
          adresse: _adresse,
        );

    Navigator.of(context).pop();
  }

  /// Bloc blanc arrondi avec une icône et un titre (réutilisé 3 fois).
  Widget _section(String titre, IconData icone, Widget contenu) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icone, color: couleurPrincipale),
              const SizedBox(width: 8),
              Text(
                titre,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          contenu,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBarStyle('Ajout d\'un nouvel endroit'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            _section(
              'Nom',
              Icons.edit,
              TextField(
                controller: _nomController,
                decoration: InputDecoration(
                  labelText: 'Nom de l\'endroit',
                  filled: true,
                  fillColor: couleurFond,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            _section(
              'Photo',
              Icons.photo_camera,
              ImagePrise(onPhotoSelectionnee: _surPhotoSelectionnee),
            ),
            _section(
              'Localisation',
              Icons.place,
              LocalisationPrise(
                onLocalisationSelectionnee: _surLocalisationSelectionnee,
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _enregistrerEndroit,
                icon: const Icon(Icons.save),
                label: const Text('Enregistrer l\'endroit'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
