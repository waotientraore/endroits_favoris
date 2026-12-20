import 'package:flutter/material.dart';

import '../modele/endroit.dart';
import '../vue/endroit_detail.dart';
import 'image_helper.dart';
import 'style.dart';

/// Affiche la liste des endroits sous forme de cartes (sans état propre).
class EndroitsList extends StatelessWidget {
  const EndroitsList({super.key, required this.endroits});

  final List<Endroit> endroits;

  @override
  Widget build(BuildContext context) {
    // Liste vide : message d'invitation avec icône dans un cercle dégradé
    if (endroits.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(28),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: degradePrincipal,
              ),
              child: const Icon(Icons.place, size: 64, color: Colors.white),
            ),
            const SizedBox(height: 20),
            const Text(
              'Aucun endroit favori pour le moment',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            const Text(
              'Appuyez sur + pour en ajouter un.',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    // Liste non vide : une carte par endroit
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: endroits.length,
      itemBuilder: (context, index) {
        final endroit = endroits[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 3,
          color: Colors.white,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: InkWell(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => EndroitDetail(endroit: endroit),
                ),
              );
            },
            child: Row(
              children: [
                // Photo à gauche
                Image(
                  image: imageProviderDe(endroit.image),
                  width: 95,
                  height: 95,
                  fit: BoxFit.cover,
                ),
                // Nom et adresse
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          endroit.nom,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (endroit.adresse != null) ...[
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on,
                                size: 16,
                                color: couleurAccent,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  endroit.adresse!,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Colors.black54,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(right: 8),
                  child: Icon(Icons.chevron_right, color: couleurPrincipale),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
