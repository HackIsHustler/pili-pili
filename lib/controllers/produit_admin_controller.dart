import 'dart:io';
import 'package:pili_pili/models/produit.dart';
import 'package:pili_pili/services/database_manager.dart';
import 'package:pili_pili/services/image_storage.dart';

class ProduitAdminController {
  Future<List<Map<String, dynamic>>> chargerProduits() {
    return DatabaseManager.getProduitsAdmin();
  }

  Future<void> changerDisponibilite(int id, bool disponible) {
    return DatabaseManager.updateDisponibiliteProduit(id, disponible).then((_) => null);
  }

  // true = supprimé ; false = refusé car le produit a déjà été commandé
  Future<bool> supprimer(Produit produit) async {
    final ok = await DatabaseManager.supprimerProduitSiJamaisCommande(produit.id!);
    if (ok) await ImageStorage.supprimer(produit.imageUrl);
    return ok;
  }

  /// Retourne null si tout s'est bien passé, sinon le message d'erreur à afficher.
  Future<String?> modifier({
    required Produit actuel,
    required String nom,
    required String description,
    required String prixTexte,
    required String dureeTexte,
    required int? categorieId,
    required bool disponible,
    File? nouvelleImage,
  }) async {
    if (nom.isEmpty) return "Le nom est obligatoire";
    if (categorieId == null) return "Veuillez choisir une catégorie";

    final prix = double.tryParse(prixTexte.replaceAll(',', '.'));
    if (prix == null || prix <= 0) return "Veuillez entrer un prix valide";

    final duree = int.tryParse(dureeTexte);
    if (duree == null || duree <= 0 || duree > 240) {
      return "Durée de préparation invalide (entre 1 et 240 minutes)";
    }

    String imageUrl = actuel.imageUrl;
    if (nouvelleImage != null) {
      imageUrl = await ImageStorage.copierVersStockagePermanent(nouvelleImage);
    }

    final misAJour = Produit(
      id: actuel.id,
      nom: nom,
      description: description.isEmpty ? null : description,
      prix: prix,
      categorieId: categorieId,
      imageUrl: imageUrl,
      disponible: disponible,
      dureePreparation: duree,
      createdAt: actuel.createdAt,
    );

    await DatabaseManager.updateProduit(misAJour);

    if (nouvelleImage != null) {
      await ImageStorage.supprimer(actuel.imageUrl);
    }
    return null;
  }
}