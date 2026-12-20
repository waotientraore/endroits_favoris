import 'package:flutter/material.dart';

// Couleurs de l'application
const Color couleurPrincipale = Color(0xFF00796B); // vert émeraude
const Color couleurAccent = Color(0xFFFF7043); // orange
const Color couleurFond = Color(0xFFF1F8F6); // fond clair

// Dégradé utilisé dans les barres du haut
const LinearGradient degradePrincipal = LinearGradient(
  colors: [Color(0xFF004D40), Color(0xFF26A69A)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

/// AppBar commune à toutes les pages (titre blanc sur dégradé).
AppBar appBarStyle(String titre, {List<Widget>? actions}) {
  return AppBar(
    title: Text(titre, style: const TextStyle(fontWeight: FontWeight.bold)),
    foregroundColor: Colors.white, // flèche retour et icônes en blanc
    backgroundColor: Colors.transparent,
    elevation: 0,
    centerTitle: true,
    actions: actions,
    flexibleSpace: Container(
      decoration: const BoxDecoration(gradient: degradePrincipal),
    ),
  );
}
