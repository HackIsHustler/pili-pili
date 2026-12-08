import 'dart:io';
import 'package:flutter/material.dart';
import 'package:pili_pili/controllers/categorie_controller.dart';
import 'package:pili_pili/controllers/produit_admin_controller.dart';
import 'package:pili_pili/models/categorie.dart';
import 'package:pili_pili/models/produit.dart';
import 'package:pili_pili/providers/produit_provider.dart';

class ProduitAdminProvider extends ChangeNotifier {
  final ProduitAdminController _controller = ProduitAdminController();
  final CategorieController _categorieController = CategorieController();

  List<Produit> _produits = [];
  List<Produit> get produits => _produits;

  List<Categorie> _categories = [];
  List<Categorie> get categories => _categories;

  final Map<int, String?> _nomsCategories = {};
  final Map<int, int> _nombresCommandes = {};
  String nomCategorie(int produitId) => _nomsCategories[produitId] ?? 'Sans catégorie';
  int nombreCommandes(int produitId) => _nombresCommandes[produitId] ?? 0;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  String? _erreur;
  String? get erreur => _erreur;
  void effacerErreur() => _erreur = null;

  ProduitProvider? _produitProvider;
  // ⚠️ TEMPORAIRE — à remplacer par Supabase Realtime
  void lierProduitProvider(ProduitProvider provider) {
    _produitProvider = provider;
  }

  void _rafraichirCatalogue() => _produitProvider?.chargerProduits();

  Future<void> chargerTout({bool silencieux = false}) async {
    if (!silencieux) {
      _isLoading = true;
      _erreur = null;
      notifyListeners();
    }

    try {
      final maps = await _controller.chargerProduits();
      _categories = await _categorieController.chargerCategories();
      _produits = maps.map((m) => Produit.fromMap(m)).toList();

      _nomsCategories.clear();
      _nombresCommandes.clear();
      for (final m in maps) {
        final id = m['id'] as int;
        _nomsCategories[id] = m['categorieNom'] as String?;
        _nombresCommandes[id] = (m['nombreCommandes'] as num).toInt();
      }
    } catch (e) {
      _erreur = "Erreur: $e";
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> basculerDisponibilite(Produit produit) async {
    try {
      await _controller.changerDisponibilite(produit.id!, !produit.disponible);
      await chargerTout(silencieux: true);
      _rafraichirCatalogue();
    } catch (e) {
      _erreur = "Erreur: $e";
      notifyListeners();
    }
  }

  // true = supprimé ; false = refusé (produit déjà commandé)
  Future<bool> supprimer(Produit produit) async {
    try {
      final ok = await _controller.supprimer(produit);
      await chargerTout(silencieux: true);
      if (ok) _rafraichirCatalogue();
      return ok;
    } catch (e) {
      _erreur = "Erreur: $e";
      notifyListeners();
      return false;
    }
  }

  // Retourne null si tout s'est bien passé, sinon le message d'erreur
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
    try {
      final erreur = await _controller.modifier(
        actuel: actuel,
        nom: nom,
        description: description,
        prixTexte: prixTexte,
        dureeTexte: dureeTexte,
        categorieId: categorieId,
        disponible: disponible,
        nouvelleImage: nouvelleImage,
      );
      if (erreur != null) return erreur;

      await chargerTout(silencieux: true);
      _rafraichirCatalogue();
      return null;
    } catch (e) {
      return "Erreur: $e";
    }
  }

  // Appelé au retour de la page d'ajout
  Future<void> produitAjoute() async {
    await chargerTout(silencieux: true);
    _rafraichirCatalogue();
  }
}