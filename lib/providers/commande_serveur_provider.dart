import 'dart:async';
import 'package:flutter/material.dart';
import 'package:pili_pili/controllers/commande_serveur_controller.dart';
import 'package:pili_pili/models/commande.dart';

class CommandeServeurProvider extends ChangeNotifier {
  final CommandeServeurController _controller = CommandeServeurController();

  List<Map<String, dynamic>> _tables = [];
  List<Map<String, dynamic>> get tables => _tables;

  List<Map<String, dynamic>> _commandes = [];
  List<Map<String, dynamic>> get commandes => _commandes;

  final Map<int, List<Map<String, dynamic>>> _lignes = {};
  List<Map<String, dynamic>> lignesPour(int commandeId) => _lignes[commandeId] ?? [];

  // Nombre de commandes prêtes à apporter (badge du menu)
  int get nombreAServir => _commandes.where((c) => c['statut'] == 'termine').length;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  String? _erreur;
  String? get erreur => _erreur;
  void effacerErreur() => _erreur = null;

  final Set<int> _enCoursDeTerminaison = {};
  Timer? _timer;

  CommandeServeurProvider() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  Future<void> chargerTout({bool silencieux = false}) async {
    if (!silencieux) {
      _isLoading = true;
      _erreur = null;
      notifyListeners();
    }

    try {
      final resultats = await Future.wait([
        _controller.chargerTables(),
        _controller.chargerCommandes(),
      ]);
      _tables = resultats[0];
      _commandes = resultats[1];

      final ids = _commandes.map((c) => c['id'] as int).toList();
      final lignes = await _controller.chargerLignes(ids);

      _lignes.clear();
      for (final id in ids) {
        _lignes[id] = [];
      }
      for (final l in lignes) {
        _lignes[l['commandeId'] as int]?.add(l);
      }
    } catch (e) {
      _erreur = "Erreur: $e";
    }

    _isLoading = false;
    notifyListeners();
  }

  // true = commande marquée servie ; false = elle n'était plus à servir
  Future<bool> marquerServie(int commandeId) async {
    try {
      final ok = await _controller.marquerServie(commandeId);
      // Pas attendu : la page doit pouvoir afficher son message avant que la carte disparaisse
      unawaited(chargerTout(silencieux: true));
      return ok;
    } catch (e) {
      _erreur = "Erreur: $e";
      notifyListeners();
      return false;
    }
  }

  void _tick() {
    final enPreparation =
    _commandes.where((c) => c['statut'] == 'en_preparation').toList();
    if (enPreparation.isEmpty) return;

    final expirees = enPreparation
        .where((c) =>
    !_enCoursDeTerminaison.contains(c['id'] as int) &&
        Commande.fromMap(c).estExpiree)
        .map((c) => c['id'] as int)
        .toList();

    if (expirees.isEmpty) {
      notifyListeners(); // rafraîchit les comptes à rebours affichés
      return;
    }

    _terminerExpirees(expirees);
  }

  Future<void> _terminerExpirees(List<int> ids) async {
    _enCoursDeTerminaison.addAll(ids);
    try {
      for (final id in ids) {
        await _controller.terminerPreparation(id);
      }
      await chargerTout(silencieux: true);
    } catch (e) {
      _erreur = "Erreur: $e";
      notifyListeners();
    } finally {
      _enCoursDeTerminaison.removeAll(ids);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}