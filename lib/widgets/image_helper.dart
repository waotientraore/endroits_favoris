import 'dart:io' show File;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

/// Retourne le bon ImageProvider selon la plateforme :
/// - web : le chemin du XFile est une URL (blob) -> NetworkImage
/// - mobile : le chemin est un fichier local -> FileImage
ImageProvider imageProviderDe(XFile image) {
  if (kIsWeb) {
    return NetworkImage(image.path);
  }
  return FileImage(File(image.path));
}