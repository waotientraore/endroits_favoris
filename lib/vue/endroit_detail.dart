import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../modele/endroit.dart';
import '../widgets/image_helper.dart';
import '../widgets/style.dart';

/// Page de détails d'un endroit.
class EndroitDetail extends StatelessWidget {
  const EndroitDetail({super.key, required this.endroit});

  final Endroit endroit;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBarStyle(endroit.nom),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Photo (hauteur 250) avec le nom écrit dessus
          SizedBox(
            height: 250,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image(image: imageProviderDe(endroit.image), fit: BoxFit.cover),
                // Voile sombre en bas pour rendre le texte lisible
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.transparent, Colors.black87],
                      begin: Alignment.center,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 14,
                  child: Text(
                    endroit.nom,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Adresse affichée seulement si elle existe
          if (endroit.adresse != null)
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  const Icon(Icons.location_on, color: couleurAccent),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      endroit.adresse!,
                      style: const TextStyle(fontSize: 15),
                    ),
                  ),
                ],
              ),
            ),
          // Carte affichée uniquement si une localisation existe
          if (endroit.aLocalisation)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: LatLng(endroit.latitude!, endroit.longitude!),
                      zoom: 15,
                    ),
                    markers: {
                      Marker(
                        markerId: MarkerId(endroit.id),
                        position: LatLng(endroit.latitude!, endroit.longitude!),
                        infoWindow: InfoWindow(title: endroit.nom),
                      ),
                    },
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
