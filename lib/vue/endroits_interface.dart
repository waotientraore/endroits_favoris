import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/endroits_provider.dart';
import '../widgets/endroits_list.dart';
import '../widgets/style.dart';
import 'ajout_endroit.dart';

/// Écran principal (ConsumerWidget : pas d'état local).
class EndroitsInterface extends ConsumerWidget {
  const EndroitsInterface({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // watch : reconstruction automatique à chaque changement de la liste
    final endroits = ref.watch(endroitsProvider);

    return Scaffold(
      appBar: appBarStyle(
        'Mes endroits préférés',
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, size: 28),
            tooltip: 'Ajouter un endroit',
            onPressed: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const AjoutEndroit()));
            },
          ),
        ],
      ),
      body: EndroitsList(endroits: endroits),
    );
  }
}
