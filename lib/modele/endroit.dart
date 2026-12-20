import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

// Générateur d'identifiants uniques, partagé dans tout le fichier.
const uuid = Uuid();

/// Modèle de données : un endroit favori (aucune gestion d'état).
class Endroit {
  // L'id est généré automatiquement via la liste d'initialisation (après ":").
  Endroit({
    required this.nom,
    required this.image,
    this.latitude,
    this.longitude,
    this.adresse,
  }) : id = uuid.v4();

  final String id;        // identifiant unique (UUID v4)
  final String nom;       // nom saisi par l'utilisateur
  final XFile image;      // photo (XFile : compatible mobile ET web)
  final double? latitude; // optionnelle
  final double? longitude;
  final String? adresse;  // adresse lisible ou coordonnées

  /// Vrai si latitude et longitude sont renseignées.
  bool get aLocalisation => latitude != null && longitude != null;
}