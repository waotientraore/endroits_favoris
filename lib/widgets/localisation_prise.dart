import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Widget qui obtient la position GPS et affiche une mini-carte.
class LocalisationPrise extends StatefulWidget {
  const LocalisationPrise({
    super.key,
    required this.onLocalisationSelectionnee,
  });

  // Callback : latitude, longitude et adresse envoyées au parent.
  final void Function(double lat, double lng, String adresse)
  onLocalisationSelectionnee;

  @override
  State<LocalisationPrise> createState() => _LocalisationPriseState();
}

class _LocalisationPriseState extends State<LocalisationPrise> {
  double? _latitude;
  double? _longitude;
  String? _adresse;
  bool _chargement = false;

  void _afficherMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _obtenirLocalisation() async {
    // 1. Le service de localisation est-il actif ?
    final serviceActif = await Geolocator.isLocationServiceEnabled();
    if (!serviceActif) {
      _afficherMessage('Veuillez activer la localisation.');
      return;
    }

    // 2. Vérifier / demander la permission
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      _afficherMessage('Permission de localisation refusée.');
      return;
    }

    setState(() => _chargement = true);

    try {
      // 3. Position actuelle
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      // 4. Adresse = coordonnées GPS (le géocodage n'est pas supporté sur le web)
      final adresse =
          'Lat ${position.latitude.toStringAsFixed(4)}, Lng ${position.longitude.toStringAsFixed(4)}';

      if (!mounted) return;

      // 5. Mise à jour de l'état et du parent
      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
        _adresse = adresse;
        _chargement = false;
      });
      widget.onLocalisationSelectionnee(
        position.latitude,
        position.longitude,
        adresse,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _chargement = false);
      _afficherMessage('Impossible d\'obtenir la position.');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Chargement
    if (_chargement) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: CircularProgressIndicator(),
        ),
      );
    }

    // Position disponible : mini-carte + adresse
    if (_latitude != null && _longitude != null) {
      final position = LatLng(_latitude!, _longitude!);
      return Column(
        children: [
          SizedBox(
            height: 150,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: position,
                  zoom: 15,
                ),
                markers: {
                  Marker(
                    markerId: const MarkerId('position'),
                    position: position,
                  ),
                },
                zoomControlsEnabled: false,
                scrollGesturesEnabled: false,
                zoomGesturesEnabled: false,
                rotateGesturesEnabled: false,
                tiltGesturesEnabled: false,
                myLocationButtonEnabled: false,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(_adresse ?? '', textAlign: TextAlign.center),
        ],
      );
    }

    // Rien encore : bouton
    return Center(
      child: TextButton.icon(
        onPressed: _obtenirLocalisation,
        icon: const Icon(Icons.location_on),
        label: const Text('Obtenir ma localisation'),
      ),
    );
  }
}
