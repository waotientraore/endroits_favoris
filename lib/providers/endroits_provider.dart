import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../modele/endroit.dart';

/// Notifier Riverpod v2 : gère la liste des endroits.
class EndroitsNotifier extends Notifier<List<Endroit>> {
  /// État initial : liste vide.
  @override
  List<Endroit> build() => [];

  /// Crée un endroit et l'ajoute en tête de liste (réaffectation de state).
  void ajouterEndroit(
    String nom,
    XFile image, {
    double? latitude,
    double? longitude,
    String? adresse,
  }) {
    final nouvelEndroit = Endroit(
      nom: nom,
      image: image,
      latitude: latitude,
      longitude: longitude,
      adresse: adresse,
    );
    state = [nouvelEndroit, ...state];
  }

  /// Supprime l'endroit dont l'id correspond.
  void supprimerEndroit(String id) {
    state = state.where((endroit) => endroit.id != id).toList();
  }
}

/// Provider global accessible dans toute l'application.
final endroitsProvider =
    NotifierProvider<EndroitsNotifier, List<Endroit>>(EndroitsNotifier.new);