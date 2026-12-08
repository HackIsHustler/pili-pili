import 'dart:io';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

class ImageStorage {
  /// Copie l'image dans le dossier permanent de l'app et retourne son nouveau chemin.
  static Future<String> copierVersStockagePermanent(File image) async {
    final dossier = await getApplicationDocumentsDirectory();
    final nom = '${DateTime.now().millisecondsSinceEpoch}_${path.basename(image.path)}';
    final copie = await image.copy(path.join(dossier.path, nom));
    return copie.path;
  }

  /// Supprime un fichier image s'il existe, sans erreur s'il est déjà absent.
  static Future<void> supprimer(String chemin) async {
    try {
      final fichier = File(chemin);
      if (await fichier.exists()) await fichier.delete();
    } catch (_) {}
  }
}